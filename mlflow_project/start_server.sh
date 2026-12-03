#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -x ../.venv/bin/mlflow ]]; then
  MLFLOW_CLI="../.venv/bin/mlflow"
else
  MLFLOW_CLI="mlflow"
fi
exec "$MLFLOW_CLI" server --backend-store-uri sqlite:///mlflow.db --host 127.0.0.1 --port 5000
