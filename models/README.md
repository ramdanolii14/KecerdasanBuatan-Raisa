# Model Demo Adaptif

`demo_adaptive_model.joblib` adalah model DecisionTreeClassifier yang dilatih pada 1.200 baris data sintetis dengan seed tetap. Artefak ini disertakan untuk mencoba integrasi model dan alur rekomendasi, bukan untuk klaim performa akademik.

## Fitur input (urutan tetap)
1. `quiz_score`: nilai kuis saat ini, 0 sampai 100.
2. `previous_average`: rata-rata nilai sebelum percobaan saat ini, 0 sampai 100.
3. `attempt_count`: jumlah percobaan sebelum kuis saat ini, bilangan bulat.

## Label output
- `remedial`: perlu penguatan konsep.
- `practice`: latihan terarah.
- `advanced`: siap ke materi lanjutan.

Label dibuat dari aturan sintetis untuk membentuk dataset pelatihan. Model tidak mempelajari data siswa nyata. Jangan menafsirkan akurasi pada data sintetis sebagai validasi pembelajaran.

## Latih ulang model demo
```bash
pip install -e ".[dev]"
python models/train_demo_model.py
```

Setelah training, file artefak akan ditulis ke direktori ini. Model di-load oleh `src/services/predictor.py`.
