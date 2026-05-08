# HudHud - Local Social Media Platform

![HudHud Banner](file:///C:/Users/waleed%20al-shalif/.gemini/antigravity/brain/971f235a-924c-4ef4-9e24-f3c33b510d71/hudhud_banner_1778282028659.png)

HudHud is a modern, high-performance local social media and messaging application built with **Flutter**. It provides a secure and feature-rich environment for real-time communication, community building, and media sharing.

## 🚀 Key Features

-   **💬 Real-time Messaging**: High-speed 1-on-1 and group chats powered by XMPP.
-   **📞 Audio & Video Calls**: Crystal-clear voice and video communication via WebRTC.
-   **📢 Channels**: Create and join public or private channels to share updates and content.
-   **👥 Groups**: Robust group management for community interaction.
-   **📁 Media Sharing**: Seamlessly share images, videos, audio files, and documents.
-   **🎤 Voice Messages**: Record and send voice notes effortlessly.
-   **🔍 Smart Search**: Easily find users, groups, and channels.
-   **🛡️ Secure & Private**: Implementation of secure storage and cryptographic protocols to protect user data.
-   **📱 Cross-Platform**: Experience HudHud on Android, iOS, Web, Windows, and macOS.

## 🛠️ Tech Stack

-   **Framework**: [Flutter](https://flutter.dev/) (Dart)
-   **State Management**: [GetX](https://pub.dev/packages/get)
-   **Messaging Protocol**: XMPP (via `xmpp_stone`)
-   **Real-time Communication**: [WebRTC](https://webrtc.org/)
-   **Network**: Dio, HTTP
-   **Storage**: Shared Preferences, Flutter Secure Storage, GetStorage
-   **UI/UX**: Custom SVG icons, Google Fonts, Skeletonizer for loading states.

## 📦 Installation & Setup

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/yourusername/HudHud.git
    cd HudHud
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Run the app**:
    ```bash
    flutter run
    ```

> [!NOTE]
> For group features to work correctly on local networks, ensure your IP is configured in:
> `android/app/src/main/res/xml/network_security_config.xml`

---

Built with ❤️ by Waleed Al-Shalif