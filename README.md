# 🛸 RickAndMortyExplorer

A native iOS application developed as part of **ALTEN Spain's iOS Engineer Technical Challenge**.

Explore the Rick and Morty universe through a modern SwiftUI experience. Search for characters, discover their details and navigate the multiverse with an architecture designed around **Clean Architecture + MVVM**, maintainability and testability.

<p align="center">
  <img src="https://img.shields.io/badge/Platform-iOS-blue?logo=apple" />
  <img src="https://img.shields.io/badge/Language-Swift-orange?logo=swift" />
  <img src="https://img.shields.io/badge/UI%20Framework-SwiftUI-green?logo=swift" />
  <img src="https://img.shields.io/badge/Architecture-Clean%20Architecture%20%2B%20MVVM-purple" />
  <img src="https://img.shields.io/badge/Networking-URLSession-lightgrey" />
  <img src="https://img.shields.io/badge/Testing-XCTest-red" />
</p>

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#️-tech-stack)
- [Installation](#-installation)
- [Project Structure](#-project-structure)
- [Architecture](#️-architecture)
- [Search Cancellation](#-search-cancellation)
- [Caching Strategy](#-caching-strategy)
- [API](#-api)
- [Testing](#-testing)
- [Technical Decisions](#-technical-decisions)

---

## ✨ Features

- 🔍 **Character Search** — Search Rick and Morty characters by name.
- 🚫 **Search Cancellation** — Automatically cancels previous searches when a new one starts.
- 🧠 **Stale Result Protection** — Prevents outdated requests from overwriting newer search results.
- 📄 **Character Details** — Explore character information, including status, species, gender, origin and location.
- 💾 **Search Cache** — Stores search results in memory to avoid unnecessary network requests.
- ⏳ **Cache Expiration** — Cached results expire automatically after three minutes.
- ⚡ **Async Networking** — Uses URLSession with Swift concurrency (`async/await`).
- 🎨 **Native SwiftUI Interface** — Declarative screens with dedicated loading, error and empty states.

---

## 🛠️ Tech Stack

| Category | Technology |
|---|---|
| **Language** | Swift |
| **UI Framework** | SwiftUI |
| **Architecture** | Clean Architecture + MVVM |
| **Networking** | URLSession + async/await |
| **Concurrency** | Swift Concurrency, Tasks and Actors |
| **Caching** | In-memory cache with TTL |
| **Dependency Injection** | Constructor Injection |
| **Testing** | XCTest |

---

## 📦 Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/Arnau-RR/RickAndMortyExplorer.git
   ```

2. Open `RickAndMortyExplorer.xcodeproj` in Xcode.
3. Select an iOS simulator or physical device.
4. Build and run the application.

> No external dependencies are required. The project uses native Apple frameworks.

---

## 📁 Project Structure

```text
RickAndMortyExplorer/
├── App/
│   ├── RickAndMortyExplorerApp.swift
│   └── AppContainer.swift
│
├── Data/
│   ├── Cache/
│   │   └── CharacterCache.swift
│   ├── DTOs/
│   │   ├── CharacterDTO.swift
│   │   └── CharacterResponseDTO.swift
│   ├── Mappers/
│   │   └── CharacterMapper.swift
│   ├── Network/
│   │   ├── APIClient.swift
│   │   └── APIError.swift
│   └── Repositories/
│       └── CharacterRepositoryImpl.swift
│
├── Domain/
│   ├── Entities/
│   │   └── RMCharacter.swift
│   ├── Errors/
│   │   └── SearchError.swift
│   ├── Repositories/
│   │   └── CharacterRepository.swift
│   └── UseCases/
│       ├── SearchCharactersUseCase.swift
│       └── GetCharacterDetailUseCase.swift
│
├── Presentation/
│   ├── Components/
│   │   ├── DetailRowComponent.swift
│   │   ├── GlassCardComponent.swift
│   │   └── LottieLoadingView.swift
│   ├── Loading/
│   │   └── Views/
│   │       └── LoadingView.swift
│   ├── Search/
│   │   ├── Views/
│   │   │   └── SearchViewModel.swift
│   │   └── ViewModels/
│   │       ├── CharacterRowView.swift
│   │       └── SearchView.swift
│   └── Detail/
│       ├── Views/
│       │   └── DetailView.swift
│       └── ViewModels/
│           └── DetailViewModel.swift
│
├── Resources/
│   └── Animations/
│
├── RickAndMortyExplorerTests/
│   ├── Data/
│   │   ├── Cache/
│   │   │   └── CharacterCacheTests.swift
│   │   └── Repositories/
│   │       └── CharacterRepositoryImplTests.swift
│   ├── Domain/
│   │   └── UseCases/
│   │       └── SearchCharactersUseCaseTests.swift
│   └── Presentation/
│       └── Search/
│           └── SearchViewModelTests.swift
│
└── RickAndMortyExplorerUITests/
```

---

## 🏗️ Architecture

The project follows **Clean Architecture combined with MVVM**, separating the application into three main layers.

### 🎨 Presentation Layer

Responsible for the user interface and presentation state.

- **Views** — SwiftUI screens that render the state exposed by their ViewModels.
- **ViewModels** — Manage presentation logic, loading states, errors and user interactions.
- **Components** — Reusable interface elements.

### 🧠 Domain Layer

Contains the application's core business logic and is independent of external frameworks and data sources.

- **Entities** — Represent the application's character model (`RMCharacter`).
- **Repository Protocols** — Define the operations required by the application.
- **Use Cases** — Encapsulate individual application actions, such as searching characters or retrieving character details.

### 🌐 Data Layer

Responsible for retrieving, transforming and caching external data.

- **APIClient** — Handles HTTP requests using URLSession.
- **DTOs** — Represent the JSON structures returned by the API.
- **Mappers** — Transform DTOs into domain entities.
- **Repository Implementation** — Implements the Domain repository contract and coordinates networking and caching.
- **CharacterCache** — Stores search results with automatic expiration.

### 🔄 Dependency Flow

```text
       Presentation
             │
             ▼
           Domain
             ▲
             │
            Data
```

The Domain layer defines the contracts, while the Data layer implements them. Presentation depends on Domain rather than concrete networking or caching implementations.

### 💉 Dependency Injection

`AppContainer` acts as the composition root. It creates the API client, cache, repository implementation and use cases, then provides the dependencies required by the presentation layer.

This keeps object creation separate from application logic and makes dependencies easier to replace during testing.

---

## 🚫 Search Cancellation

Search cancellation is handled using Swift Concurrency.

When a new search starts:

1. The previous search task is cancelled.
2. A new search task is created.
3. A unique identifier is assigned to the new search.
4. Results are only published if their identifier still matches the active search.

This prevents older requests from overwriting newer results, even if cancellation does not immediately stop the underlying operation.

The cancellation is also propagated through the repository and networking layers.

---

## 💾 Caching Strategy

The application implements an in-memory cache using a Swift `actor` to guarantee safe access to shared state.

### Cache Behaviour

- Search queries are normalized before being used as cache keys.
- Successful search results are stored in the cache.
- Empty search results are cached as well.
- Cached data is reused while it remains valid.
- Expired entries are removed when accessed and fetched again from the API.

### ⏳ Time To Live (TTL)

The cache uses a default expiration time of **180 seconds (3 minutes)**.

The cache also receives an injectable clock, allowing expiration behaviour to be tested deterministically without waiting in real time.

---

## 🌐 API

The application uses the public [Rick and Morty API](https://rickandmortyapi.com/documentation).

| Operation | Endpoint |
|---|---|
| **Search characters** | `/api/character/?name={name}` |
| **Character details** | `/api/character/{id}` |

HTTP errors, network failures, decoding errors and cancellation are handled by the data layer and translated into application-facing errors where appropriate.

---

## 🎬 Animations

The application integrates **[Lottie](https://airbnb.io/lottie/)** to enhance the loading experience with a custom interdimensional portal animation inspired by the Rick and Morty universe.

### 🌀 Interdimensional Portal Loading

- 🎞️ **Custom Animation** — Uses a Lottie JSON animation stored in the application's `Resources/Animations` directory.
- 🧩 **Reusable Component** — Integrated into SwiftUI through a dedicated `LottieLoadingView` component.
- ⏳ **Loading Feedback** — Displayed while character information is being retrieved from the API.
- 🚀 **Visual Experience** — Adds an animated interdimensional portal effect that matches the application's theme.

The animation is an additional UI enhancement, keeping the loading experience engaging without mixing animation concerns with the application's business logic.

<p align="center">
  <img src="Assets/lottie-animation-fluida.gif" width="300" alt="Interdimensional Portal Animation"/>
</p>

---

## 🧪 Testing

The project uses **XCTest** to validate application behaviour without relying on real network requests.

### Testing Approach

- **Domain Tests** — Validate use case behaviour using mocked repository implementations.
- **Data Tests** — Verify API mapping, cache reuse, cache expiration, empty search results, HTTP errors and cancellation.
- **Presentation Tests** — Validate ViewModel state, error handling and protection against outdated search results.

### Testability

- Repository protocols allow dependencies to be mocked.
- `APIClient` accepts an injectable `URLSession`.
- Network tests use a custom `URLProtocol` implementation instead of making real HTTP requests.
- The cache uses an injectable clock to test TTL behaviour deterministically.

Run the complete test suite in Xcode using **Product → Test** or `⌘ U`.

---

## 🎯 Technical Decisions

| Decision | Reason |
|---|---|
| **Clean Architecture + MVVM** | Separation of responsibilities and maintainability |
| **Repository Pattern** | Decouples business logic from data sources |
| **Use Cases** | Encapsulate individual application actions |
| **DTOs and Mappers** | Keep external API models separate from Domain entities |
| **Swift Concurrency** | Modern asynchronous networking and cancellation |
| **Actor-based Cache** | Safe concurrent access to cached data |
| **Dependency Injection** | Easier testing and replacement of implementations |
| **XCTest** | Automated verification of application behaviour |

---

<p align="center">
  Made with ❤️ in Barcelona using Swift and SwiftUI.
  <br />
  <strong>ALTEN Spain — iOS Engineer Technical Challenge</strong>
</p>
