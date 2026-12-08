# TVMaze-plus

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
- Reopen screens you've already seen, even offline.
- Use the app in English or French, in light or dark mode.

## Interface

- **Liquid Glass (iOS 26):** Apple's see-through material, used only on what floats over the content: the back button, the tab bar, labels over pictures and the season buttons.
- **Tabs (iOS 18):** the `Tab` API declares each tab, and the Search tab appears as the round button iOS 26 shows beside the tab bar.
- **Search:** `.searchable` adds the iOS search bar, and `.onSubmit(of: .search)` runs the search when the user taps Search on the keyboard.
- **Empty states (iOS 17):** `ContentUnavailableView` says what to do before a search, after an error or when nothing is found.
- **Localization (Xcode 15):** a String Catalog holds the English and French text.

## Architecture

The app follows MVVM (Model, View, ViewModel), which splits the code into three roles:

- **Models** are plain data, with one kind per layer (networking, domain, persistence) and a conversion between them. For example, Transformers turn networking models into domain models, and `SavedShowModel` converts itself to and from a domain model.
- **Views** are what the user sees and taps (the Screens and Components in the diagram), and SwiftUI updates them when their data changes.
- **The ViewModel** holds a screen's logic, like loading results or handling an error, so it can be tested without the UI.

Screens that only save or list data use SwiftData directly (the MV pattern), since it refreshes them by itself. A screen that needs the API gets a ViewModel, so no screen calls the API itself.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="Architecture diagram: when the app starts, the App starts the Screens, creates the Local store and sizes the Session's cache. Screens reuse Components, read and save in the Local store, and send actions to their ViewModel. The ViewModel maps data with the Transformer and asks the Service for data, which sends requests through the Session to the Web API over HTTPS.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Built with</b></summary>

