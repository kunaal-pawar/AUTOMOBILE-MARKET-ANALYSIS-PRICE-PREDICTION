# MarketIQ MLflow tracking

This folder adds a reproducible Python MLflow tracking path alongside the SAS programs. It trains the same two model forms already described in the project:

- `horsepower_only`: MSRP predicted from Horsepower.
- `multiple_regression`: MSRP predicted from Horsepower, EngineSize, Cylinders, Weight, MPG_City, and Wheelbase.

Both models use one seeded 80/20 train/test split and are evaluated on the same held-out rows. The script logs parameters, MAE, RMSE, MAPE, R², fitted scikit-learn models, coefficients, and test predictions to one MLflow experiment. It also registers each trained model version in `MarketIQ_Automobile_Price_Predictor`, with model/version descriptions and metric tags. After comparison, the lower-MAE version receives the `champion` alias, while the horsepower-only model is marked `baseline`. The cylinder imputation matches `03_Data_Cleaning.sas`.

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

Open <http://127.0.0.1:5000>, then open **Models** to view the registered model and its versions, tags, and aliases. Open **Experiments** → **MarketIQ Automobile Price Prediction** to inspect the runs and metrics. Runs, model versions, and artifacts are stored locally under `mlflow_project/mlflow.db` and `mlflow_project/mlartifacts/`, which are ignored by Git.

To compare the versions already in the registry and add an explicit comparison run without retraining or creating new model versions:

```bash
python mlflow_project/compare_registered.py --tracking-uri http://127.0.0.1:5000
```

The utility uses the existing registered model runs, verifies that both were evaluated with the same seeded split, assigns the `baseline` and `champion` aliases based on held-out MAE, updates version descriptions/tags, and logs a side-by-side comparison run with an artifact under **Experiments**. Lower MAE, RMSE, and MAPE are preferred; higher R² is preferred. Use **Models** to review versions and aliases, and **Experiments** → `registered_model_comparison` to review the metrics and report artifact.

The selected version can be loaded by its alias in Python:

```python
import mlflow

model = mlflow.pyfunc.load_model(
    "models:/MarketIQ_Automobile_Price_Predictor@champion"
)
```

## Use a hosted tracking server

Set `MLFLOW_TRACKING_URI` to the tracking server URL before running `train.py`. Use the service's own secret manager or your shell's secure environment setup for any authentication it requires; do not put credentials in this repository or in chat.

## Scope

This is an MLflow-tracked Python reimplementation of the repository's linear regression models. It does not execute the `.sas` programs or connect to SAS Viya. Python/sklearn model results may differ from Viya because the random split implementation and SAS runtime are different.
