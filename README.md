# TVMaze-plus

**An iOS app that helps you find what's on TV tonight and keep up with your favorite shows.**

[![CI](https://github.com/A-bv/TVMaze-plus/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/TVMaze-plus/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/ui-tests.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![iOS 26.5+](https://img.shields.io/badge/iOS-26.5%2B-007AFF?logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-8E44AD)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

The full version of [TVMazeApp](https://github.com/A-bv/TVMazeApp), a minimal app that searches shows and keeps favorites. The data comes from the [TVmaze API](https://www.tvmaze.com/api).

<p align="center">
  <a href="docs/screenshots/tonight.png"><img src="docs/screenshots/tonight.png" width="160" alt="Guide tab with Scrubs as tonight's pick behind a large hero picture with rating, channel and time chips, a strip of seven days and new streaming shows"></a>
  <a href="docs/screenshots/search.png"><img src="docs/screenshots/search.png" width="160" alt="Search results for “stranger” as soft raised rows, each with a poster, years, channel, rating and a heart"></a>
  <a href="docs/screenshots/show.png"><img src="docs/screenshots/show.png" width="160" alt="Stranger Things show screen with its poster as a stretchy header, rating, episode and runtime tiles, and a favorite button"></a>
  <a href="docs/screenshots/favorites.png"><img src="docs/screenshots/favorites.png" width="160" alt="Favorites tab with the next episode of a saved show in an Up next card, above a grid of saved show posters"></a>
  <a href="docs/screenshots/show-dark.png"><img src="docs/screenshots/show-dark.png" width="160" alt="The Severance show screen in dark mode, saved in favorites"></a>
</p>

See also the [design prototype](docs/design-prototype.pdf).

## Features

- **Guide:** see what's on tonight and in the next six days, in the region you choose.
- **Search:** find a show or a person, then explore episodes, cast and pictures.
- **Favorites:** save the shows you like and see when the next episode airs.
- **Translation:** read a summary in English or French, translated on the iPhone.

The screens you have already opened still work offline.

## Architecture

The app follows MVVM (Model, View, ViewModel):

- **Model:** the data.
- **View:** UI elements that show the data and send the user's actions to their ViewModel.
- **ViewModel:** gets the data, holds the screen's state and handles the logic behind its UI elements.
  - e.g. `ShowDetailViewModel` loads a show's episodes and cast when its screen opens, and reports an error if that fails.

A screen without logic needs no ViewModel.

On the diagram, the Screens are the Views. The Models are the data the parts pass to each other, so they have no box on the diagram.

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
| Design system | `LIBRARY` | [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) and [ParallaxKit](https://github.com/A-bv/ParallaxKit), both by the author; [ImageIO](https://developer.apple.com/documentation/imageio), for shrinking pictures; [NaturalLanguage](https://developer.apple.com/documentation/naturallanguage), for detecting a text's language; [Translation](https://developer.apple.com/documentation/translation), for translating summaries; [UIKit](https://developer.apple.com/documentation/uikit), for the navigation bar's fonts and the VoiceOver date picker |
| Web API | `EXTERNAL` | the [TVmaze API](https://www.tvmaze.com/api), at `api.tvmaze.com`, and its pictures, at `static.tvmaze.com` |

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

- **MVC** puts the logic in view controllers. SwiftUI has none, and logic in views cannot be tested without the UI.
- **TCA** (The Composable Architecture) sends every change through one shared store. Here each screen's state stays in its ViewModel and SwiftData shares the favorites, so that store is not needed.
- **VIPER** splits each screen into five parts. Here a `NavigationLink` opens the next screen and the ViewModel calls the Service directly, so the parts for opening screens and for fetching data would be nearly empty.
- **Clean Architecture** adds extra layers between the screens and the data. Here there is one Web API and one Local store, so these layers would have no work to do.

</details>

### Workflow

- **Load:** a screen asks its ViewModel, which gets the data from the Service and maps it with the Transformer.
- **Save:** tapping the heart saves or removes the show in the Local store, and the favorites screen updates.
  - e.g. `FavoriteButton`.
- **Refresh:** the favorites screen asks its ViewModel, which asks the Service for the saved shows again and updates them in the Local store.
  - e.g. `FavoritesViewModel`.

### Presentation

- **Screen updates:** `@State` keeps the ViewModel alive while SwiftUI redraws the parts that changed.
- **Navigation:** a `NavigationLink` opens the detail screens, inside a `NavigationStack`. A sheet opens the settings screen, which has no ViewModel.

### Logic

- **Observation (iOS 17):** the ViewModel is `@Observable`, so the screen follows its changes.
- **Concurrency (Xcode 26):** the app's code runs on the main thread by default (`MainActor` isolation), and passes Swift 6's strict concurrency checks.
- **States:** a ViewModel that loads a screen is loading, loaded or failed, and the screen shows each one.
  - e.g. `LoadingFailure` tells the screen whether the connection or the server failed.
- **Transformer:** turns the raw API data into what the screens show, so the screens don't depend on the API's format.
  - e.g. `ShowTransformer` removes a summary's HTML tags.
- **Dependency injection:** the Service and the Session are protocols held in the SwiftUI environment, so tests can replace them with fakes.

### Networking

- **`async/await`:** the app waits for the Web API without freezing the screen.
- **`Decodable`:** turns the JSON into networking models. The fields the Web API may leave empty are optional.
  - e.g. a show without a summary shows "No summary available."
- **Errors:** a bad URL, a busy or failing server, any other bad status and bad JSON each have their own Service error.
- **Offline cache:** when the network or the server fails, the Service reads the saved answer from `URLCache`.
- **Retry:** when the Web API asks to slow down, the Service waits and tries once more.
- **Pictures:** the Design system loads them through the Session and its cache, without the Service.
  - e.g. `PosterView`.

### Persistence

- **SwiftData (iOS 17):** `@Model` defines a saved favorite, `@Query` reads the favorites and refreshes the views, and the model context adds and removes them, so saving a favorite needs no ViewModel.

## Tests

- **Unit tests (Swift Testing):** the logic of the screens, the calls to the API and the saved favorites.
- **UI tests (XCTest):** the main actions, empty results and errors.
- **Accessibility tests (XCTest):** Apple's audit on every main screen, and on two of them at the largest text size.
- **CI:** GitHub Actions runs them all when the code changes.

The tests use answers recorded from the real API, so they never need the internet.

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, four still open.

**To reach 3/3:** let the app rotate, let a keyboard reach every episode, and make the search field's hint and the back arrow easier to see.

## Privacy

The app collects no data and doesn't track.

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

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE). The show and people data comes from [TVmaze](https://www.tvmaze.com) under the [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/) license.