| Role | Kind | Name |
| --- | --- | --- |
| Components | `LIBRARY` | [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) and [ParallaxKit](https://github.com/A-bv/ParallaxKit), both by the author |
| Web API | `EXTERNAL` | the [TVmaze API](https://www.tvmaze.com/api), at `api.tvmaze.com` |

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

Each common alternative for a SwiftUI app solves a problem this app does not have:

- **MVC** puts the logic in view controllers. Here SwiftUI has no view controllers, and logic kept in views could not be tested without the UI.
- **TCA** (The Composable Architecture) sends every change through one store and its reducers. Here each screen's state stays local, so a shared store would add code without solving anything.
- **VIPER** splits each screen into five parts. Here the screens are small, so most parts would hold only a few lines.
- **Clean Architecture** adds use-case layers between the screens and the data. Here there is one API and one local store, so the extra layers would only pass calls through.

</details>

### Workflow

Opening a show, from launch to a saved favorite:

1. **Launch.** The *App* (`TVMazeAppApp.swift`) starts the first *Screen*, creates the SwiftData *Local store* and sizes the cache of the *Session*.
2. **Display.** The screen builds what you see from *Components*, e.g. a poster or a raised button.
3. **Interaction.** Tapping a show in the search results opens its screen through a `NavigationLink`, and that screen asks its *ViewModel* to load, e.g. `ShowDetailViewModel.loadDetail`.
4. **Loading.** The ViewModel asks the *Service*, which sends the request through the Session to the *Web API* and decodes the answer. When the network is down, the service falls back to the cached answer.
5. **Mapping.** A *Transformer*, e.g. `ShowDetailTransformer`, turns the answer into the models the screen shows.
6. **Saving.** Tapping the heart saves the show in the Local store straight from the screen (`FavoriteButton`), and `@Query` refreshes the favorites.

Left out of the diagram:

- **Pictures.** `PosterView` loads them directly through the same `URLSession` and its cache, not through the Service.
- **Favorites refresh.** The Favorites ViewModel brings saved shows up to date with the API.

### Presentation

- **Screen updates:** each view keeps its ViewModel in `@State`, so SwiftUI keeps the same one across redraws and updates only what changes.
- **Navigation:** a `NavigationLink` inside a `NavigationStack` opens each screen, so no coordinator is needed, unlike in many UIKit apps.
- **Soft Cinema design:** NeumorphicSwiftUI makes tappable controls look raised and selected ones pressed in, ParallaxKit makes pictures move on scroll, and SF Pro Rounded matches the soft surfaces, as in the [design prototype](docs/design-prototype.pdf).
- **Accessibility:** VoiceOver labels describe every control, and text follows the user's chosen size.

### Logic

- **Observation (iOS 17):** `@Observable` lets the view follow the ViewModel's changes with no extra code, replacing the older `ObservableObject`.
- **Concurrency (Xcode 26):** with `MainActor` default isolation, code runs on the main thread unless marked otherwise, so ViewModels need no `@MainActor` and the app passes Swift 6's strict concurrency checks.
- **Loading and errors:** the ViewModel tracks both, so the screen shows a spinner while waiting and a message when something fails.
- **Transformer:** turns raw API data into the models the screens use, like "2016 – 2025" for years or plain text for HTML summaries, so an API change stays out of the screens. Dates stay dates until shown, so they appear in the user's language.
- **Dependency injection:** the service goes through a protocol and comes from the SwiftUI environment, and each screen passes it to its ViewModel, so tests can give a fake one.

### Networking

- **`async/await`:** the app waits for the API without freezing the screen.
- **`Decodable`:** decodes only the fields the app uses, with optional ones for what the API sometimes leaves out, so a missing or changed field doesn't break a screen.
- **Typed errors:** a bad URL, a bad status and bad JSON each have their own error case, so they're clear and easy to test.
- **Offline cache:** `URLCache` keeps answers and pictures, and the service falls back to them when the network is down, so screens already seen still open.
- **DataSession:** a protocol over `URLSession`, so tests give the service a fake session and run without internet.

### Persistence

- **SwiftData (iOS 17):** a single `@Model` class saves the favorites on the device, with less setup than Core Data.
- **Reads:** `@Query` loads the favorites and refreshes the view when one changes, and each heart filters on its own show with `#Predicate`.
- **Writes:** views save and delete favorites through the model context they get from `@Environment`, and the Favorites ViewModel brings saved shows up to date with the API.

## Build & run

Requires Xcode 26.5 or later.

```sh
git clone https://github.com/A-bv/TVMaze-plus.git
cd TVMaze-plus
open TVMazeApp/TVMazeApp.xcodeproj
```

Press **⌘R** to run the **TVMazeApp** scheme and **⌘U** to run the tests, or from the terminal:

```sh
xcodebuild test -project TVMazeApp/TVMazeApp.xcodeproj -scheme TVMazeApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Replace `iPhone 17 Pro` with any simulator listed by `xcrun simctl list devices available`.

## Tests

- **Swift Testing:** `@Test` marks a test, `#expect` checks a result or an error, and `#require` stops a test early when something it needs is missing.
- **Coverage:** unit tests cover the service, the ViewModels, the Transformers and the models with mocks, and the saved favorites with an in-memory database, all without internet.
- **Real API data:** the tests decode JSON recorded from the real API, including a show with every optional field empty or missing, so decoding is checked against what the API really sends.
- **UI tests:** `XCUIAutomation` runs a test version of the app on recorded JSON through the Guide, search, favorites, empty results and errors, so the tests need no network and the app holds no test code. They use XCTest, since Swift Testing can't drive the UI.
- **Accessibility audit:** `performAccessibilityAudit` checks the results screen, apart from what sits under the floating search bar.
- **Continuous integration:** GitHub Actions runs the unit and UI tests on every push and pull request, and the Tests badge shows the result.

## Privacy

- **Privacy manifest:** `PrivacyInfo.xcprivacy` declares that the app reads `UserDefaults` only for its own settings (reason CA92.1), and that it collects no data and doesn't track.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

The code is under the MIT license. See [LICENSE](LICENSE).

The show and people data comes from [TVmaze](https://www.tvmaze.com) under the [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/) license, and the app credits TVmaze as its source.
