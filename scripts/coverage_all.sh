#!/usr/bin/env bash
# Runs `make coverage` in every package directory, then combines results
# into a single coverage-combined.xml report at the repo root.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

PACKAGE_DIRS=(
  libs/core
  libs/langchain
  libs/langchain_v1
  libs/text-splitters
  libs/partners/anthropic
  libs/partners/chroma
  libs/partners/deepseek
  libs/partners/exa
  libs/partners/fireworks
  libs/partners/groq
  libs/partners/huggingface
  libs/partners/mistralai
  libs/partners/nomic
  libs/partners/ollama
  libs/partners/openai
  libs/partners/perplexity
  libs/partners/prompty
  libs/partners/qdrant
  libs/partners/xai
)

COVERAGE_FILES=()

for dir in "${PACKAGE_DIRS[@]}"; do
  pkg_path="${REPO_ROOT}/${dir}"
  if [ ! -f "${pkg_path}/Makefile" ]; then
    echo "SKIP ${dir} (no Makefile)"
    continue
  fi

  echo "========================================"
  echo "Running coverage in ${dir}"
  echo "========================================"
  (cd "${pkg_path}" && make coverage) || {
    echo "WARN: coverage failed in ${dir}, skipping"
    continue
  }

  # Collect the .coverage data file produced by pytest-cov
  if [ -f "${pkg_path}/.coverage" ]; then
    COVERAGE_FILES+=("${pkg_path}/.coverage")
  fi
done

echo "========================================"
echo "Combining coverage data"
echo "========================================"

cd "${REPO_ROOT}"

# Copy all .coverage files with unique suffixes so `coverage combine` can merge them
for i in "${!COVERAGE_FILES[@]}"; do
  cp "${COVERAGE_FILES[$i]}" ".coverage.${i}"
done

coverage combine
coverage xml -o coverage-combined.xml
coverage report --skip-covered

echo ""
echo "Combined coverage report written to ${REPO_ROOT}/coverage-combined.xml"
