from src.services.adaptation import recommend

def test_low_score_recommends_fundamentals():
    assert recommend(45)["title"] == "Perkuat konsep dasar"

def test_high_score_recommends_next_topic():
    assert recommend(90)["title"] == "Siap ke materi berikutnya"
