#!/usr/bin/env python3
"""Train and track MarketIQ price models in MLflow."""

from __future__ import annotations

import argparse
import json
import os
import tempfile
from pathlib import Path

import mlflow
import mlflow.sklearn
import pandas as pd
from mlflow import MlflowClient
from mlflow.models import infer_signature
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
from sklearn.model_selection import train_test_split


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DATA = PROJECT_ROOT / "docs" / "data" / "cars.csv"
TARGET = "MSRP"
OLD_FEATURES = ["Horsepower"]
NEW_FEATURES = ["Horsepower", "EngineSize", "Cylinders", "Weight", "MPG_City", "Wheelbase"]
REGISTERED_MODEL_NAME = "MarketIQ_Automobile_Price_Predictor"
REGISTERED_MODEL_DESCRIPTION = (
    "MSRP prediction model family trained on the 2004 SASHELP.CARS sample. "
    "Versions compare a horsepower-only baseline with multiple linear regression. "
    "Metrics are measured on a seeded 20% holdout set."
)


def read_data(path: Path) -> pd.DataFrame:
    data = pd.read_csv(path)
    required = set(OLD_FEATURES + NEW_FEATURES + [TARGET, "Make", "Model"])
    missing = sorted(required.difference(data.columns))
    if missing:
        raise ValueError(f"Dataset is missing required columns: {', '.join(missing)}")

    # Match the SAS cleaning step: missing cylinder counts are imputed as six.
    data["Cylinders"] = data["Cylinders"].fillna(6)
    # PROC REG uses complete cases for the variables in each model. Use one
    # common complete-case population so the two models share a fair split.
    data = data.dropna(subset=NEW_FEATURES + [TARGET]).copy()
    if len(data) < 20:
        raise ValueError(f"Expected at least 20 usable records; found {len(data)}")
    return data


def metrics(actual: pd.Series, predicted) -> dict[str, float]:
    mse = mean_squared_error(actual, predicted)
    mape = ((actual - predicted).abs() / actual.clip(lower=1)).mean() * 100
    return {
        "MAE": float(mean_absolute_error(actual, predicted)),
        "RMSE": float(mse**0.5),
        "MAPE_pct": float(mape),
        "R2": float(r2_score(actual, predicted)),
    }


