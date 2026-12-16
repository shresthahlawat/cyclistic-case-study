# Cyclistic case study: how do casual riders and annual members ride differently?

Capstone project for the Google Data Analytics Certificate. Analysis of 4.4 million Divvy bike-share trips (June to November 2026) using SQL (BigQuery) and a Tableau Public dashboard.

**Live dashboard:** [Cyclistic rider analysis on Tableau Public](https://public.tableau.com/app/profile/shresth.ahlawat/viz/Cyclisticrideranalysis/Dashboard1)

![Dashboard](images/dashboard.png)

## Business task

Cyclistic's marketing director, Lily Moreno, wants to grow annual memberships. The question: **how do annual members and casual riders use Cyclistic bikes differently**, so the marketing team can design a campaign that converts casual riders into members?

*(Cyclistic is the fictional company from the Google case study. The data is real public data from Divvy, Chicago's bike-share system.)*

## Executive summary

Members take 62.2% of rides and casual riders 37.8%, so casual riders are a large group worth converting. Casual riders ride longer (median 11 minutes against 8) and lean towards weekends (38% of their rides, against 24% for members). Members ride on weekdays, with a sharp 8 am commute peak that casual riders lack. Casual riding also drops off faster as autumn arrives: from July to November, casual rides fell 64% and member rides 37%. I recommend a weekend-focused membership offer, marketing timed to weekends, and a conversion push early in the season.

## Data

| Detail | Record |
| --- | --- |
| Source | [Divvy public trip data](https://divvybikes.com/system-data), used under the [Divvy Data License Agreement](https://www.divvybikes.com/data-license-agreement) |
| Period | June to November 2026 (6 monthly files) |
| Size | 4,487,553 trips, 13 columns, one row per trip |
| Tools | Google Colab (load), BigQuery SQL (clean and analyze), Tableau Public (dashboard) |

### ROCCC check

- **Reliable:** Divvy's own trip records, recorded by the bike system. No duplicate ride IDs. Not independently audited.
- **Original:** First-party data from the bike-share operator.
- **Comprehensive:** Every recorded trip, but no rider IDs, demographics or pricing, and 21% of trips have no station name.
- **Current:** The newest complete months available when downloaded.
- **Cited:** Divvy trip data under the Divvy Data License Agreement.

## Cleaning

Six monthly files were loaded into BigQuery and merged into one table (4,487,553 rows, no duplicate ride IDs). The cleaned table keeps rides between 60 seconds and 24 hours.

| Step | Rows |
| --- | --- |
| Rows loaded | 4,487,553 |
| Removed: under 60 seconds (false starts and re-docks; includes 249 trips whose end time was not after the start) | 108,977 |
| Removed: 24 hours or longer (likely lost or unreturned bikes) | 3,427 |
| **Rows after cleaning** | **4,375,149** (112,404 removed, about 2.5%) |

Other notes:

- About 21% of trips have no start or end station (935,002 and 980,068 rows). I kept these rows and skipped them only in station-based analysis.
- 61 rides carry a May start date but sit in the June file. They are left out of the monthly chart.
- Added columns: ride length in minutes, day of week, start hour, and month.

## Key findings

**1. Casual riders lean towards weekends; members lean towards weekdays.** Saturday and Sunday make up about 38% of casual rides but 24% of member rides. On Saturday casual riders nearly match members (356,148 rides against about 361,000), but Monday to Thursday members ride 2.0 to 2.3 times as often.

**2. Casual rides are longer.** The median casual ride is 11 minutes against 8 for members (averages: 17.5 against 11.7). Casual rides are longest at weekends, at about 20 minutes. I use the median as the typical ride because a few very long rides pull both averages up.

**3. Members have a morning commute peak; casual riders do not.** Members peak sharply at 8 am (193,165 rides against 58,313 for casual riders). Both groups peak at 5 pm (members 287,894, casual 151,561).

**4. Casual riding falls faster into autumn.** From July to November casual rides fell 64% (345,551 to 124,205) and member rides fell 37% (500,460 to 314,896). Casual riders' share of all rides dropped from 40.8% to 28.3%.

**Not a finding:** both groups mostly ride electric bikes (77.0% of casual rides, 71.1% of member rides), so bike type separates them only weakly.

## Recommendations

**1. Offer a weekend-focused membership.**
Casual riders nearly match members at weekends but are far behind on weekdays. Test a weekend-only or discounted-weekend tier. It fits how casual riders already ride, so it is a smaller step than a full annual membership. *Measure:* sign-ups for the tier and later upgrades to a full membership.

**2. Time the marketing for weekends, and for the evening peak that casual riders share with members.**
Casual riders ride most on Saturday and Sunday, and their longer rides (median 11 minutes against 8) suggest leisure use. Run promotions in the app and at busy docks on weekends. On weekdays, the 4 to 7 pm peak is shared with members, so a message there can reach casual riders who already ride at commute time. Measure: sign-up rate against the same days before the campaign.

**3. Start the campaign early in the season.**
Casual volume falls faster than member volume as the weather cools. Run the main conversion push in summer, when the most casual riders are active. *Measure:* monthly conversions, compared year over year.

## Limitations

- No rider IDs, so I can't follow one person from casual to member, and one casual rider taking many trips can't be told apart from many riders.
- No pricing data, so the savings arguments in the recommendations are hypotheses to test.
- About 21% of trips have no station name, so station results would cover only about 79% of rides.
- Only six months (June to November), so there is no winter or spring pattern and no full-year seasonality claim.

## Repository contents

```
cyclistic-case-study/
├── README.md
├── scripts/
│   └── 00_load_to_bigquery.py   # Colab script: downloads the 6 monthly files and loads them into BigQuery
├── sql/
│   ├── 01_merge_and_check.sql
│   ├── 02_clean.sql
│   └── 03_analysis.sql
├── q3_weekday.csv      (data behind the dashboard charts)
├── q4_hour.csv
├── q5_month.csv
└── images/
    └── dashboard.png
```

The raw Divvy trip files are not included because of their size. Download them from the Divvy link above.

## About

Built by Shresth Ahlawat as the capstone of the Google Data Analytics Certificate.
