import json
import sqlite3
from pathlib import Path
from threading import RLock

from PySide6.QtCore import QStandardPaths
from tinydb import TinyDB, Query


def database_path():
    base = Path(QStandardPaths.writableLocation(QStandardPaths.AppDataLocation))
    base.mkdir(parents=True, exist_ok=True)
    return base / "learning_data.json"


class Database:
    """Local document database backed by TinyDB and a portable JSON file."""

    def __init__(self, path=None):
        self.path = Path(path or database_path())
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self._lock = RLock()
        self.db = TinyDB(self.path, indent=2, ensure_ascii=False)
        self.materials_table = self.db.table("materials")
        self.questions_table = self.db.table("questions")
        self.attempts_table = self.db.table("attempts")
        self.settings_table = self.db.table("settings")
        self._migrate_legacy_sqlite()
        self._seed()

    def close(self):
        self.db.close()

    def _migrate_legacy_sqlite(self):
        marker = Query()
        if self.settings_table.contains(marker.key == "legacy_sqlite_migrated"):
            return
        legacy = self.path.parent / "learning.db"
        if not legacy.exists():
            self.set_setting("legacy_sqlite_migrated", True)
            return
        try:
            with sqlite3.connect(legacy) as old:
                old.row_factory = sqlite3.Row
                table_names = {row[0] for row in old.execute(
                    "SELECT name FROM sqlite_master WHERE type='table'"
                )}
                if "materials" in table_names and not self.materials_table.all():
                    rows = [dict(row) for row in old.execute("SELECT * FROM materials")]
                    if rows:
                        self.materials_table.insert_multiple(rows)
                if "attempts" in table_names and not self.attempts_table.all():
                    rows = [dict(row) for row in old.execute("SELECT * FROM attempts")]
                    for row in rows:
                        try:
                            row["answers"] = json.loads(row.get("answers", "[]"))
                        except (TypeError, json.JSONDecodeError):
                            row["answers"] = []
                        row.setdefault("prediction", {})
                        row.setdefault("correct", 0)
                        row.setdefault("total", 0)
                        row.setdefault("created_at", "")
                    if rows:
                        self.attempts_table.insert_multiple(rows)
            self.set_setting("legacy_sqlite_migrated", True)
        except (sqlite3.Error, OSError, ValueError) as exc:
            raise RuntimeError(f"Could not migrate previous SQLite learning data: {exc}") from exc

    def _seed(self):
        if not self.materials_table.all():
            self.materials_table.insert_multiple([
                {"id": 1, "title": "Pengenalan Jaringan Komputer", "category": "Dasar jaringan",
                 "duration": "8 menit", "level": "Pemula",
                 "body": "Jaringan komputer adalah kumpulan perangkat yang saling terhubung untuk bertukar data dan berbagi sumber daya.\n\nLAN mencakup area terbatas seperti ruang kelas atau gedung. WAN menghubungkan area geografis yang lebih luas. Perangkat jaringan yang umum digunakan antara lain switch, router, dan access point.\n\nMateri contoh. Verifikasi dan lengkapi sumber sebelum digunakan sebagai materi final.",
                 "status": "draft"},
                {"id": 2, "title": "Perangkat dan Topologi Jaringan", "category": "Infrastruktur",
                 "duration": "10 menit", "level": "Menengah",
                 "body": "Switch menghubungkan perangkat dalam satu jaringan lokal, sedangkan router meneruskan paket antarjaringan. Access point menyediakan koneksi nirkabel.\n\nTopologi menggambarkan susunan koneksi perangkat, seperti star, bus, ring, dan mesh.",
                 "status": "draft"},
                {"id": 3, "title": "Alamat IP dan Subnet", "category": "Pengalamatan",
                 "duration": "12 menit", "level": "Lanjutan",
                 "body": "Alamat IP mengidentifikasi antarmuka perangkat pada jaringan. IPv4 menggunakan alamat 32-bit yang ditulis dalam empat oktet desimal. Subnet mask membagi bagian network dan host.",
                 "status": "draft"},
            ])
        if not self.questions_table.all():
            self.questions_table.insert_multiple([
                {"id": 1, "material_id": 1, "question": "Jaringan komputer adalah...",
                 "options": ["Kumpulan perangkat yang saling terhubung", "Satu perangkat tanpa koneksi", "Sistem operasi komputer"],
                 "answer": 0, "explanation": "Jaringan menghubungkan perangkat untuk bertukar data."},
                {"id": 2, "material_id": 1, "question": "Perangkat yang meneruskan paket antarjaringan adalah...",
                 "options": ["Keyboard", "Router", "Monitor"], "answer": 1,
                 "explanation": "Router meneruskan paket di antara jaringan."},
                {"id": 3, "material_id": 1, "question": "Topologi yang menghubungkan perangkat ke satu titik pusat disebut...",
                 "options": ["Ring", "Bus", "Star"], "answer": 2,
                 "explanation": "Topologi star menghubungkan node ke perangkat pusat."},
            ])
        if not self.settings_table.contains(Query().key == "model_enabled"):
            self.settings_table.insert({"key": "model_enabled", "value": True})
        if not self.settings_table.contains(Query().key == "pass_threshold"):
            self.settings_table.insert({"key": "pass_threshold", "value": 70})

    def _all(self, table):
        with self._lock:
            return sorted(table.all(), key=lambda item: item.get("id", 0))

    def materials(self):
        return self._all(self.materials_table)

    def questions(self, material_id=None):
        items = self._all(self.questions_table)
        if material_id is not None:
            items = [item for item in items if item.get("material_id") == material_id]
        return items

    def add_question(self, question, options, answer, material_id=1, explanation=""):
        items = self.questions()
        next_id = max([item.get("id", 0) for item in items] + [0]) + 1
        doc = {"id": next_id, "material_id": int(material_id), "question": question.strip(),
               "options": [str(value).strip() for value in options],
               "answer": int(answer), "explanation": explanation.strip()}
        if not doc["question"] or len(doc["options"]) < 2 or any(not value for value in doc["options"]):
            raise ValueError("Pertanyaan dan minimal dua opsi jawaban wajib diisi.")
        if doc["answer"] < 0 or doc["answer"] >= len(doc["options"]):
            raise ValueError("Indeks jawaban benar tidak valid.")
        self.questions_table.insert(doc)
        return doc

    def update_question(self, question_id, question, options, answer, explanation=""):
        query = Query()
        self.questions_table.update(
            {"question": question.strip(), "options": list(options), "answer": int(answer),
             "explanation": explanation.strip()}, query.id == int(question_id))
    
    def delete_question(self, question_id):
        self.questions_table.remove(Query().id == int(question_id))

    def setting(self, key, default=None):
        row = self.settings_table.get(Query().key == key)
        return row.get("value", default) if row else default

    def set_setting(self, key, value):
        query = Query()
        if self.settings_table.contains(query.key == key):
            self.settings_table.update({"value": value}, query.key == key)
        else:
            self.settings_table.insert({"key": key, "value": value})

    def save_attempt(self, material_id, score, answers, prediction=None, correct=0, total=0):
        rows = self.attempts_table.all()
        attempt_id = max([row.get("id", 0) for row in rows] + [0]) + 1
        self.attempts_table.insert({
            "id": attempt_id, "material_id": int(material_id), "score": float(score),
            "answers": answers, "correct": int(correct), "total": int(total),
            "prediction": prediction or {}, "created_at": __import__("datetime").datetime.now().astimezone().isoformat()
        })
        return attempt_id

    def attempts(self):
        return sorted(self.attempts_table.all(), key=lambda item: item.get("id", 0), reverse=True)

    def stats(self):
        rows = self.attempts_table.all()
        scores = [float(row.get("score", 0)) for row in rows]
        return {"attempts": len(rows), "average": round(sum(scores) / len(scores), 1) if scores else 0,
                "best": max(scores) if scores else 0, "completed_materials": len({r.get("material_id") for r in rows}),
                "total_questions": len(self.questions_table)}
    
    def reset_progress(self):
        self.attempts_table.truncate()
