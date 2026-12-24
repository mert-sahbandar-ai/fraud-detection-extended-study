#!/usr/bin/env bash
# One-time setup on Ubuntu: a separate Python 3.13 environment with the same library versions as the Colab runs.
set -euo pipefail
cd "$(dirname "$0")"
command -v uv >/dev/null || { curl -LsSf https://astral.sh/uv/install.sh | sh; export PATH="$HOME/.local/bin:$PATH"; }
uv venv --seed --python 3.13 .venv
source .venv/bin/activate
uv pip install numpy==2.4.6 pandas==2.2.3 scikit-learn==1.6.1 xgboost==3.4.1 matplotlib==3.10.0 kagglehub nbconvert ipykernel
python -m ipykernel install --user --name fraud --display-name "fraud"
python -c "import numpy, pandas, sklearn, xgboost; print('OK', numpy.__version__, pandas.__version__, sklearn.__version__, xgboost.__version__)"
nproc; free -g | head -2; df -h . | tail -1
