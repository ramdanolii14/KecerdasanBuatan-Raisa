import subprocess
import sys
from pathlib import Path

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

    @Property("QVariantList", notify=dataChanged)
    def questions(self):
        return self.db.questions()

    @Property("QVariantList", notify=dataChanged)
    def attempts(self):
        return self.db.attempts()

    @Property("QVariantMap", notify=dataChanged)
    def stats(self):
        return self.db.stats()

    @Property(str, notify=dataChanged)
    def modelStatus(self):
        return self.predictor.status

    @Property(bool, notify=dataChanged)
    def modelEnabled(self):
        return bool(self.db.setting("model_enabled", True))

    @Property(float, notify=dataChanged)
    def passThreshold(self):
        return float(self.db.setting("pass_threshold", 70))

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
        questions = self.db.questions(material_id)
        if not questions:
            self.notification.emit("Belum ada soal untuk materi ini.")
            return
        correct = sum(1 for i, question in enumerate(questions)
                      if i < len(answers) and int(answers[i]) == int(question["answer"]))
        total = len(questions)
        score = round(correct / total * 100, 1)
        before = self.db.stats()
        prediction = None
        if self.modelEnabled and self.predictor.ready:
            try:
                prediction = self.predictor.predict(score, before["average"], before["attempts"])
            except Exception as exc:
                self.notification.emit(f"Prediksi model gagal: {exc}")
        rule = recommend(score)
        label = prediction["label"] if prediction else rule["label"]
        recommendation = {
            "remedial": ("Perkuat konsep dasar", "Pelajari kembali materi dan ulangi kuis dengan soal latihan."),
            "practice": ("Latihan terarah", "Tinjau jawaban yang keliru dan kerjakan latihan tambahan."),
            "advanced": ("Siap ke materi lanjutan", "Kamu dapat melanjutkan ke topik berikutnya."),
        }
        title, detail = recommendation.get(label, (rule["title"], rule["detail"]))
        stored_prediction = {"label": label, "title": prediction["title"] if prediction else "Aturan nilai",
                             "demo": bool(prediction), "model_used": bool(prediction)}
        self.db.save_attempt(material_id, score, list(answers), stored_prediction, correct, total)
        self._last = {
            "score": score, "correct": correct, "total": total,
            "recommendation": title, "detail": detail,
            "prediction": stored_prediction["title"], "predictionStatus":
                "Prediksi model demo berhasil" if prediction else "Rekomendasi berbasis aturan nilai",
            "predictionLabel": label, "isDemo": bool(prediction),
            "passed": score >= self.passThreshold,
        }
        self.dataChanged.emit()
        self.notification.emit("Nilai, jawaban, prediksi, dan progres berhasil disimpan.")

    @Slot()
    def retrainDemoModel(self):
        script = Path(__file__).resolve().parents[2] / "models" / "train_demo_model.py"
        try:
            completed = subprocess.run(
                [sys.executable, str(script)], check=True, capture_output=True, text=True
            )
            self.predictor.load()
            self.dataChanged.emit()
            self.notification.emit("Model demo berhasil dilatih ulang untuk versi library ini.")
        except (subprocess.CalledProcessError, OSError) as exc:
            detail = exc.stderr.strip() if isinstance(exc, subprocess.CalledProcessError) else str(exc)
            self.notification.emit(f"Training model gagal: {detail[:220]}")

    @Slot(bool)
    def setModelEnabled(self, enabled):
        self.db.set_setting("model_enabled", bool(enabled))
        self.dataChanged.emit()
        self.notification.emit("Pengaturan penggunaan model berhasil disimpan.")

    @Slot(float)
    def setPassThreshold(self, value):
        self.db.set_setting("pass_threshold", max(0, min(100, float(value))))
        self.dataChanged.emit()
        self.notification.emit("Batas kelulusan berhasil disimpan.")

    @Slot(str, "QVariantList", int, str, result=bool)
    def addQuestion(self, question, options, answer, explanation=""):
        try:
            self.db.add_question(question, options, answer, explanation=explanation)
            self.dataChanged.emit()
            self.notification.emit("Soal baru berhasil ditambahkan.")
            return True
        except Exception as exc:
            self.notification.emit(str(exc))
            return False

    @Slot(int, str, "QVariantList", int, str, result=bool)
    def updateQuestion(self, question_id, question, options, answer, explanation=""):
        try:
            if not question.strip() or len(options) < 2 or any(not str(value).strip() for value in options):
                raise ValueError("Pertanyaan dan minimal dua opsi jawaban wajib diisi.")
            self.db.update_question(question_id, question, options, answer, explanation)
            self.dataChanged.emit()
            self.notification.emit("Perubahan soal berhasil disimpan.")
            return True
        except Exception as exc:
            self.notification.emit(str(exc))
            return False

    @Slot(int)
    def deleteQuestion(self, question_id):
        self.db.delete_question(question_id)
        self.dataChanged.emit()
        self.notification.emit("Soal berhasil dihapus.")

    @Slot()
    def resetProgress(self):
        self.db.reset_progress()
        self._last = {}
        self.dataChanged.emit()
        self.notification.emit("Riwayat dan progres belajar berhasil direset.")

    @Slot()
    def refresh(self):
        self.dataChanged.emit()
