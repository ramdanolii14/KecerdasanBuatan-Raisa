python -m venv .venv
source .venv/bin/activate

pip install -e ".[dev]"
python -m src.main
