#!/usr/bin/env python3
"""Compare registered baseline/champion runs and annotate their MLflow versions."""

from __future__ import annotations

import argparse
import json
import tempfile
from pathlib import Path

import mlflow
from mlflow import MlflowClient


MODEL_NAME = "MarketIQ_Automobile_Price_Predictor"
METRICS = ("MAE", "RMSE", "MAPE_pct", "R2")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tracking-uri", default="http://127.0.0.1:5000")
    parser.add_argument("--model", default=MODEL_NAME)
    args = parser.parse_args()

    mlflow.set_tracking_uri(args.tracking_uri)
    client = MlflowClient()
    model = client.get_registered_model(args.model)
    versions = client.search_model_versions(f"name='{args.model}'")
    by_name: dict[str, list] = {"horsepower_only": [], "multiple_regression": []}
    for version in versions:
        model_type = version.tags.get("model_type", "")
        if model_type in by_name:
            by_name[model_type].append(version)
    if not by_name["horsepower_only"] or not by_name["multiple_regression"]:
        raise SystemExit(
            "Registry needs one horsepower_only baseline and one multiple_regression version. "
            "Run train.py once to create both versions."
        )

    # Use the most recent version for each model family if the registry contains reruns.
    baseline_version = max(by_name["horsepower_only"], key=lambda item: int(item.version))
    multiple_version = max(by_name["multiple_regression"], key=lambda item: int(item.version))
    baseline_run = client.get_run(baseline_version.run_id)
    multiple_run = client.get_run(multiple_version.run_id)
    seed_a = baseline_run.data.params.get("random_state")
    seed_b = multiple_run.data.params.get("random_state")
    size_a = baseline_run.data.params.get("test_size")
    size_b = multiple_run.data.params.get("test_size")
    if (seed_a, size_a) != (seed_b, size_b):
        raise SystemExit("The registered models use different splits; retrain together for a fair comparison.")

    lower_mae = baseline_run.data.metrics["MAE"] <= multiple_run.data.metrics["MAE"]
    winner_version = baseline_version if lower_mae else multiple_version
    loser_version = multiple_version if lower_mae else baseline_version
    winner_run = baseline_run if lower_mae else multiple_run
    loser_run = multiple_run if lower_mae else baseline_run
    metrics = []
    for key in METRICS:
        base_value = baseline_run.data.metrics[key]
        champ_value = winner_run.data.metrics[key]
        # Positive improvement means movement in the preferred direction.
        improvement = (
            (base_value - champ_value) / abs(base_value) * 100
            if key != "R2" and base_value
            else ((champ_value - base_value) / abs(base_value) * 100 if base_value else 0.0)
        )
        metrics.append(
            {
                "metric": key,
                "baseline": base_value,
                "champion": champ_value,
                "improvement_pct": improvement,
                "preferred_direction": "higher" if key == "R2" else "lower",
            }
        )

    client.set_registered_model_alias(args.model, "baseline", baseline_version.version)
    client.set_registered_model_alias(args.model, "champion", winner_version.version)
    for version, role, run in (
        (baseline_version, "baseline", baseline_run),
        (winner_version, "champion", winner_run),
    ):
        client.set_model_version_tag(args.model, version.version, "comparison_role", role)
        client.set_model_version_tag(args.model, version.version, "release_stage", role)
        client.set_model_version_tag(args.model, version.version, "validation_mae_usd", f"{run.data.metrics['MAE']:.2f}")
        client.set_model_version_tag(args.model, version.version, "validation_rmse_usd", f"{run.data.metrics['RMSE']:.2f}")
        client.set_model_version_tag(args.model, version.version, "validation_r2", f"{run.data.metrics['R2']:.4f}")
    client.update_model_version(
        args.model,
        baseline_version.version,
        description=(
            f"BASELINE: horsepower_only, version {baseline_version.version}. "
            f"Same seeded holdout as champion. MAE ${baseline_run.data.metrics['MAE']:,.2f}; "
            f"RMSE ${baseline_run.data.metrics['RMSE']:,.2f}; R² {baseline_run.data.metrics['R2']:.4f}."
        ),
    )
    client.update_model_version(
        args.model,
        winner_version.version,
        description=(
            f"CHAMPION: {winner_version.tags.get('model_type')} version {winner_version.version}. "
            f"MAE ${winner_run.data.metrics['MAE']:,.2f} vs baseline "
            f"${baseline_run.data.metrics['MAE']:,.2f}; RMSE ${winner_run.data.metrics['RMSE']:,.2f}; "
            f"R² {winner_run.data.metrics['R2']:.4f}."
        ),
    )

    report = {
        "registered_model": args.model,
        "selection_metric": "MAE",
        "selection_rule": "Lower held-out MAE is better",
        "baseline": {"model": "horsepower_only", "version": baseline_version.version, "run_id": baseline_version.run_id},
        "champion": {"model": winner_version.tags.get("model_type"), "version": winner_version.version, "run_id": winner_version.run_id},
        "other_candidate": {"version": loser_version.version, "run_id": loser_version.run_id},
        "same_seeded_split": True,
        "random_state": seed_a,
        "test_size": size_a,
        "metrics": metrics,
    }
    with tempfile.TemporaryDirectory(prefix="marketiq-model-comparison-") as temp_dir:
        report_path = Path(temp_dir) / "model_comparison.json"
        report_path.write_text(json.dumps(report, indent=2) + "\n")
        experiment = client.get_experiment_by_name("MarketIQ Automobile Price Prediction")
        with mlflow.start_run(experiment_id=experiment.experiment_id, run_name="registered_model_comparison"):
            mlflow.set_tags(
                {
                    "project": "MarketIQ Automobile Analysis",
                    "comparison": "horsepower_only_vs_multiple_regression",
                    "selection_metric": "MAE",
                    "winner": winner_version.tags.get("model_type", "unknown"),
                }
            )
            mlflow.log_params(
                {
                    "baseline_version": baseline_version.version,
                    "champion_version": winner_version.version,
                    "random_state": seed_a,
                    "test_size": size_a,
                }
            )
            for item in metrics:
                mlflow.log_metric(f"baseline_{item['metric']}", item["baseline"])
                mlflow.log_metric(f"champion_{item['metric']}", item["champion"])
                mlflow.log_metric(f"improvement_{item['metric']}_pct", item["improvement_pct"])
            mlflow.log_artifact(str(report_path), artifact_path="comparison")

    print(f"{model.name}: baseline v{baseline_version.version}; champion v{winner_version.version}")
    print("Both versions use the same seeded test split.")
    for item in metrics:
        print(
            f"{item['metric']}: baseline={item['baseline']:.4f}, "
            f"champion={item['champion']:.4f}, preferred-direction improvement="
            f"{item['improvement_pct']:.2f}%"
        )
    print("Open Models for versions/aliases, or Experiments → registered_model_comparison for the report.")


if __name__ == "__main__":
    main()
