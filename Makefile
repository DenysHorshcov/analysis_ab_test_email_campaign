# Usage: make up | load | queries | analysis | report   (needs: make, Python venv in .venv, .env with DATABASE_URI)
PY = .venv/Scripts/python

.PHONY: up load queries analysis report

up:            # optional Postgres in Docker (host port 5433)
	docker compose up -d

load:          # create the schema and load data/raw/email_hillstrom.csv
	$(PY) src/load_data.py

queries:       # run the analytical SQL and save results/*.csv
	$(PY) src/run_queries.py

analysis:      # unit tests for the statistical functions
	$(PY) -m pytest tests

report:        # load Python results into the reporting schema (source of powerbi/ab_test.pbip)
	$(PY) src/load_report_tables.py
