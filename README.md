# 🚗💨 GT7 Companion App

A dedicated companion application for Gran Turismo 7, designed to help users track data, view car collections, and manage daily race information.

Built with **Flutter**, this project provides a beautiful and cross-platform experience (Android, iOS, Web, Windows, macOS, Linux) to complement your in-game journey.

## ✨ Features

Based on the current structure, the app includes robust features:

*   **Collection Tracking:** View and manage your car collection using the `collection_screen.dart`.
*   **Daily Race Management:** Stay updated with daily race events and statistics (`daily_races_screen.dart`).
*   **Car Data Display:** Detailed views of various cars, including used cars and legend cars (`legend_cars_screen.dart`, `used_cars_screen.dart`).
*   **API Integration:** Ability to connect with external data sources via `api_service.dart` for real-time updates.
*   **Local Data Persistence:** Securely stores user data and settings using `storage_service.dart`.
*   **Custom UI/Theming:** Utilizes a custom theme and reusable widgets (`app_theme.dart`, `car_card.dart`) for a consistent look and feel.

## ⚙️ Getting Started

These instructions will get you a copy of the project up and running on your local machine for development and testing.

### Prerequisites

*   [Flutter SDK](https://flutter.dev/docs/get-started/install)
*   [Dart SDK](https://dart.google/)
*   Appropriate IDE (VS Code or Android Studio)

### Installation

1.  **Clone the repository:**
    ```bash
    git clone [REPOSITORY_URL]
    cd gt7_companion
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the application:**
    Choose your target platform and run the following command:
    ```bash
    # For Android
    flutter run -p android

    # For iOS
    flutter run -p ios

    # For Web
    flutter run -p web
    ```

## 📂 Project Structure Overview

The application logic is cleanly separated into several directories within `lib/`:

*   **`lib/models`**: Contains the core data structures (e.g., `gt_data.dart`).
*   **`lib/services`**: Handles external interactions (API calls, local storage, notifications).
*   **`lib/screens`**: The main UI pages of the application.
*   **`lib/providers`**: Manages the application state and data flow.
*   **`lib/widgets`**: Reusable, smaller UI components that make the interface consistent.

## 🚀 Development Notes

*   **Data Source:** Initial static data can be found in `data.json`.
*   **Extensibility:** To add new features, extend the relevant screens, services, or models.
*   **Configuration:** All platform-specific configurations are managed within the `android/`, `ios/`, and `windows/` folders.

---
*Created by AAIF for open-source development.*