#!/usr/bin/env bash
# Runs all Phase A notebooks on a Linux server, in two parallel chains, then the analysis notebook.
# Usage (inside tmux, from the folder that holds the notebooks):
#   read -rs KAGGLE_API_TOKEN && export KAGGLE_API_TOKEN     # paste the token, nothing is shown or saved
#   ./run_all.sh
set -uo pipefail
cd "$(dirname "$0")"
[ -n "${KAGGLE_API_TOKEN:-}" ] || { echo "KAGGLE_API_TOKEN is not set. Run: read -rs KAGGLE_API_TOKEN && export KAGGLE_API_TOKEN"; exit 1; }
source .venv/bin/activate
mkdir -p executed logs

run() {   # run one notebook; the executed copy goes to executed/, the log to logs/
  local nb="$1"
  echo "$(date '+%H:%M:%S')  START  $nb"
  if jupyter nbconvert --to notebook --execute "$nb" --output-dir executed \
       --ExecutePreprocessor.timeout=-1 --ExecutePreprocessor.kernel_name=fraud > "logs/${nb%.ipynb}.log" 2>&1; then
    echo "$(date '+%H:%M:%S')  DONE   $nb"
  else
    echo "$(date '+%H:%M:%S')  FAILED $nb   (see logs/${nb%.ipynb}.log)"; return 1
  fi
}

chain1() { run A1_ulb.ipynb; run A2_ieee_main.ipynb; run A3_ieee_ablation.ipynb; run A6_walkforward_ulb.ipynb; }
chain2() { run A4_paysim.ipynb; run A6_walkforward_ieee.ipynb; run A6_walkforward_paysim.ipynb; }

chain1 & p1=$!
sleep 60          # let chain 1 download its data first, so the two chains do not fetch at the same moment
chain2 & p2=$!
wait $p1; wait $p2
run A5_analysis.ipynb
echo "All finished. Executed notebooks: executed/   Results: results/"
tar czf results_all.tar.gz --exclude='results/scores' --exclude='results/checkpoints' executed results
echo "Archive to send back: $(pwd)/results_all.tar.gz"
