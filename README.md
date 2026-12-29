# Walmart retail analytics: holiday stock planning

**Question:** Which Walmart stores and departments need extra stock around holidays and events?

**Short answer:** Time of month matters more than most holidays. The clearest holiday exception is HOUSEHOLD_1 at store TX_1, which rises at US Thanksgiving when sales are normally falling.

## Key findings
- Sales run about 9% high early in the month and 8% low late in the month, even without a major event.
- Super Bowl week looks like the top event (+8%), but that matches a normal early-month week (+9%).
- At US Thanksgiving (late November), HOUSEHOLD_1 at store TX_1 is up 6%, versus down 2% in a normal late-month week. It rose in all five years.
- FOODS_2 at store WI_2 falls 47% at Thanksgiving, but it already falls 36% in normal late-month weeks.
- Christmas week falls about 16%, partly because stores close on December 25.

## How it works
1. Python notebooks explore the raw data and reshape it to weekly sales by store and department.
2. The weekly files load into a Microsoft Fabric lakehouse.
3. A PySpark notebook builds a star schema: one sales table plus store, department and week tables.
4. A Power BI semantic model adds the relationships and DAX measures.
5. The report shows an overview, a holiday heatmap and an event ranking.

## How lift is measured
Lift compares a week with the average of the weeks 2 and 3 before and after it. The weeks right beside an event are left out because they often include holiday shopping.

Event weeks were then compared with normal weeks at the same time of month. That second check showed that much of the apparent holiday effect was really time of month.

## Checks
- 19,390 weekly rows: 10 stores x 7 departments x 277 weeks
- $191.2M USD total revenue, the same before and after modelling
- Every sale matches a store, a department and a week

## Limits
- Each event has only about five years of data, so these are starting points to test, not rules.
- The Thanksgiving baseline includes busy December weeks, which makes Thanksgiving look weaker.
- Sales are not the same as demand. A sold-out item records zero sales.
- The cause of the time-of-month pattern was not tested.
- All stores are in the US, so the results may not carry over to Canadian stores, where Thanksgiving is in October.

## Data
Walmart M5 Forecasting data from Kaggle, 2011 to 2016. The files are not included here because of the competition rules.
