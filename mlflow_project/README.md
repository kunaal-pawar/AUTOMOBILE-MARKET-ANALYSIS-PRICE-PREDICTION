# MarketIQ MLflow tracking

This folder adds a reproducible Python MLflow tracking path alongside the SAS programs. It trains the same two model forms already described in the project:

- `horsepower_only`: MSRP predicted from Horsepower.
- `multiple_regression`: MSRP predicted from Horsepower, EngineSize, Cylinders, Weight, MPG_City, and Wheelbase.

Both models use one seeded 80/20 train/test split and are evaluated on the same held-out rows. The script logs parameters, MAE, RMSE, MAPE, R², fitted scikit-learn models, coefficients, and test predictions to one MLflow experiment. The cylinder imputation matches `03_Data_Cleaning.sas`.

## Run a local MLflow tracking server

From the repository root:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r mlflow_project/requirements.txt
bash mlflow_project/start_server.sh
```

Keep that terminal open. In a second terminal, from the repository root:

```bash
source .venv/bin/activate
python mlflow_project/train.py
```

Open <http://127.0.0.1:5000> and select the **MarketIQ Automobile Price Prediction** experiment. Runs and model artifacts are stored locally under `mlflow_project/mlflow.db` and `mlflow_project/mlartifacts/`, which are ignored by Git.

## Use a hosted tracking server

Set `MLFLOW_TRACKING_URI` to the tracking server URL before running `train.py`. Use the service's own secret manager or your shell's secure environment setup for any authentication it requires; do not put credentials in this repository or in chat.

## Scope

This is an MLflow-tracked Python reimplementation of the repository's linear regression models. It does not execute the `.sas` programs or connect to SAS Viya. Python/sklearn model results may differ from Viya because the random split implementation and SAS runtime are different.
