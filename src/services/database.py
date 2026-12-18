import json
import sqlite3
from pathlib import Path
from PySide6.QtCore import QStandardPaths

def database_path():
    base = Path(QStandardPaths.writableLocation(QStandardPaths.AppDataLocation))
    base.mkdir(parents=True, exist_ok=True)
    return base / "learning.db"

class Database:
    def __init__(self, path=None):
        self.path = str(path or database_path())
        self.initialize()

    def connect(self):
        db = sqlite3.connect(self.path)
        db.row_factory = sqlite3.Row
        return db

    def initialize(self):
        with self.connect() as db:
            db.executescript("""
                CREATE TABLE IF NOT EXISTS materials (
                    id INTEGER PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL,
                    duration TEXT NOT NULL, level TEXT NOT NULL, body TEXT NOT NULL,
                    status TEXT NOT NULL DEFAULT 'draft'
                );
                CREATE TABLE IF NOT EXISTS attempts (
                    id INTEGER PRIMARY KEY AUTOINCREMENT, material_id INTEGER NOT NULL,
                    score REAL NOT NULL, answers TEXT NOT NULL, created_at TEXT DEFAULT CURRENT_TIMESTAMP
                );
            """)
            count = db.execute("SELECT COUNT(*) FROM materials").fetchone()[0]
            if count == 0:
                samples = [
                    (1, "Pengenalan Jaringan Komputer", "Dasar jaringan", "8 menit", "Pemula",
                     "Jaringan komputer adalah kumpulan perangkat yang saling terhubung untuk bertukar data dan berbagi sumber daya.\n\nLAN mencakup area terbatas seperti ruang kelas atau gedung. WAN menghubungkan area geografis yang lebih luas. Perangkat jaringan yang umum digunakan antara lain switch, router, dan access point.\n\nDraft materi contoh. Sesuaikan dengan kurikulum dan cantumkan sumber pembelajaran yang telah diverifikasi.", "draft"),
                    (2, "Perangkat dan Topologi Jaringan", "Infrastruktur", "10 menit", "Menengah",
                     "Perangkat jaringan memiliki fungsi berbeda. Switch menghubungkan perangkat dalam satu jaringan lokal, sedangkan router meneruskan paket antarjaringan. Access point menyediakan koneksi nirkabel.\n\nTopologi menggambarkan susunan koneksi perangkat. Contohnya star, bus, ring, dan mesh. Setiap topologi memiliki karakteristik biaya, ketahanan, dan kemudahan pemeliharaan.\n\nDraft materi contoh. Verifikasi dan lengkapi sumber sebelum digunakan sebagai materi final.", "draft"),
                    (3, "Alamat IP dan Subnet", "Pengalamatan", "12 menit", "Lanjutan",
                     "Alamat IP digunakan untuk mengidentifikasi antarmuka perangkat pada jaringan. IPv4 menggunakan alamat 32-bit yang ditulis dalam empat oktet desimal.\n\nSubnet mask membagi bagian network dan host. Perhitungan subnet membantu menentukan rentang alamat yang dapat digunakan dalam sebuah jaringan.\n\nDraft materi contoh. Tambahkan latihan dan sumber sesuai kebutuhan kelas.", "draft")
                ]
                db.executemany("INSERT INTO materials VALUES (?, ?, ?, ?, ?, ?, ?)", samples)

    def materials(self):
        with self.connect() as db:
            return [dict(r) for r in db.execute("SELECT * FROM materials ORDER BY id")]

    def save_attempt(self, material_id, score, answers):
        with self.connect() as db:
            db.execute("INSERT INTO attempts(material_id, score, answers) VALUES (?, ?, ?)",
                       (material_id, score, json.dumps(answers)))

    def stats(self):
        with self.connect() as db:
            row = db.execute("SELECT COUNT(*) n, COALESCE(AVG(score),0) avg FROM attempts").fetchone()
            return {"attempts": row["n"], "average": round(row["avg"], 1)}
