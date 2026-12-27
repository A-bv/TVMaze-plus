# TVMaze-plus

**See what's on TV tonight, search shows and people, and keep favorites on device.**

[![CI](https://github.com/A-bv/TVMaze-plus/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/ci.yml)
[![UI tests](https://github.com/A-bv/TVMaze-plus/actions/workflows/ui-tests.yml/badge.svg)](https://github.com/A-bv/TVMaze-plus/actions/workflows/ui-tests.yml)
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
- Check the listings for the next six days, in 16 regions you choose from in Settings.
- Search for shows and people.
- Open a show to see its episodes, cast, crew and pictures.
- Open an episode to see its guests and crew.
- Open a person to see the shows they're known for.
- Save shows to your favorites, shown as a grid or a list and sorted by date added, next episode, name or rating.
- See when the next episode of each favorite airs.
- Open screens you've already seen, even offline.
- Translate a summary written in another language, on the iPhone.
- Use the app in English or French, in light or dark mode.

## Design

- **Soft Cinema:** controls look raised or pressed, the picture at the top of a page stretches when you pull it down, and the font is SF Pro Rounded, as in the [design prototype](docs/design-prototype.pdf).
- **Liquid Glass (iOS 26):** Apple's see-through material, used only on what floats over the content: the back button, the Settings button, the tab bar, labels over pictures and the season buttons.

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

- **Unit tests:** Swift Testing checks the API calls, the logic of the screens, the data models and the saved favorites, without internet.
- **Real API data:** the tests read answers recorded from the real API, including a show with its optional fields empty or missing.
- **UI tests:** a separate test version of the app runs on the same kind of recorded answers, through the Guide, search, favorites, empty results and errors.
- **Accessibility tests:** Apple's audit checks every main screen, then the Guide and favorites again at the largest text size. What it leaves out is explained in [the tests](TVMazeApp/TVMazeAppUITests/TVMazeAppUITests.swift).
- **CI:** GitHub Actions runs all the tests on every push to `main` and pull request that changes more than the docs.

## Accessibility

**Grade: 2/3.** Every WCAG 2.1 AA criterion reviewed on December 27, 2026, four still open.

- **Works:** VoiceOver in the Guide and in Search, larger text, and a keyboard on the main paths.
- **Limits:** the app stays in portrait, and a keyboard may skip a show's episodes. iOS draws two things too pale: the search field's hint in light mode, and the back arrow over a white picture.
- **Not checked:** Voice Control and Switch Control.

## Privacy

- **Privacy manifest:** it declares that the app collects no data and doesn't track.

## Author

Built and maintained by [A-bv](https://github.com/A-bv) · [LinkedIn](https://www.linkedin.com/in/bba4).

## License

MIT. See [LICENSE](LICENSE). The show and people data comes from [TVmaze](https://www.tvmaze.com) under the [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/) license.
