# TVMaze-plus

**See what's on TV tonight, search shows and people, and keep favorites on device.**

[![Tests](https://github.com/A-bv/TVMaze-plus/actions/workflows/tests.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/tests.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

A native SwiftUI app built on the [TVmaze API](https://www.tvmaze.com/api). Its only dependencies are two design kits of my own, [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) and [ParallaxKit](https://github.com/A-bv/ParallaxKit), added as Swift packages. It builds on [TVMazeApp](https://github.com/A-bv/TVMazeApp), a minimal version that searches shows and keeps favorites.

<p align="center">
  <a href="docs/screenshots/tonight.png"><img src="docs/screenshots/tonight.png" width="160" alt="Guide tab with Scrubs as tonight's pick behind a large hero picture with rating, channel and time chips, a strip of seven days and new streaming shows"></a>
  <a href="docs/screenshots/search.png"><img src="docs/screenshots/search.png" width="160" alt="Search results for “stranger” as soft raised rows, each with a poster, years, channel, rating and a heart"></a>
  <a href="docs/screenshots/show.png"><img src="docs/screenshots/show.png" width="160" alt="Stranger Things show screen with its poster as a stretchy header, rating, episode and runtime tiles, and a favorite button"></a>
  <a href="docs/screenshots/favorites.png"><img src="docs/screenshots/favorites.png" width="160" alt="Favorites tab with the next episode of a saved show in an Up next card, above a grid of saved show posters"></a>
  <a href="docs/screenshots/show-dark.png"><img src="docs/screenshots/show-dark.png" width="160" alt="The Severance show screen in dark mode, saved in favorites"></a>
</p>

## Features

- See what's on TV tonight, with a pick of the night and new episodes on streaming.
- Check the listings for the next six days, in 16 regions.
- Search for shows and people.
- Open a show to see its episodes, cast, crew and pictures.
- Open an episode to see its guests and crew.
- Open a person to see the shows they're known for.
- Save shows to your favorites, shown as a grid or a list and sorted by date added, next episode, name or rating.
- See when the next episode of each favorite airs.
- Open screens you've already seen, even offline.
- Choose the region of the listings in Settings.
- Use the app in English or French, in light or dark mode.

## Interface

- **Soft Cinema design:** controls look raised or pressed, pictures move on scroll, and the font is SF Pro Rounded, as in the [design prototype](docs/design-prototype.pdf).
- **Liquid Glass (iOS 26):** Apple's see-through material, used only on what floats over the content: the back button, the Settings button, the tab bar, labels over pictures and the season buttons.
- **Tabs (iOS 18):** Search has its own round button beside the tab bar, as in Apple's apps.
- **Search:** the standard iOS search bar, and the search runs when you tap Search on the keyboard.
- **Empty states (iOS 17):** the system's empty screen says what to do before a search, after an error or when nothing is found.
- **Localization (Xcode 15):** one String Catalog holds the English and French text.
- **Translation (iOS 18):** a summary in another language has a Translate button, which translates it on the iPhone with Apple's Translation framework, so the language is downloaded only when asked.
- **Accessibility:** VoiceOver reads each cell in one swipe, in English when its title is English. Text follows the user's chosen size.

## Architecture

The app follows MVVM (Model, View, ViewModel). The code has five layers:

- **Entry** starts the app: the App.
- **Presentation** is what the user sees and taps: the Screens, built from the pieces of the Design system.
  - e.g. a list of shows, a search bar.
- **Logic** is the work behind a screen: its ViewModel, and the Transformer that shapes data. A ViewModel has no UI code, so tests run it directly. A screen without logic has no ViewModel.
  - e.g. the show screen has one, to load the show and handle an error. The settings screen has none.
- **Persistence** saves data on the device: the Local store. A screen that saves and reads data uses it directly, because SwiftData handles that (the MV pattern, Model-View).
  - e.g. the favorites. Their screen also has a ViewModel, which refreshes them from the API and sorts them.
- **Networking** talks to the server: the Service fetches data, and the Session sends its requests and caches the answers. The Web API is the **Server**, outside the app.

In MVVM terms, a Screen is the View, and the Models are the plain data that the layers pass to each other.

- e.g. a show with its name, poster and rating. It has three Models: a networking model as the Web API sends it, a domain model as the Screens show it, and a persistence model as the Local store saves it.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="Architecture diagram: when the app starts, the App starts the Screens, creates the Local store and sizes the Session's cache. Screens reuse the Design system, read and save in the Local store, and send actions to their ViewModel. The Design system loads pictures through the Session. The ViewModel maps data with the Transformer and asks the Service for data, which sends requests through the Session to the Web API over HTTPS.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

<details>
<summary><b>Built with</b></summary>

| Role | Kind | Name |
| --- | --- | --- |
| Design system | `LIBRARY` | [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) and [ParallaxKit](https://github.com/A-bv/ParallaxKit), both by the author |
| Web API | `EXTERNAL` | the [TVmaze API](https://www.tvmaze.com/api), at `api.tvmaze.com`, and its pictures, at `static.tvmaze.com` |

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

Why not another architecture:

- **MVC** puts the logic in view controllers. SwiftUI has none, and logic in views cannot be tested without the UI.
- **TCA** (The Composable Architecture) sends every change through one store and its reducers. Here each screen's state stays local, so a shared store is not needed.
- **VIPER** splits each screen into five parts. Here the screens are small, so most parts would be nearly empty.
- **Clean Architecture** adds use-case layers between the screens and the data. Here there is one API and one local store, so these layers would only pass calls through.

</details>

### Workflow

1. **Launch.** The *App* opens the first *Screen*, creates the *Local store* and sets the size of the *Session*'s cache.
2. **Display.** The screen uses the styles and pieces of the *Design system*.
   - e.g. a poster, a raised button.
3. **Action.** When you open a show, its screen asks its *ViewModel* to load it.
   - e.g. `ShowDetailViewModel.loadDetail`.
4. **Data.** The ViewModel asks the *Service*, which sends the request through the Session to the *Web API*. A *Transformer* shapes the answer for the screen.
   - e.g. `ShowDetailTransformer`.
5. **Saving.** When you tap the heart, the screen saves the show in the Local store.
   - e.g. `FavoriteButton`.
6. **Next screen.** Tapping a show opens its screen, and the flow starts again at step 2.
   - e.g. a `NavigationLink` in the search results.

### Presentation

- **Screen updates:** each view keeps its ViewModel in `@State`, so SwiftUI keeps the same one across redraws.
- **Navigation:** a `NavigationLink` inside a `NavigationStack` opens each detail screen, so the app needs no coordinator.
- **Soft Cinema design:** NeumorphicSwiftUI makes controls look raised or pressed, ParallaxKit moves pictures on scroll, and the font is SF Pro Rounded, as in the [design prototype](docs/design-prototype.pdf).
- **Accessibility:** VoiceOver reads each cell in one swipe, in English when its title is English, stops at each section, and chooses the day in a single element. Text follows the user's chosen size.

### Logic

- **Observation (iOS 17):** `@Observable` makes the view update when the ViewModel changes. It replaces `ObservableObject`.
- **Concurrency (Xcode 26):** code runs on the main thread by default (`MainActor` default isolation), so ViewModels need no `@MainActor` and the app passes Swift 6's strict concurrency checks.
- **Loading and errors:** the ViewModel tracks both, so the screen shows a spinner or an error message.
  - e.g. the show screen says whether the connection or the server failed.
- **Transformer:** turns raw API data into the models the screens use, so an API change stays out of the screens.
  - e.g. an HTML summary becomes plain text.
- **Dependency injection:** the Service sits behind a protocol and comes from the SwiftUI environment, so tests give a fake one.

### Networking

- **`async/await`:** the app waits for the API without freezing the screen.
- **`Decodable`:** turns the API's JSON into networking models. The fields the API sometimes omits are optional, so a missing one does not break a screen.
- **Typed errors:** a bad URL, a bad status, a busy or failing server and bad JSON each have their own error case. Tests check the last three.
- **Offline cache:** when the network or the server fails, the Service reads the answer from `URLCache`, so a screen seen once opens offline.
- **Retry:** when the API asks to slow down, the Service waits and tries once more.
- **Pictures:** `PosterView` in the Design system loads them through the Session and its cache, without the Service.
- **DataSession:** a protocol over `URLSession`, so tests give the service a fake session and run without internet.

### Persistence

- **SwiftData (iOS 17):** one `@Model` class saves the favorites on the device.
- **Reads:** `@Query` loads the favorites and refreshes the view when one changes.
- **Writes:** views save and delete favorites through the model context. The Favorites ViewModel updates saved shows from the API.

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

Replace `iPhone 17 Pro` with any iPhone simulator on iOS 26.5 or later listed by `xcrun simctl list devices available`.

## Tests

- **Swift Testing:** `@Test` marks a test, `#expect` checks a result or an error, and `#require` stops a test early when something it needs is missing.
- **Coverage:** unit tests cover the service, the ViewModels, the Transformers and the models with mocks, and the saved favorites with an in-memory database, all without internet.
- **Real API data:** the tests decode JSON recorded from the real API, including a show with every optional field empty or missing, so decoding is checked against what the API really sends.
- **UI tests:** `XCUIAutomation` runs a test version of the app on recorded JSON through the Guide, search, favorites, empty results and errors, so the tests need no network and the app holds no test code. They use XCTest, since Swift Testing can't drive the UI.
- **Accessibility audit:** `performAccessibilityAudit` checks the Guide, search results, show, episode, person and favorites screens, then the Guide and favorites again at the largest text size. The few results it leaves out, such as the contrast it misreads on pictures, are explained in [the UI tests](TVMazeApp/TVMazeAppUITests/TVMazeAppUITests.swift).
- **Continuous integration:** GitHub Actions runs the unit and UI tests on every push to main and every pull request that changes more than the docs. A failing test gets up to three tries, so a slow machine does not fail the run. The Tests badge shows the result.

## Privacy

- **Privacy manifest:** `PrivacyInfo.xcprivacy` declares that the app reads `UserDefaults` only for its own settings (reason CA92.1), and that it collects no data and doesn't track.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

The code is under the MIT license. See [LICENSE](LICENSE).

The show and people data comes from [TVmaze](https://www.tvmaze.com) under the [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/) license, and the app credits TVmaze as its source.
