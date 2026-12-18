# Ruang Belajar Adaptif

Aplikasi desktop native untuk pembelajaran adaptif berbasis Python, PySide6, Qt Quick/QML, TinyDB (NoSQL dokumen lokal), dan scikit-learn. Target sistem operasi: Linux dan Windows.

## Fitur interaktif
- Dashboard dengan statistik nilai, percobaan, dan materi.
- Pustaka materi dan pembaca materi.
- Kuis mengambil soal langsung dari bank soal NoSQL.
- Nilai dihitung dari kunci jawaban yang tersimpan, bukan dari data hard-coded di UI.
- Bank soal dapat ditambah dan dihapus dari halaman Pengaturan.
- Pengaturan penggunaan model AI demo dapat diaktifkan atau dinonaktifkan.
- Batas nilai kelulusan dapat diubah dan disimpan.
- Prediksi model atau fallback aturan nilai memengaruhi rekomendasi belajar.
- Riwayat percobaan, jawaban, nilai, dan label rekomendasi tersimpan secara lokal.
- Progres dihitung dari riwayat percobaan yang tersimpan.

## Penyimpanan NoSQL
Data disimpan sebagai dokumen JSON melalui TinyDB, bukan SQLite. Lokasi file:
- Linux: direktori data aplikasi pengguna, biasanya `~/.local/share/Raisa Project/learning_data.json`.
- Windows: direktori data aplikasi pengguna di bawah `%APPDATA%` atau lokasi AppData yang ditentukan Qt.

Database memiliki koleksi `materials`, `questions`, `attempts`, dan `settings`. File data tidak disimpan di folder repository agar tidak ikut ter-commit.

## Menjalankan di Linux
```bash
git clone https://github.com/ramdanolii14/KecerdasanBuatan-Raisa.git
cd KecerdasanBuatan-Raisa
python -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"
python -m src.main
```

## Menjalankan di Windows PowerShell
```powershell
git clone https://github.com/ramdanolii14/KecerdasanBuatan-Raisa.git
cd KecerdasanBuatan-Raisa
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -e ".[dev]"
python -m src.main
```

## Menguji
```bash
pytest
ruff check .
```

## Model demo
Model tersimpan di `models/demo_adaptive_model.joblib`. Model demonstrasi dilatih dengan data sintetis. Ini hanya untuk pengujian alur integrasi, bukan model Tugas 4 dan bukan bukti akurasi akademik. Model dapat dinonaktifkan melalui Pengaturan. Jika artefak tidak kompatibel dengan versi scikit-learn lokal, latih ulang dengan `python models/train_demo_model.py`.

## Struktur
- `src/main.py`: entry point desktop.
- `src/services/database.py`: penyimpanan dokumen NoSQL lokal.
- `src/services/predictor.py`: pemuatan model dan inferensi.
- `src/services/bridge.py`: penghubung Python dan QML, logika kuis, nilai, dan progres.
- `ui/Main.qml`: antarmuka desktop.
- `models/`: model demo dan script training.
