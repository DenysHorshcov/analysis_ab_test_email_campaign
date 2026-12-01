"""Load the Python results into the `reporting` schema, the source of the Power BI report.

p-values and confidence intervals are calculated in Python (notebooks 01 and 02),
not in DAX. Run after those notebooks:  python src/load_report_tables.py
"""
import pandas as pd
from scipy import stats
from sqlalchemy import create_engine, text

from load_data import ROOT, URI

CSV_TABLES = {
    "test_results": "data/processed/test_results.csv",
    "segment_uplift": "data/processed/segment_uplift.csv",
    "business_sensitivity": "data/processed/business_sensitivity.csv",
    "balance_checks": "results/eda_balance_checks.csv",
}


def srm_table(group_sizes: pd.Series, threshold: float = 0.001) -> pd.DataFrame:
    """One-row sample ratio mismatch check: chi-square against equal group sizes."""
    chi2, p_value = stats.chisquare(group_sizes.to_numpy())
    return pd.DataFrame([{
        "chi2": chi2,
        "df": len(group_sizes) - 1,
        "p_value": p_value,
        "threshold": threshold,
        "srm_detected": bool(p_value < threshold),
    }])


def main() -> None:
    engine = create_engine(URI.replace("postgresql://", "postgresql+psycopg2://", 1))
    tables = {name: pd.read_csv(ROOT / path) for name, path in CSV_TABLES.items()}
    sizes = pd.read_sql("SELECT segment, COUNT(*) AS n FROM assignments GROUP BY segment", engine)
    tables["srm"] = srm_table(sizes.set_index("segment")["n"])

    with engine.begin() as connection:
        connection.execute(text("CREATE SCHEMA IF NOT EXISTS reporting"))
        for name, frame in tables.items():
            frame.to_sql(name, connection, schema="reporting", if_exists="replace", index=False)
            print(f"reporting.{name}: {len(frame)} rows")


if __name__ == "__main__":
    main()
