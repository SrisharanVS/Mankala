# MankalaNextGen

MankalaNextGen is a modern, Qt-based application for playing various Mankala (Mancala) board game variants, such as Bohnenspiel and Oware. It features a user-friendly graphical interface built with QML and leverages the MankalaEngine library for robust game logic.

## Project Structure

- `src/app/`  
  Main application entry point and QML UI (`main.cpp`, `Main.qml`).

- `src/components/`  
  Reusable components and game logic:
  - `Game/` – Core game logic and integration with MankalaEngine (`Game.cpp`, `Game.h`).
  - `MainMenu/` – Main menu QML UI (`MainMenu.qml`).
  - `GameWindow/` – Game window QML UI (`GameWindow.qml`).

- `CMakeLists.txt`  
  Project build configuration using CMake.

## Setup

To set up and build the project, please refer to [SETUP.md](SETUP.md).s