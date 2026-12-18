from pathlib import Path
import joblib


class Predictor:
    """Pemanggil model demonstrasi berbasis data sintetis."""

    def __init__(self, model_path=None):
        self.model_path = Path(
            model_path or Path(__file__).resolve().parents[2] / "models" / "demo_adaptive_model.joblib"
        )
        self.artifact = None
        self.load()

    def load(self):
        self.artifact = None
        if self.model_path.exists():
            try:
                self.artifact = joblib.load(self.model_path)
            except Exception:
                self.artifact = None
        return self.ready

    @property
    def ready(self):
        return bool(
            self.artifact
            and self.artifact.get("artifact_type") == "synthetic_demo_only"
            and self.artifact.get("feature_names")
        )

    @property
    def status(self):
        if self.ready:
            return "Model demo aktif"
        if self.model_path.exists():
            return "Model demo tidak kompatibel, perlu dilatih ulang"
        return "Model demo belum tersedia"

    def predict(self, quiz_score, previous_average, attempt_count):
        if not self.ready:
            raise RuntimeError("Model demonstrasi belum tersedia atau gagal dimuat.")
        features = [float(quiz_score), float(previous_average), int(attempt_count)]
        label = str(self.artifact["model"].predict([features])[0])
        return {
            "label": label,
            "title": self.artifact["labels"][label],
            "features": dict(zip(self.artifact["feature_names"], features)),
            "demo": True,
        }
