# Executive Summary — Uber Ride Analytics

## Executive view
The provided CSV contains 100,000 NYC taxi transaction records, not an Uber India dataset. After the documented validation rules, 99,358 records (99.36%) remain in the analytics dataset and 642 are retained in a rejected-record audit file.

## KPI snapshot
| KPI | Result |
|---|---:|
| Raw trips | 100,000 |
| Cleaned trips | 99,358 |
| Rejected rows | 642 |
| Gross customer charges (sum of total_amount) | 1,625,053.17 |
| Average total amount per trip | 16.36 |
| Average fare amount | 13.22 |
| Average trip distance (source units; likely miles) | 3.05 |
| Average duration | 16.97 minutes |
| Peak pickup hour | 08:00 (11,661 trips) |
| Busiest weekday | Thursday |
| Highest gross-charge payment method | Credit card |
| Fare-distance correlation | 0.930 |

## Recommendations
1. Use hourly demand patterns to plan shift coverage, validating the peak pattern across additional weeks before making permanent staffing changes.
2. Investigate trips with unusually high duration, distance, fare, or speed; treat statistical outliers as review candidates rather than automatically invalid records.
3. Monitor gross customer charges by payment method and hour, while keeping customer charges separate from platform revenue/profit.
4. Improve location analytics by joining coordinates to a documented geographic-zone reference; rounded coordinates are not official pickup zones.
5. Standardize distance units before reporting fare per kilometer or speed in km/h.
6. Validate the business scope: the provided schema is NYC taxi data, so these results should not be presented as Uber India operational findings.

## Limitations
The supplied file covers 2016-03-01 00:00:00 through 2016-03-10 14:27:09. Results describe this extract only. There are no named zones or direct company commission/cost fields.
