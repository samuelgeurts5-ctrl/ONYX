#!/bin/bash
cd "$(dirname "$0")"
echo ""
echo "========================================"
echo "             ONYX - Local AI"
echo "========================================"
echo ""

if ! command -v python3 >/dev/null 2>&1; then
  echo "Python 3 was not found. Install it from https://www.python.org/downloads/ and try again."
  open "https://www.python.org/downloads/"
  read -r -p "Press Enter to close..."
  exit 1
fi

if ! command -v ollama >/dev/null 2>&1; then
  echo "Ollama was not found. Install it from https://ollama.com/download and try again."
  open "https://ollama.com/download"
  read -r -p "Press Enter to close..."
  exit 1
fi

echo "[1/4] Preparing ONYX environment..."
if [ ! -x ".venv/bin/python" ]; then
  python3 -m venv .venv || exit 1
fi

echo "[2/4] Installing required packages..."
.venv/bin/python -m pip install --disable-pip-version-check -r requirements.txt || exit 1

echo "[3/4] Starting Ollama..."
(open -a Ollama >/dev/null 2>&1 || ollama serve >/dev/null 2>&1) &
export OLLAMA_HOST="http://localhost:11434"
READY=0
for i in {1..30}; do
  if curl -fsS "$OLLAMA_HOST/api/tags" >/dev/null 2>&1; then READY=1; break; fi
  sleep 2
done
if [ "$READY" -ne 1 ]; then
  echo "Ollama did not start. Open the Ollama app and try again."
  read -r -p "Press Enter to close..."
  exit 1
fi

echo "[4/4] Checking the AI model..."
if ! ollama list | grep -q "qwen2.5:3b"; then
  echo "Downloading Qwen 2.5 3B. This may take a while the first time..."
  ollama pull qwen2.5:3b || exit 1
fi

echo "ONYX is starting. Keep this window open while using it."
.venv/bin/python -m streamlit run app.py
