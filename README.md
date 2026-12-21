# NOVATREX AI - Advanced AI Assistant & Multi-Agent Workspace

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)

NOVATREX AI is a feature-rich, cross-platform AI assistant and multi-agent workspace mobile application built with **Flutter** and **Dart**. It provides advanced conversational AI capabilities, voice interaction, document/image handling, job application tracking, and strict ethical safety guardrails within a polished, RTL-optimized Arabic interface.

---

## 🌟 Key Features

- **Conversational AI Chat:** Multi-turn conversational support with history tracking, typing indicators, message searching, and bookmarking/saving chats.
- **Voice & Speech Integration:** Real-time Speech-to-Text (`speech_to_text`) and Text-to-Speech (`flutter_tts`) voice bot capabilities.
- **Media & File Handling:** Native image picking (camera & gallery) and file picking with document and image previewers.
- **AI Orchestration & Routing:** Automated model routing directing requests between reasoning, search, coding, and workflow engines.
- **Safety & Ethics Guardrails:** Automated filtering to block political, military, and harmful/fraudulent topics while preserving neutrality.
- **Job & Workspace Management:** Integrated job tracking and professional productivity tools.
- **Secure Configuration:** Local API key management with secure storage and robust fallback mechanisms.

---

## 📱 Tech Stack

- **Framework:** Flutter (^3.13.3)
- **Language:** Dart
- **APIs & Networking:** `http` (Google Gemini API integration)
- **Local Storage:** `shared_preferences`
- **Speech & Audio:** `speech_to_text`, `flutter_tts`
- **Media & Files:** `image_picker`, `file_picker`

---

## 🛠️ Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/app_fluter.git
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```

---

## 🔒 Security & Privacy

This project follows strict security practices by excluding local configuration files (`android/local.properties`), signing keys, and environment secrets from version control via `.gitignore`.

---

## 📄 License

This project is open-source and available under the [MIT License](LICENSE).
