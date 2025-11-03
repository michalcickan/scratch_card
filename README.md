# Scratch Card

A Swift module/app for managing digital scratch cards, persistent storage, dependency injection, and modern Swift concurrency. Uses Apple's latest frameworks.

---

## Overview

This project manages the lifecycle of a digital scratch card, handling actions such as scratching, activation, reset, and state persistence. It is architected for testability, adaptability, and clarity, using the following technologies:

- **SwiftData** for persistent storage
- **FactoryKit** for dependency injection
- **Swift Concurrency** (`async`/`await`)
- **Swift Testing framework** for lightweight, expressive tests

---

## Features

- **Card State Management:** Unscratched, Scratched, and Active states.
- **Persistent Storage:** Card data is stored and loaded using SwiftData.
- **Card Activation:** Activation includes version checks against remotely-configured requirements.
- **Remote Config:** Dynamic minimum version checks and feature toggles.
- **Dependency Injection:** Swappable implementations for storage, services, and config via FactoryKit.
- **MVVM Architecture:** Decoupled ViewModels with clean input/output interfaces.
- **Thorough Test Coverage:** All business logic is tested with mocks for services and storage.

---

## Getting Started

### Requirements

- Xcode 15 or newer
- Swift 5.9 or newer
- iOS 16+ or macOS 13+ (adapt for other Apple platforms as needed)

### Installation

1. **Clone the repository:**
   ```sh
   git clone https://github.com/your-org/scratch-card.git
   cd scratch-card
