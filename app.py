import os
import requests
import streamlit as st

APP_NAME = "ONYX"
DEFAULT_MODEL = os.getenv("ONYX_MODEL", "qwen2.5:3b")
DEFAULT_HOST = os.getenv("OLLAMA_HOST", "http://localhost:11434").rstrip("/")
SYSTEM_PROMPT = """You are ONYX, a helpful local AI assistant. Be clear, accurate, and honest about uncertainty.
You can help with general learning, writing, coding, troubleshooting, and defensive cybersecurity.
For cybersecurity, focus on protecting systems, secure configuration, secure coding, threat awareness,
and authorized learning environments. Do not provide instructions to break into accounts, devices,
or networks; steal credentials; deploy malware; or evade security controls. Never claim to have
performed actions on the user's computer or network.
"""

st.set_page_config(page_title="ONYX", page_icon="◆", layout="wide")

st.markdown("""
<style>
  .stApp { background: #0b0d12; color: #e8eaf0; }
  [data-testid="stSidebar"] { background: #10141d; border-right: 1px solid #252c3a; }
  .onyx-title { font-size: 2.6rem; font-weight: 800; letter-spacing: .22em; color: #f4f6fb; }
  .onyx-subtitle { color: #8d9bb3; margin-top: -.5rem; }
  [data-testid="stChatMessage"] { border: 1px solid #252c3a; border-radius: 14px; padding: .6rem 1rem; }
  .stChatInput textarea { background: #111722 !important; }
  div.stButton > button { border-radius: 10px; }
</style>
""", unsafe_allow_html=True)


def get_models(host: str):
    response = requests.get(f"{host}/api/tags", timeout=5)
    response.raise_for_status()
    return [item.get("name", "") for item in response.json().get("models", []) if item.get("name")]


def ask_onyx(host: str, model: str, history: list[dict]) -> str:
    messages = [{"role": "system", "content": SYSTEM_PROMPT}, *history]
    response = requests.post(
        f"{host}/api/chat",
        json={"model": model, "messages": messages, "stream": False},
        timeout=300,
    )
    response.raise_for_status()
    payload = response.json()
    return payload.get("message", {}).get("content", "").strip() or "The model returned an empty response."


st.set_page_config(page_title="ONYX", page_icon="◆", layout="wide")

if "messages" not in st.session_state:
    st.session_state.messages = []

with st.sidebar:
    st.markdown("## ◆ ONYX")
    st.caption("Local AI • Your computer • Your models")
    host = st.text_input("Ollama address", value=DEFAULT_HOST, help="Usually http://localhost:11434")
    try:
        installed_models = get_models(host.rstrip("/"))
        connected = True
        st.success("Ollama connected")
    except requests.RequestException:
        installed_models = []
        connected = False
        st.error("Can't reach Ollama. Start the Ollama app and try again.")

    if installed_models:
        default_index = installed_models.index(DEFAULT_MODEL) if DEFAULT_MODEL in installed_models else 0
        selected_model = st.selectbox("Local model", installed_models, index=default_index)
    else:
        selected_model = st.text_input("Model name", value=DEFAULT_MODEL)
        st.info("No local models found yet." if connected else "Connect Ollama to see installed models.")

    st.divider()
    st.caption("Model setup")
    st.code(f"ollama pull {DEFAULT_MODEL}", language="bash")
    st.caption("Then refresh this page.")
    if st.button("Clear conversation", use_container_width=True):
        st.session_state.messages = []
        st.rerun()

st.markdown('<div class="onyx-title">ONYX</div>', unsafe_allow_html=True)
st.markdown('<div class="onyx-subtitle">A private, local-first AI assistant.</div>', unsafe_allow_html=True)
st.write("")

if not connected:
    st.warning("Start Ollama on this computer. ONYX talks to its local API; this app does not send chats to a hosted AI service.")
elif not installed_models:
    st.info(f"Install a model in a terminal with: ollama pull {selected_model or DEFAULT_MODEL}")

for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

prompt = st.chat_input("Message ONYX…", disabled=not connected or not selected_model.strip())
if prompt:
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user"):
        st.markdown(prompt)
    with st.chat_message("assistant"):
        with st.spinner("ONYX is thinking…"):
            try:
                answer = ask_onyx(host.rstrip("/"), selected_model.strip(), st.session_state.messages)
                st.markdown(answer)
                st.session_state.messages.append({"role": "assistant", "content": answer})
            except requests.exceptions.ConnectionError:
                st.error("Could not connect to Ollama. Make sure it is running.")
            except requests.exceptions.Timeout:
                st.error("The model took too long to respond. Try a smaller model or a shorter message.")
            except requests.exceptions.HTTPError as exc:
                detail = exc.response.text[:500] if exc.response is not None else str(exc)
                st.error(f"Ollama returned an error: {detail}")
            except (ValueError, KeyError) as exc:
                st.error(f"Unexpected response from Ollama: {exc}")
