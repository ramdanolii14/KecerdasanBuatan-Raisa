from src.services.predictor import Predictor

def test_demo_model_loads_and_predicts():
    predictor = Predictor()
    assert predictor.ready
    result = predictor.predict(35, 40, 0)
    assert result["label"] in {"remedial", "practice", "advanced"}
    assert result["demo"] is True
