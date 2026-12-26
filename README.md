# Small Bottles, Big Shift: Iowa Spirits Outlook for 2027

**Iowa club and grocery stores are buying less liquor, but small bottles of ready-to-drink cocktails are growing. Grocers should give them more shelf space.**

![Dashboard](dashboard/dashboard.png)

## What I found

All years end in November.

1. **The market is down 12% from its peak.** Club and grocery spirits purchases fell from $204.2M in 2021 to $179.3M in 2026.
2. **Small bottles are carrying ready-to-drink.** In grocery, 375 ml cocktails went from zero before April 2020 to $1.50M in 2026, or 33% of ready-to-drink sales. Without them, the category would be the same size it was in 2017, about $3.1M.
3. **Big bottles are fading.** Last year 375 ml gained $154K while 1.75 L lost $143K.

## Recommendation

Give 375 ml and 750 ml cocktails more shelf space, taken from 1.75 L. Review in six months, because 375 ml growth is slowing: 15% in 2025, then 11% in 2026.

## 2027 forecast

I expect grocery ready-to-drink sales to grow about 2%, within a range of 0% to 6%.

The model predicts 5.8%. I went lower because 375 ml growth is slowing and the April sales peak has shrunk two years in a row. The range is my judgment, not a statistical interval.

### How I tested it

I gave BigQuery's `AI.FORECAST` data through November 2025 and compared its next 12 months with what happened. I also compared it with a simple guess: the same sales as last year.

| 12-month total | Model miss | Simple guess miss |
|---|---|---|
| Grocery, all spirits | +2.7% | +2.3% |
| Grocery ready-to-drink | -1.4% | -2.0% |
| Club, all spirits | +5.8% | +3.8% |
| Club ready-to-drink | +35.7% | +31.4% |

**The simple guess beat the model on 7 of 10 series.** The model also guessed too high on 8 of 10. That is why I don't publish a club ready-to-drink forecast.

## Data limits

- Sales are what stores bought from the state, not what shoppers bought.
- Results apply to Iowa, not the whole country.
- Canned cocktails sold through beer wholesalers are likely missing.
- Channels are matched by store name: Sam's Club and Costco for club, Hy-Vee and Fareway for grocery. Club is only 13 stores.
- The forecast was tested on one year.

## How to run it

1. Create a BigQuery dataset named `spirits_review` in the US region.
2. Download [Iowa Liquor Sales, 2026](https://data.iowa.gov/catalog/dataset/1263) and load it as `spirits_review.iowa_2026_raw`.
3. Run the files in `sql/` in order.
4. Open the Power BI file in `dashboard/`.

| File | What it does |
|---|---|
| `01_monthly_channel.sql` | Monthly sales by channel and spirit, through April 2026 |
| `02_monthly_full.sql` | Adds May to November 2026 |
| `03_channel_by_spirit.sql` | Which spirits are gaining or losing |
| `04_rtd_by_size.sql` | Ready-to-drink sales by bottle size |
| `05_club_items.sql` | Club items by year |
| `06_backtest.sql` | Tests the forecast against known results |
| `07_forecast_2027.sql` | Forecast through December 2027 |

## Tools

BigQuery SQL, BigQuery `AI.FORECAST`, Power BI. I used Claude to help write SQL and review results.

## Source

State of Iowa, Department of Revenue: Iowa Liquor Sales, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Historical data comes from the BigQuery public dataset `bigquery-public-data.iowa_liquor_sales`. I grouped and combined the data.
