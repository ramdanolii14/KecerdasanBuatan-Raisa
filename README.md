# Ruang Belajar Adaptif

Aplikasi desktop native untuk pembelajaran adaptif. Dibangun dengan Python, PySide6, Qt Quick/QML, SQLite, dan scikit-learn. Target sistem operasi: Linux dan Windows.

## Fitur
- Dashboard, pustaka materi, pembaca materi, kuis, hasil, progres, dan pengaturan.
- Penyimpanan lokal SQLite.
- Model machine learning demonstrasi yang benar-benar dipanggil saat kuis dikirim.
- Prediksi kategori belajar: remedial, practice, atau advanced.
- Rekomendasi belajar mengikuti kategori hasil model.
- Antarmuka desktop native dengan ikon SVG.

> **Penting:** model yang disertakan adalah model DEMO yang dilatih menggunakan data sintetis. Model ini hanya untuk menguji integrasi teknis dan alur UI. Model ini bukan model Tugas 4, bukan hasil penelitian, dan tidak boleh dipakai sebagai bukti akurasi atau hasil akademik. Ganti dengan model Tugas 4 yang sebenarnya sebelum evaluasi akademik.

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

## Membuat executable
Linux:
```bash
pyinstaller --noconfirm --clean --windowed --name RuangBelajarAdaptif --add-data "ui:ui" --add-data "models:models" src/main.py
```

Windows PowerShell:
```powershell
pyinstaller --noconfirm --clean --windowed --name RuangBelajarAdaptif --add-data "ui;ui" --add-data "models;models" src/main.py
```

## Model demonstrasi
Model tersimpan di `models/demo_adaptive_model.joblib`. Detail fitur dan cara melatih ulang ada di `models/README.md`. Skrip training ada di `models/train_demo_model.py`.

## Struktur
- `src/main.py`: entry point desktop.
- `src/services/database.py`: SQLite.
- `src/services/predictor.py`: model loader dan inference.
- `src/services/bridge.py`: penghubung Python dan QML.
- `ui/Main.qml`: antarmuka desktop.
- `ui/assets/`: ikon SVG.
- `models/`: model demo dan dokumentasi.
