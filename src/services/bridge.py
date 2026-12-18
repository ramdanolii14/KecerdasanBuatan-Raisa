from PySide6.QtCore import QObject, Signal, Slot, Property
from src.services.database import Database
from src.services.predictor import Predictor
from src.services.adaptation import recommend

class AppBridge(QObject):
    dataChanged = Signal()
    notification = Signal(str)
    def __init__(self):
        super().__init__()
        self.db = Database()
        self.predictor = Predictor()
        self._selected = None
        self._last = None

    @Property("QVariantList", notify=dataChanged)
    def materials(self):
        return self.db.materials()

    @Property("QVariantMap", notify=dataChanged)
    def stats(self):
        return self.db.stats()

    @Property(str, notify=dataChanged)
    def modelStatus(self):
        return "Model Tugas 4 tersedia" if self.predictor.ready else "Model Tugas 4 belum dipasang"

    @Property("QVariantMap", notify=dataChanged)
    def currentMaterial(self):
        return self._selected or {}

    @Property("QVariantMap", notify=dataChanged)
    def lastResult(self):
        return self._last or {}

    @Slot(int)
    def openMaterial(self, material_id):
        self._selected = next((m for m in self.db.materials() if m["id"] == material_id), None)
        self.dataChanged.emit()

    @Slot(int, "QVariantList")
    def submitQuiz(self, material_id, answers):
        correct = [0, 1, 2]
        total = min(len(answers), len(correct))
        score = round(sum(1 for i, value in enumerate(answers[:total]) if int(value) == correct[i]) / max(total, 1) * 100, 1)
        self.db.save_attempt(material_id, score, list(answers))
        prediction = None
        if self.predictor.ready:
            try:
                prediction = str(self.predictor.predict([score]))
            except Exception as exc:
                self.notification.emit(f"Model gagal memproses input: {exc}")
        suggestion = recommend(score)
        self._last = {"score": score, "recommendation": suggestion["title"],
                      "detail": suggestion["detail"], "prediction": prediction or "",
                      "predictionStatus": "Prediksi model berhasil" if prediction is not None else "Belum ada prediksi model"}
        self.dataChanged.emit()
        self.notification.emit("Hasil kuis berhasil disimpan.")

    @Slot()
    def refresh(self):
        self.dataChanged.emit()
