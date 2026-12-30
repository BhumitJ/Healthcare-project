# Healthcare Outcome Risk: SQL analysis, risk model, and a model audit
A practice project. It covers a PostgreSQL schema with validation and analysis queries, a scikit-learn risk model, a small Streamlit app, and an audit of the model.

**All data is synthetic.** It was generated to mirror the structure of an example dataset (5,000 patients, 14,689 lab results). There are no real patients, and nothing here is clinical advice.

## Main finding
The first model predicted adverse outcomes at AUC 0.83, but most of that came from treatment cost (generated from the outcome) and length of stay (only known after discharge). Using only information available at admission (age and abnormal lab count), AUC falls to about 0.65. The saved model is class-weighted, which catches about 58% of adverse cases at 35% precision.

## What is in the repo

```
data/                 4 CSVs: patients, diagnosis, outcomes, labs (synthetic)
sql/
  00_init.sql         create database, tables, constraints, load CSVs
  01_data_checks.sql  validation: row counts, orphans, duplicates, missing labs, date logic
  02_analysis.sql     9 queries: joins, aggregates, a CTE, window functions
notebooks/
  risk_model.ipynb    build the model, audit it for leakage, save
app/streamlit_app.py  prediction demo
models/risk_model.joblib  saved admission-time model
```

## Run it

Python 3.10+ and PostgreSQL 14+ (tested on 16).

```bash
pip install -r requirements.txt

# 1. SQL (run from the repository root; the script creates a database called healthcare_risk)
psql -U postgres -f sql/00_init.sql
psql -U postgres -d healthcare_risk -f sql/01_data_checks.sql
psql -U postgres -d healthcare_risk -f sql/02_analysis.sql

# 2. Notebook (open it from the notebooks/ folder; it writes models/risk_model.joblib)
jupyter lab notebooks/risk_model.ipynb

# 3. App
streamlit run app/streamlit_app.py
```

If scikit-learn warns about a version mismatch when loading the model, re-run the notebook to regenerate `models/risk_model.joblib` with your installed version.

## Data quirks the queries handle

- 347 of 5,000 patients have no lab rows, so analysis queries use `LEFT JOIN` where those patients should stay in.
- Patient names are not unique; `PatientID` is the key.
- The lab table has no timestamps, so lab trends over time cannot be built.

## Limitations
Synthetic data, a weak admission-time model (AUC about 0.65), one train/test split, simplified one-sided abnormal-lab rules (three of six tests), and no external validation. The app is a demo of the workflow, not a clinical tool.
