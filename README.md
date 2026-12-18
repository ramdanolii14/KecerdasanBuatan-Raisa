# Ruang Belajar Adaptif

Aplikasi desktop native untuk pembelajaran adaptif. Dibangun dengan Python, PySide6, Qt Quick/QML, dan SQLite. Mendukung Linux dan Windows.

## Fitur
- Beranda, daftar materi, pembaca materi, kuis, hasil, rekomendasi, progres, dan pengaturan.
- Penyimpanan lokal menggunakan SQLite.
- Rekomendasi berbasis aturan yang transparan saat model belum tersedia.
- Adapter untuk integrasi model Tugas 4.
- Antarmuka desktop native, tidak menggunakan browser atau webview.

> Status akademik: materi bawaan merupakan draft contoh. Model Tugas 4 belum disertakan karena artefak, fitur, preprocessing, dan label aslinya belum tersedia. Aplikasi tidak mengarang prediksi AI.

## Menjalankan dari source

Python 3.11 atau lebih baru diperlukan.

```bash
python -m venv .venv
source .venv/bin/activate
pip install -e ".[dev]"
python -m src.main
```

Windows PowerShell:
```powershell
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -e ".[dev]"
python -m src.main
```

## Pengujian
```bash
pytest
ruff check .
```

## Build executable

Pasang dependency dev, lalu:

Linux:
```bash
pyinstaller --noconfirm --windowed --name RuangBelajarAdaptif --add-data "ui:ui" src/main.py
```

Windows PowerShell:
```powershell
pyinstaller --noconfirm --windowed --name RuangBelajarAdaptif --add-data "ui;ui" src/main.py
```

## Integrasi model Tugas 4

Tempatkan artefak kompatibel di `models/tugas4_model.joblib`. Pastikan dependency training dan preprocessing sama. Adapter pada `src/services/predictor.py` masih memerlukan pemetaan fitur yang sesuai dengan model asli. Jangan gunakan file model yang tidak diketahui skema input dan labelnya.

## Struktur
- `src/main.py`: entry point desktop.
- `src/services/`: database, adapter model, aturan adaptasi, dan bridge UI.
- `ui/Main.qml`: antarmuka aplikasi.
- `tests/`: pengujian unit.
