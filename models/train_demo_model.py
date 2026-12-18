"""Train a reproducible synthetic demo classifier. Not the academic Assignment 4 model."""
from pathlib import Path
import argparse
import joblib
import numpy as np
from sklearn.tree import DecisionTreeClassifier

ROOT = Path(__file__).resolve().parents[1]


def train(output_path=None):
    rng = np.random.default_rng(42)
    features = []
    labels = []
    for _ in range(1200):
        score = float(rng.uniform(0, 100))
        previous_average = float(rng.uniform(0, 100))
        attempts = int(rng.integers(0, 16))
        if score < 55 or (score < 68 and previous_average < 60):
            label = "remedial"
        elif score >= 82 and previous_average >= 75 and attempts >= 1:
            label = "advanced"
        else:
            label = "practice"
        features.append([score, previous_average, attempts])
        labels.append(label)

    model = DecisionTreeClassifier(max_depth=5, random_state=42, min_samples_leaf=8)
    model.fit(np.asarray(features), np.asarray(labels))
    artifact = {
        "model": model,
        "feature_names": ["quiz_score", "previous_average", "attempt_count"],
        "labels": {
            "remedial": "Perlu penguatan konsep",
            "practice": "Latihan terarah",
            "advanced": "Siap ke materi lanjutan",
        },
        "artifact_type": "synthetic_demo_only",
        "training_rows": len(features),
        "random_state": 42,
    }
    destination = Path(output_path) if output_path else ROOT / "models" / "demo_adaptive_model.joblib"
    destination.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(artifact, destination, compress=3)
    return destination


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Train the synthetic demo model.")
    parser.add_argument("--output", help="Optional output path for the model artifact.")
    args = parser.parse_args()
    print(f"Demo model saved to {train(args.output)}. Synthetic data only.")
