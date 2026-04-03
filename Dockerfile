# Optional image for reproducible CPU unit-test verification (e.g. automation).
# Primary developer workflow remains local venv install — see README.md "Local development".
#
# Build (runs the same unit scope as .github/workflows/unit_test_cpu.yaml):
#   docker build -t torchtitan-local .
#
# Interactive shell:
#   docker run --rm -it torchtitan-local bash

FROM python:3.11-slim-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml LICENSE ./
COPY .ci/docker/requirements.txt .ci/docker/requirements-dev.txt ./.ci/docker/
COPY assets ./assets

RUN pip install --no-cache-dir -U pip setuptools wheel \
    && pip install --no-cache-dir --pre torch \
        --index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip install --no-cache-dir --pre "torchdata>=0.8.0" \
        --extra-index-url https://download.pytorch.org/whl/nightly/cpu \
    && USE_CPP=0 pip install --no-cache-dir --pre torchao \
        --index-url https://download.pytorch.org/whl/nightly/cpu \
    && pip install --no-cache-dir -r .ci/docker/requirements.txt \
    && pip install --no-cache-dir -r .ci/docker/requirements-dev.txt

COPY . .

RUN pip install --no-cache-dir -e . \
    && pytest tests/unit_tests -vv --tb=short --durations=20

CMD ["pytest", "tests/unit_tests", "-vv", "--tb=short"]
