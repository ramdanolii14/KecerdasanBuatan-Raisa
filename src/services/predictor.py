from pathlib import Path

class Predictor:
    """Adapter model Tugas 4. Tidak membuat prediksi jika artefak belum tersedia."""

    def __init__(self, model_path=None):
        self.model_path = Path(
            model_path or Path(__file__).resolve().parents[2] / "models" / "tugas4_model.joblib"
        )
        self.model = None
        if self.model_path.exists():
            try:
                import joblib
                self.model = joblib.load(self.model_path)
            except Exception:
                self.model = None

    @property
    def ready(self):
        return self.model is not None

    def predict(self, features):
        if not self.ready:
            return None
        return self.model.predict([features])[0]
