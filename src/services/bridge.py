from PySide6.QtCore import QObject, Signal, Slot, Property
from src.services.database import Database
from src.services.predictor import Predictor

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
        before = self.db.stats()
        self.db.save_attempt(material_id, score, list(answers))

        prediction = None
        if self.predictor.ready:
            try:
                prediction = self.predictor.predict(
                    score, before["average"], before["attempts"]
                )
            except Exception as exc:
                self.notification.emit(f"Model demo gagal: {exc}")

        fallback = {
            "remedial": ("Perkuat konsep dasar", "Pelajari kembali materi pengantar, lalu ulangi kuis."),
            "practice": ("Lanjutkan latihan terarah", "Tinjau bagian yang belum dikuasai dan kerjakan latihan tambahan."),
            "advanced": ("Siap ke materi berikutnya", "Pemahamanmu menunjukkan kesiapan untuk topik lanjutan."),
        }
        if prediction:
            title, detail = fallback[prediction["label"]]
            self._last = {
                "score": score,
                "recommendation": title,
                "detail": detail,
                "prediction": prediction["title"],
                "predictionStatus": "Prediksi model demonstrasi berhasil",
                "predictionLabel": prediction["label"],
                "isDemo": True,
            }
        else:
            self._last = {
                "score": score,
                "recommendation": "Hasil tersimpan",
                "detail": "Model demo tidak tersedia. Periksa instalasi dependency dan artefak model.",
                "prediction": "",
                "predictionStatus": "Model demonstrasi tidak aktif",
                "predictionLabel": "",
                "isDemo": True,
            }
        self.dataChanged.emit()
        self.notification.emit("Hasil kuis dan prediksi model demo berhasil diproses.")

    @Slot()
    def refresh(self):
        self.dataChanged.emit()
