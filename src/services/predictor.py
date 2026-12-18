from pathlib import Path

class Predictor:
    """Status dan titik integrasi model. Tidak memprediksi sebelum kontrak fitur diverifikasi."""

    def __init__(self, model_path=None):
        self.model_path = Path(
            model_path or Path(__file__).resolve().parents[2] / "models" / "tugas4_model.joblib"
        )

    @property
    def ready(self):
        return False

    @property
    def status(self):
        if self.model_path.exists():
            return "Artefak model ditemukan, adapter belum dikonfigurasi"
        return "Model Tugas 4 belum dipasang"

    def predict(self, features):
        raise RuntimeError(
            "Pemetaan fitur dan preprocessing model Tugas 4 harus diverifikasi sebelum prediksi."
        )
