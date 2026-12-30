# Walmart retail analytics: holiday stock planning

**Question:** Which Walmart stores and departments need extra stock around holidays and events?

**Short answer:** Time of month matters more than most holidays. The clearest holiday exception is HOUSEHOLD_1 at store TX_1, which rises at US Thanksgiving when sales are normally falling.

## Key findings
- Compared with nearby weeks, sales run about 9% high in early-month weeks (starting the 31st to the 6th) and 8% low in late-month weeks (starting the 17th to the 23rd), even without a major event.
- Super Bowl week looks like the top event (+8%), but that matches a normal early-month week (+9%).
- At US Thanksgiving (late November), HOUSEHOLD_1 at store TX_1 is up 6%, versus down 2% in a normal late-month week. It rose in all five years. The same department at TX_2 shows a similar pattern: up 5%, versus about flat.
- FOODS_2 at store WI_2 falls 47% at Thanksgiving, but it already falls 36% in normal late-month weeks.
- Food-assistance (SNAP) days are one cause of high early-month food sales. Comparing Texas and Wisconsin on the same dates, food sales were about 13 points higher, relative to normal, where it was a SNAP day. Household and hobby sales did not rise.
- Christmas week falls about 16%, partly because stores close on December 25.

## How it works
1. Python notebooks explore the raw data and reshape it to weekly sales by store and department.
2. The weekly files load into a Microsoft Fabric lakehouse.
3. A PySpark notebook builds a star schema: one sales table plus store, department and week tables.
4. A Power BI semantic model adds the relationships and DAX measures.
5. The report shows an overview, a holiday heatmap and an event ranking.

## Files
| File | What it does |
|---|---|
| [01_explore.ipynb](01_explore.ipynb) | First look at the raw sales, calendar and price files |
| [02_reshape.ipynb](02_reshape.ipynb) | Turns daily product sales into weekly store and department sales |
| [03_build_star_schema.ipynb](03_build_star_schema.ipynb) | Builds and checks the star schema in Fabric |
| [04_time_of_month_check.sql](04_time_of_month_check.sql) | Compares event weeks with ordinary weeks at the same time of month |
| [05_measures.dax](05_measures.dax) | The Power BI measures |
| [06_snap_check.ipynb](06_snap_check.ipynb) | Tests whether food-assistance (SNAP) days explain high early-month sales |
| [walmart_dashboard.pdf](walmart_dashboard.pdf) | The report pages |

## How lift is measured
Lift compares a week with the average of the weeks 2 and 3 before and after it. The weeks right beside an event are left out because they often include holiday shopping.

Event weeks were then compared with normal weeks at the same time of month. That second check showed that much of the apparent holiday effect was really time of month.

## How the SNAP effect was tested
Each day's sales were scored against the average for the same store, category and weekday in that month (100 = normal). Texas and Wisconsin pay SNAP on partly different days, so the test compares them on the 373 dates when only one of them had a SNAP day. Anything that affects both states alike on a date, such as a common payday, cancels out.

## Checks
- 19,390 weekly rows: 10 stores x 7 departments x 277 weeks
- $191.2M USD total revenue, the same before and after modelling
- Every sale matches a store, a department and a week

## Limits
- Revenue covers only the 3,049 products in the dataset, not each store's full sales.
- Each event has only about five years of data, so these are starting points to test, not rules.
- The Thanksgiving baseline includes busy December weeks, which makes Thanksgiving look weaker.
- Sales are not the same as demand. A sold-out item records zero sales.
- SNAP days explain only part of the time-of-month pattern. Early-month days without SNAP still beat late-month days for food. Paydays are a possible cause, but the data has no payday dates.
- The SNAP result is about which day people shop. Some of it may be shopping moved from nearby days, so it does not mean SNAP adds 13% to monthly food sales.
- All stores are in the US, so the results may not carry over to Canadian stores, where Thanksgiving is in October.

## Data
Walmart M5 Forecasting data from Kaggle, 2011 to 2016. The files are not included here because of the competition rules.
