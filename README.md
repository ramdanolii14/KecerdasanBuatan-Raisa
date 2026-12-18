# Ruang Belajar Adaptif

Aplikasi desktop native untuk pembelajaran adaptif. Dibangun dengan Python, PySide6, Qt Quick/QML, dan SQLite. Target sistem operasi: Linux dan Windows.

## Fitur saat ini
- Beranda dan ringkasan aktivitas.
- Daftar materi dan pembaca materi.
- Kuis pilihan ganda dan penyimpanan hasil.
- Rekomendasi belajar berbasis aturan yang transparan.
- Progres belajar dan pengaturan status model.
- Database SQLite lokal.
- UI desktop native dengan ikon Lucide SVG.
- CI untuk Linux dan Windows.

> **Catatan integrasi AI:** artefak model Tugas 4 belum tersedia di repository. Karena skema fitur, urutan fitur, preprocessing, dan label belum diketahui, aplikasi tidak mengarang prediksi. Rekomendasi yang aktif saat ini adalah aturan pembelajaran sederhana, bukan hasil model AI. Lihat `models/README.md`.

> Materi bawaan adalah konten draft untuk demonstrasi alur aplikasi. Verifikasi, sesuaikan dengan kurikulum, dan lengkapi sumber sebelum digunakan sebagai materi final.

## Linux

Disarankan Python 3.11 atau 3.12.

```bash
git clone https://github.com/ramdanolii14/KecerdasanBuatan-Raisa.git
cd KecerdasanBuatan-Raisa
python -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -e ".[dev]"
python -m src.main
```

Pada distribusi Linux minimal, pastikan paket runtime Qt yang diperlukan oleh PySide6 tersedia.

## Windows PowerShell

```powershell
git clone https://github.com/ramdanolii14/KecerdasanBuatan-Raisa.git
cd KecerdasanBuatan-Raisa
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e ".[dev]"
python -m src.main
```

## Pengujian

```bash
pytest
ruff check .
```

## Membuat executable

Install dependency dev terlebih dahulu.

Linux:
```bash
pyinstaller --noconfirm --clean --windowed --name RuangBelajarAdaptif --add-data "ui:ui" src/main.py
```

Windows PowerShell:
```powershell
pyinstaller --noconfirm --clean --windowed --name RuangBelajarAdaptif --add-data "ui;ui" src/main.py
```

Hasil build berada di direktori `dist/`.

## Model Tugas 4

Baca `models/README.md` sebelum menambahkan model. Jangan menaruh artefak model yang tidak disertai dokumentasi fitur dan preprocessing.

## Struktur repository

- `src/main.py`: entry point desktop.
- `src/services/database.py`: SQLite.
- `src/services/adaptation.py`: aturan rekomendasi transparan.
- `src/services/predictor.py`: kontrak integrasi model.
- `src/services/bridge.py`: penghubung Python dan QML.
- `ui/Main.qml`: antarmuka desktop.
- `ui/assets/`: ikon Lucide SVG.
- `tests/`: pengujian.
