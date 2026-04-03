# Optional image for reproducible CPU unit-test verification (e.g. automation).
# Primary developer workflow remains local venv install - see README.md "Local development".
#
# Pinned PyTorch CPU nightlies (Linux amd64, Python 3.11). If a wheel disappears,
# pick matching versions from: https://download.pytorch.org/whl/nightly/cpu
#
# Build:
#   docker build -t torchtitan-local .
#
# Interactive shell:
#   docker run --rm -it torchtitan-local bash

FROM python:3.11-slim-bookworm

# Nightly pins (update together when rebuilding after upstream wheel churn)
ARG TORCH_PIN=2.12.0.dev20260403+cpu
ARG TORCHDATA_PIN=0.12.0.dev20260327
ARG TORCHAO_PIN=0.18.0.dev20260403+cpu

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml LICENSE ./
COPY .ci/docker/requirements.txt .ci/docker/requirements-dev.txt ./.ci/docker/
COPY assets ./assets

RUN pip install --no-cache-dir -U pip setuptools wheel \
    && pip install --no-cache-dir "torch==${TORCH_PIN}" \
        --index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip install --no-cache-dir "torchdata==${TORCHDATA_PIN}" \
        --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && USE_CPP=0 pip install --no-cache-dir "torchao==${TORCHAO_PIN}" \
        --index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip install --no-cache-dir -r .ci/docker/requirements.txt \
    && pip install --no-cache-dir -r .ci/docker/requirements-dev.txt

COPY . .

RUN pip install --no-cache-dir -e . \
    && pytest tests/unit_tests -vv --tb=short --durations=20

CMD ["pytest", "tests/unit_tests", "-vv", "--tb=short"]
