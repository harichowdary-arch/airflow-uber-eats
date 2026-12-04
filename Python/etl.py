from pathlib import Path
import pandas as pd
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
RAW_PATH = ROOT / "Raw_Data" / "uber_data.csv"
CLEAN_PATH = ROOT / "Clean_Data" / "analytics_dataset.csv"
REJECT_PATH = ROOT / "Logs" / "rejected_records.csv"
AUDIT_PATH = ROOT / "Reports" / "etl_audit.csv"

def main():
    if not RAW_PATH.exists():
        raise FileNotFoundError(f"Raw dataset not found: {RAW_PATH}")
    df = pd.read_csv(RAW_PATH, low_memory=False)
    original_rows = len(df)
    df.columns = [str(c).strip() for c in df.columns]

    # Parse timestamps and numeric fields explicitly.
    for c in ["tpep_pickup_datetime", "tpep_dropoff_datetime"]:
        df[c] = pd.to_datetime(df[c], errors="coerce")
    numeric_cols = [
        "VendorID", "passenger_count", "trip_distance", "pickup_longitude",
        "pickup_latitude", "RatecodeID", "dropoff_longitude", "dropoff_latitude",
        "payment_type", "fare_amount", "extra", "mta_tax", "tip_amount",
        "tolls_amount", "improvement_surcharge", "total_amount"
    ]
    for c in numeric_cols:
        if c in df.columns:
            df[c] = pd.to_numeric(df[c], errors="coerce")

    # Preserve a rejection reason for auditability; multiple reasons may apply.
    reasons = pd.Series("", index=df.index, dtype="object")
    def add_reason(mask, label):
        nonlocal reasons
        reasons.loc[mask] = reasons.loc[mask].map(
            lambda x: (x + "; " if x else "") + label
        )

    add_reason(df["tpep_pickup_datetime"].isna() | df["tpep_dropoff_datetime"].isna(), "invalid_timestamp")
    duration_min = (
        df["tpep_dropoff_datetime"] - df["tpep_pickup_datetime"]
    ).dt.total_seconds() / 60
    add_reason(duration_min.isna() | (duration_min <= 0), "nonpositive_or_invalid_duration")
    add_reason(df["trip_distance"].isna() | (df["trip_distance"] <= 0), "nonpositive_or_missing_distance")
    add_reason(df["fare_amount"].isna() | (df["fare_amount"] < 0), "negative_or_missing_fare")
    add_reason(df["total_amount"].isna() | (df["total_amount"] < 0), "negative_or_missing_total")
    add_reason(~df["passenger_count"].between(1, 6), "passenger_count_outside_1_6")
    add_reason(df.duplicated(keep="first"), "exact_duplicate")

    rejected_mask = reasons.ne("")
    rejected = df.loc[rejected_mask].copy()
    rejected["rejection_reason"] = reasons.loc[rejected_mask]
    REJECT_PATH.parent.mkdir(parents=True, exist_ok=True)
    rejected.to_csv(REJECT_PATH, index=False)

    clean = df.loc[~rejected_mask].copy()
    clean["trip_duration_minutes"] = (
        clean["tpep_dropoff_datetime"] - clean["tpep_pickup_datetime"]
    ).dt.total_seconds() / 60
    clean["trip_duration_hours"] = clean["trip_duration_minutes"] / 60
    clean["trip_hour"] = clean["tpep_pickup_datetime"].dt.hour
    clean["trip_day"] = clean["tpep_pickup_datetime"].dt.day_name()
    clean["trip_day_num"] = clean["tpep_pickup_datetime"].dt.dayofweek
    clean["trip_date"] = clean["tpep_pickup_datetime"].dt.date.astype(str)
    clean["trip_month"] = clean["tpep_pickup_datetime"].dt.month_name()
    clean["trip_month_num"] = clean["tpep_pickup_datetime"].dt.month
    clean["is_weekend"] = clean["trip_day_num"].isin([5, 6]).map({True: "Yes", False: "No"})
    clean["time_slot"] = np.select(
        [
            clean["trip_hour"].between(5, 10),
            clean["trip_hour"].between(11, 16),
            clean["trip_hour"].between(17, 20),
        ],
        ["Morning", "Afternoon", "Evening"],
        default="Night"
    )
    clean["fare_per_km"] = clean["fare_amount"] / clean["trip_distance"]
    clean["average_speed_kmh"] = clean["trip_distance"] / clean["trip_duration_hours"]
    clean["distance_category"] = np.select(
        [clean["trip_distance"] < 2, clean["trip_distance"] <= 10],
        ["Short", "Medium"], default="Long"
    )
    # Quantile-based fare buckets are reproducible from the valid dataset.
    q1, q2 = clean["fare_amount"].quantile([1/3, 2/3]).tolist()
    clean["fare_category"] = np.select(
        [clean["fare_amount"] <= q1, clean["fare_amount"] <= q2],
        ["Low", "Medium"], default="High"
    )
    payment_map = {1: "Credit card", 2: "Cash", 3: "No charge", 4: "Dispute", 5: "Unknown", 6: "Voided trip"}
    clean["payment_method"] = clean["payment_type"].map(payment_map).fillna("Other/Unknown")
    clean["pickup_lat_lon"] = clean["pickup_latitude"].round(3).astype(str) + ", " + clean["pickup_longitude"].round(3).astype(str)
    clean["dropoff_lat_lon"] = clean["dropoff_latitude"].round(3).astype(str) + ", " + clean["dropoff_longitude"].round(3).astype(str)
    clean["fare_per_passenger"] = clean["total_amount"] / clean["passenger_count"]

    CLEAN_PATH.parent.mkdir(parents=True, exist_ok=True)
    clean.to_csv(CLEAN_PATH, index=False)

    audit = pd.DataFrame([
        ["input_rows", original_rows, "Rows read from raw file"],
        ["rejected_rows", int(rejected_mask.sum()), "Rows rejected; categories can overlap"],
        ["output_rows", len(clean), "Rows in analytics dataset"],
        ["output_columns", len(clean.columns), "Columns including engineered features"],
        ["exact_duplicates_in_input", int(df.duplicated().sum()), "Exact duplicate rows in input"],
        ["fare_q33", float(q1), "Lower fare-category threshold"],
        ["fare_q67", float(q2), "Upper fare-category threshold"],
    ], columns=["metric", "value", "definition"])
    AUDIT_PATH.parent.mkdir(parents=True, exist_ok=True)
    audit.to_csv(AUDIT_PATH, index=False)
    print(f"ETL complete. Input rows: {original_rows:,}; rejected: {int(rejected_mask.sum()):,}; output rows: {len(clean):,}")
    print(f"Analytics dataset: {CLEAN_PATH}")
    print(f"Rejected rows: {REJECT_PATH}")
    print(f"Audit report: {AUDIT_PATH}")

if __name__ == "__main__":
    main()
