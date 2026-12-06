# TVMazeApp

**See what's on TV tonight, search shows and people, and keep favorites on device.**

[![Tests](https://github.com/A-bv/TVMaze-plus/actions/workflows/tests.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/tests.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

A native SwiftUI app built on the [TVmaze API](https://www.tvmaze.com/api). Its only dependencies are two design kits of my own, [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) and [ParallaxKit](https://github.com/A-bv/ParallaxKit), added as Swift packages.

<p align="center">
  <a href="docs/screenshots/tonight.png"><img src="docs/screenshots/tonight.png" width="160" alt="Guide tab with Scrubs as tonight's pick behind a large hero picture with rating, channel and time chips, a strip of seven days and new streaming shows"></a>
  <a href="docs/screenshots/search.png"><img src="docs/screenshots/search.png" width="160" alt="Search results for “stranger” as soft raised rows, each with a poster, years, channel, rating and a heart"></a>
  <a href="docs/screenshots/show.png"><img src="docs/screenshots/show.png" width="160" alt="Stranger Things show screen with its poster as a stretchy header, rating, episode and runtime tiles, and a favorite button"></a>
  <a href="docs/screenshots/favorites.png"><img src="docs/screenshots/favorites.png" width="160" alt="Favorites tab with the next episode of a saved show in an Up next card, above a grid of saved show posters"></a>
  <a href="docs/screenshots/show-dark.png"><img src="docs/screenshots/show-dark.png" width="160" alt="The Severance show screen in dark mode, saved in favorites"></a>
</p>

## Features

- See tonight's TV listings, with a pick of the night and new episodes on streaming.
- Browse the listings for the next six days, in any of 16 regions.
- Search shows and people.
- Open a show for its episodes, cast, crew and gallery.
- Open an episode for its guests and crew.
- Open a person for the shows they're known for.
- Save shows to your favorites, and browse them as a grid or a list.
- See the next episode of each favorite.
- Reopen screens already seen, even offline.
- Use the app in English or French, in light or dark mode.

## Interface

- **Liquid Glass (iOS 26):** only what floats over the content uses it: the back button, the tab bar, labels over pictures and the season buttons.
- **Tabs (iOS 18):** the `Tab` API declares each tab, and Search shows as iOS 26's round search button.
- **Search:** `.searchable` adds the iOS search bar, and `.onSubmit(of: .search)` starts the search.
- **Empty states (iOS 17):** `ContentUnavailableView` says what to do before a search, after an error or when nothing is found.
- **Localization (Xcode 15):** a String Catalog holds the English and French text.

## Architecture

The app follows MVVM (Model–View–ViewModel), which splits the code into three roles:

- **Models** hold data, like a show with its name, poster and rating, with one kind per layer: networking, domain and persistence.
- **Views** are what the user sees and taps, and SwiftUI updates them when their data changes.
- **The ViewModel** holds a screen's logic, like loading results or handling an error, so it can be tested without the UI.

Screens that only save or list data use SwiftData directly, since it refreshes them by itself; a screen gets a ViewModel when it calls the API.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="Architecture diagram: the App starts the Screens and the Local store, and sizes the Session's cache. Screens use Components, their ViewModel and the Local store. The ViewModel uses the Transformer and the Service, which uses the Session to reach the Web API.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Vocabulary</b></summary>

- `FILE` / `FILES`: code written for this app.
- `LIBRARY`: code from others that the app uses for one job.
- `FRAMEWORK`: code from Apple that the app is built on.
- `TOOL`: what builds, runs and tests the app.
- `EXTERNAL`: a service outside the app.
- `LANGUAGE`: the language the code is written in.

</details>

<details>
<summary><b>Arrows</b></summary>

| From | To | What for |
| --- | --- | --- |
| App | Screens | Shows the first screens; the service reaches them through the SwiftUI environment. |
| App | Local store | Creates the store that keeps saved data. |
| App | Session | Sizes the cache that keeps answers and pictures for offline use. |
| Screens | Components | Reuse shared pieces. |
| Screens | ViewModel | Send what the user does, and show the state that comes back. |
| Screens | Local store | Read and save simple data directly, since SwiftData refreshes them by itself. |
| ViewModel | Transformer | Turns networking models into display models. |
| ViewModel | Service | Asks for data. No screen calls the network itself. |
| Service | Session | Sends each request and gets the JSON back. |
| Session | Web API | Calls the server, or returns the cached answer when the network is down. |

</details>

### Views (UI)

- **Screen updates:** each view keeps its ViewModel in `@State`, so SwiftUI creates it once and redraws only what changes.
- **Navigation:** a `NavigationLink` inside a `NavigationStack` opens each screen, so no coordinator is needed, unlike in many UIKit apps.
- **Soft Cinema design:** NeumorphicSwiftUI makes tappable controls look raised and selected ones pressed in, ParallaxKit makes pictures move on scroll, and SF Pro Rounded matches the soft surfaces, as in the [design prototype](docs/design-prototype.pdf).
- **Liquid Glass (iOS 26):** used only for what floats over the content: the back button, the tab bar, labels over pictures and the season buttons.
- **Search:** `.searchable` adds the iOS search bar, and `.onSubmit(of: .search)` starts the search.
- **Empty states (iOS 17):** `ContentUnavailableView` says what to do before a search, after an error or when nothing is found.
- **Accessibility:** VoiceOver labels describe every control, and text follows the user's chosen size.
- **Localization (Xcode 15):** a String Catalog holds the English and French text.
- **Tabs (iOS 18):** the `Tab` API declares each tab, and Search appears as iOS 26's round search button.

### ViewModel (logic)

- **Observation (iOS 17):** `@Observable` lets the view follow the ViewModel's changes with no extra code, replacing the older `ObservableObject`.
- **Concurrency (Xcode 26):** with `MainActor` default isolation, code runs on the main thread unless marked otherwise, so ViewModels need no `@MainActor` and the app passes Swift 6's strict concurrency checks.
- **Loading and errors:** the ViewModel tracks both, so the screen shows a spinner while waiting and a message when something fails.
- **Transformer:** turns raw API data into the models the screens use, like "2016 – 2025" for years or plain text for HTML summaries, so an API change stays out of the screens. Dates stay dates until shown, so they appear in the user's language.
- **Dependency injection:** the service goes through a protocol and comes from the SwiftUI environment, and each screen passes it to its ViewModel, so tests can give a fake one.

### Networking

- **`async/await`:** the app waits for the API without freezing the screen.
- **`Decodable`:** decodes only the fields the app uses, with optional ones for what the API sometimes leaves out, so a missing or changed field doesn't break a screen.
- **Typed errors:** each API failure has its own error case, so it's clear and easy to test.
- **Offline cache:** `URLCache` keeps answers and pictures, and the service falls back to them when the network is down, so screens already seen still open.
- **DataSession:** a protocol over `URLSession`, so tests give the service a fake session and run without internet.

### Persistence

- **SwiftData (iOS 17):** marking the favorites class `@Model` is enough to save it on the device, with less setup than Core Data.
- **Reads:** `@Query` loads the favorites and refreshes the view when one changes, and each heart filters on its own show with `#Predicate`.
- **Writes:** views save and delete favorites through the model context they get from `@Environment`.

### Privacy

- **Privacy manifest:** `PrivacyInfo.xcprivacy` declares that the app reads `UserDefaults` only for its own settings (reason CA92.1), and that it collects no data and doesn't track.

## Build & run

Requires Xcode 26.5 or later.

```sh
git clone https://github.com/A-bv/TVMaze-plus.git
cd TVMaze-plus
open TVMazeApp/TVMazeApp.xcodeproj
```

Run the **TVMazeApp** scheme with **⌘R**, and the tests with **⌘U** or:

```sh
xcodebuild test -project TVMazeApp/TVMazeApp.xcodeproj -scheme TVMazeApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Tests

- **Swift Testing:** `@Test` marks a test, `#expect` checks a result or an error, and `#require` stops a test early when something it needs is missing.
- **Coverage:** the service, the ViewModels, the Transformers and the models run against mocks, and the saved favorites against an in-memory database, all without internet.
- **Real API data:** recorded JSON has one show fully filled and one with every optional field empty or missing, so decoding is checked against what the API really sends.
- **UI tests:** `XCUIAutomation`, in XCTest since Swift Testing can't drive the UI, runs a test version of the app on recorded JSON through the Guide, search, favorites, empty results and errors, so the tests need no network and the app holds no test code.
- **Accessibility audit:** `performAccessibilityAudit` checks the results screen, apart from what sits under the floating search bar.
- **Continuous integration:** GitHub Actions runs the unit and UI tests on every push and pull request, and the Tests badge shows the result.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

The code is under the MIT license. See [LICENSE](LICENSE).

The show and people data comes from [TVmaze](https://www.tvmaze.com) under the [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/) license, and the app credits TVmaze as its source.
