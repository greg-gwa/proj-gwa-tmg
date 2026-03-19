#!/bin/bash
# ============================================================================
# Load TMG / TargetSmart NJ Sample — CSV → GCS → BigQuery
# ============================================================================
# Uploads NJ_sample.csv to GCS then loads into gwa_data.tmg.
# Source: TargetSmart ANALYTICS_20260210 (10K NJ voter sample, 811 columns)
# ============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
PROJECT="proj-gwa"
DATASET="gwa_data"
TABLE="tmg"
SCHEMA="${PROJECT_DIR}/config/tmg_schema.json"
CSV_PATH="${1:-/Users/moltypa/.openclaw/workspace/proj-gwa-tmg/NJ_sample.csv}"
GCS_PATH="gs://gwa-data/tmg/NJ_sample.csv"

echo "=========================================="
echo "Load TMG / TargetSmart NJ Sample — $(date)"
echo "Source: ${CSV_PATH}"
echo "GCS:    ${GCS_PATH}"
echo "Target: ${PROJECT}:${DATASET}.${TABLE}"
echo "=========================================="

# Step 1: Upload CSV to GCS
echo "Uploading CSV to GCS..."
gsutil cp "${CSV_PATH}" "${GCS_PATH}"

# Step 2: Load from GCS into BigQuery
echo "Loading into BigQuery..."
bq load \
  --source_format=CSV \
  --skip_leading_rows=1 \
  --replace \
  "${PROJECT}:${DATASET}.${TABLE}" \
  "${GCS_PATH}" \
  "${SCHEMA}"

# Step 3: Verify
ROW_COUNT=$(bq query --use_legacy_sql=false --format=csv --quiet \
  "SELECT COUNT(*) as cnt FROM \`${PROJECT}.${DATASET}.${TABLE}\`" \
  | tail -1)

echo ""
echo "Loaded ${ROW_COUNT} TMG records into ${PROJECT}:${DATASET}.${TABLE}."
