FROM python:3.11-slim

WORKDIR /app

# Install system dependencies for OpenCV and MediaPipe
RUN apt-get update && apt-get install -y \
    libglib2.0-0 \
    libgl1 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    libgthread-2.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Copy dependency files
COPY pyproject.toml ./

# Install uv and dependencies
RUN pip install --no-cache-dir uv && \
    uv pip install --system -e . && \
    python -c "import mediapipe as mp; assert hasattr(mp, 'solutions') and hasattr(mp.solutions, 'face_mesh'), f'MediaPipe {mp.__version__} does not expose mp.solutions.face_mesh'"

# Copy application code
COPY . .

EXPOSE 8000

CMD ["uvicorn", "src.app.main:app", "--host", "0.0.0.0", "--port", "8000"]
