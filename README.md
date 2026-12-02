# ONYX

ONYX is a local-first AI chat application. It uses [Ollama](https://ollama.com/) to run an open model on your own computer and provides a simple chat interface.

## What is included

- Local model connection through Ollama's local API
- Chat history for the current browser session
- Model picker populated from models installed in Ollama
- Clear conversation control
- No model training or dataset upload pipeline yet
- No external AI API key required

ONYX is a chat interface, not an autonomous computer or network operator. Its cybersecurity guidance is limited to defensive, authorized learning and secure coding.

## Requirements

- Python 3.10 or newer
- [Ollama](https://ollama.com/download) installed and running
- Enough memory for the model you choose

## Quick start

### 1. Install and start Ollama

Install Ollama for your operating system, then open it so its local service is running.

### 2. Download a starter model

In a terminal:

```bash
ollama pull qwen2.5:3b
```

This downloads the model to your computer. Model files are not stored in this Git repository.

### 3. Install ONYX dependencies

Clone the repository, open a terminal in its folder, and run:

```bash
python -m venv .venv
```

Activate the environment:

**Windows PowerShell**
```powershell
.venv\\Scripts\\Activate.ps1
```

**macOS / Linux**
```bash
source .venv/bin/activate
```

Install packages:

```bash
pip install -r requirements.txt
```

### 4. Launch ONYX

```bash
streamlit run app.py
```

Your browser should open the ONYX chat interface. Ollama normally listens at `http://localhost:11434`.

## Configuration

Set `OLLAMA_HOST` if Ollama is running at a different local address. Set `ONYX_MODEL` to choose the preferred default model.

**Windows PowerShell**
```powershell
$env:ONYX_MODEL = "qwen2.5:3b"
$env:OLLAMA_HOST = "http://localhost:11434"
streamlit run app.py
```

**macOS / Linux**
```bash
export ONYX_MODEL="qwen2.5:3b"
export OLLAMA_HOST="http://localhost:11434"
streamlit run app.py
```

You can also install other Ollama-compatible models and select them in the sidebar.

## Privacy and safety notes

- Prompts are sent to the Ollama service configured in the sidebar. With the default address, that service runs on your own computer.
- Do not expose the Ollama service or Streamlit app to the public internet without understanding and configuring appropriate security controls.
- ONYX is designed for learning and defensive work. Only test systems you own or have explicit permission to assess.

## Project status

- [x] Initial local chat interface
- [x] Ollama model discovery and chat API integration
- [ ] Conversation export
- [ ] Persistent local chat history
- [ ] Dataset management and fine-tuning (to be planned later)
