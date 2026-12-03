# MarketIQ Automobile Analysis

SAS programs for automobile market analysis and MSRP prediction. The project uses SAS Viya CAS tables and the built-in `SASHELP.CARS` sample dataset.

## Project dashboard

Open [`docs/index.html`](docs/index.html) in a browser for a three-page interactive dashboard inspired by the Viya screenshots. It includes filters for origin, vehicle type, and drivetrain and charts for market mix, price by vehicle and manufacturer, performance and fuel economy, MSRP distribution, origin mix, and estimated versus actual prices. The dashboard embeds the SASHELP.CARS sample data, so it works locally without a SAS connection. Its browser-side holdout estimates are illustrative and can differ from SAS Viya results. See [`docs/data/README.md`](docs/data/README.md) for data attribution.

## CI/CD

The GitHub Actions workflow at `.github/workflows/ci-cd.yml`:

- Runs for pull requests into `main` and pushes to `main`.
- Checks that SAS programs are present, nonempty, and valid UTF-8, and that the README, dashboard, and MLflow source files exist.
- Packages the SAS programs, dashboard and source data, MLflow setup, this README, and `MarketIQ_ss.pdf` (when present) as a ZIP artifact.
- Uploads the ZIP as a workflow artifact for 30 days.
- Publishes the ZIP as a GitHub Release when a version tag such as `v1.0.0` is pushed.

To publish a release, push a version tag after merging the desired changes into `main`:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Pipeline scope

The workflow checks project packaging and basic source-file integrity. It does not compile or execute the SAS programs or run the MLflow training script, and it does not deploy to SAS Viya. Those actions require a configured SAS runtime or MLflow tracking service, respectively.

## Running in SAS Viya

The programs expect a CAS session and CAS tables in the configured CAS library. Review the CAS library and session references in the `.sas` files for your environment before running them. Start with `00_Setup_Storage.sas` or `Session_Setup.sas`, then follow the numbered analysis and modeling programs.

## MLflow experiment tracking

The [`mlflow_project`](mlflow_project/) folder adds an executable Python tracking path for both price regressions. It logs each model, feature parameters, holdout metrics, coefficients, and test predictions, and registers model versions with tags and `baseline`/`champion` aliases. This runs independently of SAS Viya and uses the same bundled SASHELP.CARS CSV.

Install and launch the local UI from the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r mlflow_project/requirements.txt
bash mlflow_project/start_server.sh
```

In a second terminal, run `source .venv/bin/activate` and `python mlflow_project/train.py`. Then open <http://127.0.0.1:5000>; the Models section shows registry versions, descriptions, tags, and aliases. For a hosted tracking service, set `MLFLOW_TRACKING_URI` to its URL and manage authentication with that provider's secret manager. Never store credentials in Git.

To compare the registered versions without retraining, run `python mlflow_project/compare_registered.py --tracking-uri http://127.0.0.1:5000`. It verifies the models share a seeded test split, logs side-by-side metrics and a report to the experiment, and assigns the `champion` alias to the model with lower holdout MAE.
