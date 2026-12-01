# analysis_ab_test_email_campaign

## Synthetic data

`notebooks/03_simulations.ipynb` uses **synthetic data only**: A/A tests, peeking, multiple comparisons, power and a broken-randomization check are simulated with numpy. Only the parameters (baseline conversion rates and group size) come from the real experiment. None of its numbers are results about real customers.

## Power BI report

`powerbi/ab_test.pbip` is a five-page report (experiment result, where the lift comes from, segments, experiment quality, details) saved as a Power BI Project, so the model and the measures are readable text files.

1. Load the data into PostgreSQL: `python src/load_data.py`
2. Load the Python results (p-values and confidence intervals): `python src/load_report_tables.py`
3. Open `powerbi/ab_test.pbip` in Power BI Desktop and press **Refresh**. Use database authentication with your PostgreSQL user. The server and database names are the parameters `PgServer` and `PgDatabase`.
