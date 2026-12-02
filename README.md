# ONYX

ONYX is a local AI chat app. It runs Qwen 2.5 3B on your computer through Ollama. Your model runs locally; the model weights are downloaded to your computer, not stored in this repository.

## Easiest way to start (Windows)

1. Download this repository using the green **Code** button on GitHub, then **Download ZIP**.
2. Extract the ZIP folder.
3. Install **Python 3.10+** from https://www.python.org/downloads/ (during setup, check **Add Python to PATH**).
4. Install **Ollama** from https://ollama.com/download.
5. Open the extracted ONYX folder and double-click **START_ONYX.bat**.
6. The first launch installs ONYX's Python packages and downloads the AI model. This can take several minutes. Later launches are faster.
7. Your browser opens ONYX. Keep the black launcher window open while using it.

You only need to install Python and Ollama once. The launcher handles the rest.

## macOS

1. Install Python 3 and Ollama from the links above.
2. Open the ONYX folder in Finder.
3. Right-click `START_ONYX.command`, choose **Open**, and confirm if macOS asks.
4. The first launch installs dependencies and downloads the model.

## What ONYX includes

- Chat interface
- Local model discovery and selection
- Ollama integration
- A clear-conversation button
- Defensive cybersecurity and general assistant system prompt

## Troubleshooting

- **Python not found:** install Python 3.10+ and enable **Add Python to PATH**, then reopen the launcher.
- **Ollama not found:** install Ollama, open it once, and retry.
- **Ollama won't start:** open the Ollama desktop app, wait for it to finish starting, then run the launcher again.
- **First startup is slow:** the model download is several gigabytes and only happens once.
- **Browser page does not open:** leave the launcher window running and open http://localhost:8501 manually.

## Project status

- [x] Local chat application
- [x] Ollama model connection
- [x] One-click startup scripts for Windows and macOS
- [ ] Persistent chat history
- [ ] Dataset management and fine-tuning (planned for later)
