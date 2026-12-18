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
        self._last = {}

    @Property("QVariantList", notify=dataChanged)
    def materials(self):
        return self.db.materials()

    @Property("QVariantMap", notify=dataChanged)
    def stats(self):
        return self.db.stats()

    @Property(str, notify=dataChanged)
    def modelStatus(self):
        return self.predictor.status

    @Property("QVariantMap", notify=dataChanged)
    def currentMaterial(self):
        return self._selected or {}

    @Property("QVariantMap", notify=dataChanged)
    def lastResult(self):
        return self._last

    @Slot(int)
    def openMaterial(self, material_id):
        self._selected = next((m for m in self.db.materials() if m["id"] == material_id), None)
        self.dataChanged.emit()

    @Slot(int, "QVariantList")
    def submitQuiz(self, material_id, answers):
        correct = [0, 1, 2]
        total = min(len(answers), len(correct))
        score = round(
            sum(1 for i, value in enumerate(answers[:total]) if int(value) == correct[i])
            / max(total, 1) * 100,
            1,
        )
        self.db.save_attempt(material_id, score, list(answers))
        suggestion = recommend(score)
        self._last = {
            "score": score,
            "recommendation": suggestion["title"],
            "detail": suggestion["detail"],
            "prediction": "",
            "predictionStatus": "Model Tugas 4 belum terintegrasi",
        }
        self.dataChanged.emit()
        self.notification.emit("Hasil kuis berhasil disimpan.")

    @Slot()
    def refresh(self):
        self.dataChanged.emit()
