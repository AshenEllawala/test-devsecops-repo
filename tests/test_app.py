from fastapi.testclient import TestClient
from main import app

# TestClient makes fake requests to your app
client = TestClient(app)

# Test 1: Health endpoint should return 200 OK
def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"

# Test 2: Root endpoint should return data
def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert "message" in response.json()

# Test 3: Ready endpoint should work
def test_ready():
    response = client.get("/ready")
    assert response.status_code == 200
    assert response.json()["status"] == "ready"