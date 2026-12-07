#!/usr/bin/env bash
# Runs on every container start: remind about auth if it's missing.
set -uo pipefail

adc="$HOME/.config/gcloud/application_default_credentials.json"
account="$(gcloud config get-value account 2>/dev/null)"

if [[ -z "$account" || ! -f "$adc" ]]; then
  cat <<'EOF'

  GCP auth not set up in this container yet. Run once (it persists across rebuilds):

    gcloud auth login --update-adc
    gcloud config set project <PROJECT_ID>
    gcloud auth application-default set-quota-project <PROJECT_ID>

  If the browser redirect doesn't come back, add --no-launch-browser and paste the code.

EOF
else
  echo "gcloud: $account | project: $(gcloud config get-value project 2>/dev/null)"
fi
