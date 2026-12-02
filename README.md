# ONYX

ONYX is a local AI chat app. It runs Qwen 2.5 3B on your computer through Ollama. Your model runs locally; the model weights are downloaded to your computer, not stored in this repository.

## Easiest way to start (Windows)

1. Download this repository using the green **Code** button on GitHub, then choose **Download ZIP**.
2. Extract the ZIP folder.
3. Double-click **START_ONYX.bat**.
4. ONYX automatically checks for Python and Ollama, installs anything missing, prepares its own Python environment, downloads the AI model, and starts the chat app.
5. Your browser opens ONYX. Keep the launcher window open while using it.

**First-time setup needs an internet connection** and can take a while because the AI model is several gigabytes. Windows may show a security confirmation for downloaded software. You do not need to install Python or Ollama manually.

## macOS

The macOS launcher is available as **START_ONYX.command**, but currently requires Python 3 and Ollama to be installed first. Then open Terminal in the ONYX folder and run:

\`bash START_ONYX.command\`

## What ONYX includes

- Chat interface
- Local model discovery and selection
- Ollama integration
- A clear-conversation button
- Defensive cybersecurity and general assistant system prompt

## Troubleshooting

- **Setup says Python could not be installed:** check your internet connection, then run **START_ONYX.bat** again.
- **Ollama could not be found:** restart Windows and run the launcher again.
- **Ollama won't start:** restart Windows and retry.
- **First startup is slow:** the model download is several gigabytes and only happens once.
- **Browser page does not open:** leave the launcher window running and open http://localhost:8501 manually.

## Project status

- [x] Local chat application
- [x] Ollama model connection
- [x] Automatic Windows setup and startup
- [x] macOS startup script (manual prerequisites)
- [ ] Persistent chat history
- [ ] Dataset management and fine-tuning (planned for later)
