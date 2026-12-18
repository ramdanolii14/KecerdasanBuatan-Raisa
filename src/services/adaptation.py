def recommend(score):
    """Aturan adaptasi transparan sebagai fallback saat model AI dinonaktifkan."""
    if score < 60:
        return {"label": "remedial", "title": "Perkuat konsep dasar",
                "detail": "Pelajari kembali materi pengantar, lalu ulangi kuis."}
    if score < 80:
        return {"label": "practice", "title": "Lanjutkan latihan terarah",
                "detail": "Tinjau bagian yang belum dikuasai dan kerjakan latihan tambahan."}
    return {"label": "advanced", "title": "Siap ke materi berikutnya",
            "detail": "Pemahaman awal sudah baik. Lanjutkan ke topik berikutnya."}
