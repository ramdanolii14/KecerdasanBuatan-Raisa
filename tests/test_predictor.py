import subprocess
import sys
from pathlib import Path

from src.services.predictor import Predictor


def test_demo_model_can_be_trained_and_loaded():
    root = Path(__file__).resolve().parents[1]
    subprocess.run([sys.executable, str(root / "models" / "train_demo_model.py")], check=True)
    predictor = Predictor()
    assert predictor.ready
    result = predictor.predict(35, 40, 0)
    assert result["label"] in {"remedial", "practice", "advanced"}
    assert result["demo"] is True
