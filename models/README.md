# Model Tugas 4

Letakkan artefak model di direktori ini setelah model asli dari Tugas 4 tersedia.

Sebelum integrasi, dokumentasikan:
- algoritma dan library training;
- versi Python dan dependency;
- format artefak;
- nama, tipe, urutan, dan rentang setiap fitur;
- preprocessing, encoding, normalisasi, dan penanganan nilai kosong;
- label output dan arti setiap label;
- dukungan probabilitas, bila ada;
- metrik evaluasi yang benar-benar dihasilkan saat training.

Jangan mengasumsikan bahwa nilai kuis adalah fitur model. Jangan mengubah label atau urutan fitur. Adapter di `src/services/predictor.py` sengaja menolak prediksi sampai kontrak model diverifikasi. Setelah itu implementasikan preprocessing dan pemanggilan model secara eksplisit, lalu tambahkan pengujian dengan contoh input yang diketahui.

Nama file artefak yang direncanakan: `tugas4_model.joblib`.