def log_model_run(
    data: pd.DataFrame,
    train_index,
    test_index,
    model_name: str,
    features: list[str],
    seed: int,
    test_size: float,
    register_model: bool,
) -> dict[str, object]:
    train = data.loc[train_index]
    test = data.loc[test_index]
    model = LinearRegression()
    model.fit(train[features], train[TARGET])
    predicted = model.predict(test[features])
    run_metrics = metrics(test[TARGET], predicted)

    with mlflow.start_run(run_name=model_name) as run:
        mlflow.set_tags(
            {
                "project": "MarketIQ Automobile Analysis",
                "dataset": "SASHELP.CARS 2004 sample",
                "target": TARGET,
                "model_type": "linear_regression",
                "evaluation": "held-out test set",
            }
        )
        mlflow.log_params(
            {
                "model_name": model_name,
                "features": ",".join(features),
                "test_size": test_size,
                "random_state": seed,
                "train_rows": len(train),
                "test_rows": len(test),
                "imputation_Cylinders": 6,
            }
        )
        mlflow.log_metrics(run_metrics)
        example = train[features].head(5)
        signature = infer_signature(example, model.predict(example))
        model_info = mlflow.sklearn.log_model(
            sk_model=model,
            name=f"{model_name}_model",
            input_example=example,
            signature=signature,
        )

        registered_version = None
        if register_model:
            version_tags = {
                "model_type": model_name,
                "features": ",".join(features),
                "dataset": "SASHELP.CARS 2004 sample",
                "validation_metric": "MAE",
                "validation_mae_usd": f"{run_metrics['MAE']:.2f}",
                "validation_rmse_usd": f"{run_metrics['RMSE']:.2f}",
                "validation_mape_pct": f"{run_metrics['MAPE_pct']:.2f}",
                "validation_r2": f"{run_metrics['R2']:.4f}",
                "release_stage": "candidate",
                "source_run_id": run.info.run_id,
            }
            registered = mlflow.register_model(
                model_uri=model_info.model_uri,
                name=REGISTERED_MODEL_NAME,
                await_registration_for=300,
                tags=version_tags,
            )
            registered_version = str(registered.version)
            MlflowClient().update_model_version(
                name=REGISTERED_MODEL_NAME,
                version=registered_version,
                description=(
                    f"{model_name}: MSRP model using {', '.join(features)}. "
                    f"Holdout MAE ${run_metrics['MAE']:,.2f}, "
                    f"RMSE ${run_metrics['RMSE']:,.2f}, "
                    f"R² {run_metrics['R2']:.4f}."
                ),
            )

        with tempfile.TemporaryDirectory(prefix="marketiq-mlflow-") as temp_dir:
            output = pd.DataFrame(
                {
                    "Make": test["Make"].to_numpy(),
                    "Model": test["Model"].to_numpy(),
                    "Actual_MSRP": test[TARGET].to_numpy(),
                    "Predicted_MSRP": predicted,
                }
            )
            output["Residual"] = output["Actual_MSRP"] - output["Predicted_MSRP"]
            output.to_csv(Path(temp_dir) / "test_predictions.csv", index=False)
            pd.DataFrame(
                {"Feature": features, "Coefficient": model.coef_}
            ).to_csv(Path(temp_dir) / "coefficients.csv", index=False)
            mlflow.log_artifacts(temp_dir, artifact_path="evaluation")

        print(
            f"{model_name}: MAE=${run_metrics['MAE']:,.2f}, "
            f"RMSE=${run_metrics['RMSE']:,.2f}, "
            f"MAPE={run_metrics['MAPE_pct']:.2f}%, R2={run_metrics['R2']:.4f}"
        )
        print(f"  run_id={run.info.run_id}")
        print(f"  model_uri={model_info.model_uri}")
        if registered_version:
            print(f"  registered_model={REGISTERED_MODEL_NAME} version={registered_version}")
        return {
            "run_id": run.info.run_id,
            "model_name": model_name,
            "metrics": run_metrics,
            "model_uri": model_info.model_uri,
            "registered_version": registered_version,
        }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", type=Path, default=DEFAULT_DATA, help="Path to the SASHELP.CARS CSV")
    parser.add_argument(
        "--tracking-uri",
        default=os.getenv("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000"),
        help="MLflow Tracking Server URI (defaults to the local server)",
    )
    parser.add_argument("--experiment", default="MarketIQ Automobile Price Prediction")
    parser.add_argument("--seed", type=int, default=12345)
    parser.add_argument("--test-size", type=float, default=0.20)
    parser.add_argument("--no-register", action="store_true", help="Log runs without adding registry versions")
    args = parser.parse_args()

    if not 0 < args.test_size < 1:
        parser.error("--test-size must be between 0 and 1")

    data_path = args.data.expanduser().resolve()
    data = read_data(data_path)
    train_index, test_index = train_test_split(
        data.index, test_size=args.test_size, random_state=args.seed
    )

    mlflow.set_tracking_uri(args.tracking_uri)
    mlflow.set_experiment(args.experiment)
    print(f"Tracking URI: {mlflow.get_tracking_uri()}")
    print(f"Experiment: {args.experiment}")
    print(f"Dataset: {data_path} ({len(data)} usable rows)")

    results = []
    for model_name, features in (
        ("horsepower_only", OLD_FEATURES),
        ("multiple_regression", NEW_FEATURES),
    ):
        results.append(
            log_model_run(
                data=data,
                train_index=train_index,
                test_index=test_index,
                model_name=model_name,
                features=features,
                seed=args.seed,
                test_size=args.test_size,
                register_model=not args.no_register,
            )
        )

    winner = min(results, key=lambda result: result["metrics"]["MAE"])
    baseline = next(result for result in results if result["model_name"] == "horsepower_only")
    comparison = []
    for metric in ("MAE", "RMSE", "MAPE_pct", "R2"):
        baseline_value = baseline["metrics"][metric]
        improved = (
            (baseline_value - winner["metrics"][metric]) / abs(baseline_value) * 100
            if baseline_value
            else 0.0
        )
        comparison.append(
            {
                "metric": metric,
                "baseline": baseline_value,
                "champion": winner["metrics"][metric],
                "improvement_pct": improved if metric != "R2" else -improved,
                "preferred": "lower" if metric != "R2" else "higher",
            }
        )
    comparison_summary = {
        "selection_metric": "MAE",
        "selection_rule": "Lower held-out MAE is better",
        "baseline_model": baseline["model_name"],
        "baseline_version": baseline["registered_version"],
        "champion_model": winner["model_name"],
        "champion_version": winner["registered_version"],
        "same_seeded_split": True,
        "seed": args.seed,
        "test_size": args.test_size,
        "metrics": comparison,
    }
    with tempfile.TemporaryDirectory(prefix="marketiq-compare-") as temp_dir:
        comparison_path = Path(temp_dir) / "model_comparison.json"
        comparison_path.write_text(json.dumps(comparison_summary, indent=2) + "\n")
        with mlflow.start_run(run_name="model_comparison", nested=False):
            mlflow.set_tags(
                {
                    "project": "MarketIQ Automobile Analysis",
                    "comparison": "horsepower_only_vs_multiple_regression",
                    "selection_metric": "MAE",
                    "winner": winner["model_name"],
                }
            )
            mlflow.log_params(
                {
                    "baseline_model": baseline["model_name"],
                    "champion_model": winner["model_name"],
                    "random_state": args.seed,
                    "test_size": args.test_size,
                    "comparison_rule": "Lower held-out MAE is better",
                }
            )
            for item in comparison:
                mlflow.log_metric(f"baseline_{item['metric']}", item["baseline"])
                mlflow.log_metric(f"champion_{item['metric']}", item["champion"])
                mlflow.log_metric(f"improvement_{item['metric']}_pct", item["improvement_pct"])
            mlflow.log_artifact(str(comparison_path), artifact_path="comparison")
    print("Model comparison (same held-out test rows):")
    for item in comparison:
        direction = "lower is better" if item["metric"] != "R2" else "higher is better"
        print(
            f"  {item['metric']}: baseline={item['baseline']:.4f}, "
            f"champion={item['champion']:.4f}, improvement={item['improvement_pct']:.2f}% "
            f"({direction})"
        )
    print(f"Lower-MAE run: {winner['run_id']}")
    if not args.no_register:
        client = MlflowClient()
        client.update_registered_model(
            name=REGISTERED_MODEL_NAME,
            description=REGISTERED_MODEL_DESCRIPTION,
        )
        client.set_registered_model_tag(REGISTERED_MODEL_NAME, "project", "MarketIQ")
        client.set_registered_model_tag(REGISTERED_MODEL_NAME, "target", "MSRP")
        client.set_registered_model_tag(REGISTERED_MODEL_NAME, "dataset", "SASHELP.CARS 2004 sample")
        champion = winner
        client.set_registered_model_alias(
            REGISTERED_MODEL_NAME, "baseline", baseline["registered_version"]
        )
        client.set_registered_model_alias(
            REGISTERED_MODEL_NAME, "champion", champion["registered_version"]
        )
        client.set_model_version_tag(
            REGISTERED_MODEL_NAME, baseline["registered_version"], "release_stage", "baseline"
        )
        client.set_model_version_tag(
            REGISTERED_MODEL_NAME, champion["registered_version"], "release_stage", "champion"
        )
        client.set_model_version_tag(
            REGISTERED_MODEL_NAME, baseline["registered_version"], "comparison_role", "baseline"
        )
        client.set_model_version_tag(
            REGISTERED_MODEL_NAME, champion["registered_version"], "comparison_role", "champion"
        )
        improvement = (baseline["metrics"]["MAE"] - champion["metrics"]["MAE"]) / baseline["metrics"]["MAE"] * 100
        client.update_model_version(
            name=REGISTERED_MODEL_NAME,
            version=champion["registered_version"],
            description=(
                f"CHAMPION: {champion['model_name']} using {', '.join(NEW_FEATURES)}. "
                f"Same seeded holdout as baseline. MAE ${champion['metrics']['MAE']:,.2f} "
                f"vs baseline ${baseline['metrics']['MAE']:,.2f} ({improvement:.2f}% lower); "
                f"RMSE ${champion['metrics']['RMSE']:,.2f}; R² {champion['metrics']['R2']:.4f}."
            ),
        )
        client.update_model_version(
            name=REGISTERED_MODEL_NAME,
            version=baseline["registered_version"],
            description=(
                f"BASELINE: horsepower_only using Horsepower. Same seeded holdout as champion. "
                f"MAE ${baseline['metrics']['MAE']:,.2f}; "
                f"RMSE ${baseline['metrics']['RMSE']:,.2f}; R² {baseline['metrics']['R2']:.4f}."
            ),
        )
        print(
            f"Registry aliases: baseline -> v{baseline['registered_version']}; "
            f"champion -> v{champion['registered_version']}"
        )
    print("Open the MLflow UI at the Tracking URI to inspect both runs and model artifacts.")


if __name__ == "__main__":
    main()
