def recommend(score):
    """Aturan belajar transparan, bukan keluaran model AI."""
    if score < 60:
        return {"title": "Perkuat konsep dasar", "detail": "Pelajari kembali materi pengantar, lalu ulangi kuis."}
    if score < 80:
        return {"title": "Lanjutkan latihan terarah", "detail": "Tinjau bagian yang belum dikuasai dan kerjakan latihan tambahan."}
    return {"title": "Siap ke materi berikutnya", "detail": "Pemahaman awal sudah baik. Lanjutkan ke topik berikutnya."}
