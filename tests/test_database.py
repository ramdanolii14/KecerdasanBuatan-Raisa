from src.services.database import Database


def test_document_store_persists_questions_and_attempts(tmp_path):
    path = tmp_path / "learning.json"
    store = Database(path)
    created = store.add_question("Apa fungsi router?", ["Routing", "Mencetak"], 0)
    store.save_attempt(1, 100, [0], {"label": "advanced"}, correct=1, total=1)
    assert created["id"] > 0
    assert store.questions()[-1]["question"] == "Apa fungsi router?"
    assert store.stats()["attempts"] == 1
    store.close()

    reopened = Database(path)
    assert reopened.stats()["average"] == 100
    assert reopened.attempts()[0]["answers"] == [0]
    reopened.close()


def test_question_can_be_deleted(tmp_path):
    store = Database(tmp_path / "learning.json")
    item = store.add_question("Question?", ["A", "B"], 1)
    store.delete_question(item["id"])
    assert all(question["id"] != item["id"] for question in store.questions())
    store.close()
