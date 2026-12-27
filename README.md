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
  <a href="docs/screenshots/tonight.png"><img src="docs/screenshots/tonight.png" width="160" alt="Guide tab with The Simpsons as tonight's pick behind a large hero picture with rating, channel and time chips, a strip of seven days and new streaming shows"></a>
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

The app follows MVVM.

<p align="center">
  <a href="docs/architecture-dark.png">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/architecture-dark.png">
      <img src="docs/architecture-light.png" width="100%" alt="Architecture diagram: when the app starts, the App starts the Views, creates the Local store and sets up the Session's cache. Views reuse the Design system, read and save in the Local store, and send actions to their ViewModel. The ViewModel maps data with the Transformer, updates the Local store and asks the Service for data. The Service sends requests through the Session, which reaches the Web API over HTTPS. The Design system loads pictures through the Session.">
    </picture>
  </a>
  <br>
  <sub>Full size: <a href="docs/architecture-light.png">light</a> · <a href="docs/architecture-dark.png">dark</a></sub>
</p>

MVVM stands for **Model** (the data), **View** (what the user sees) and **ViewModel** (the logic behind a screen).

<details>
<summary><b>Built with</b></summary>

| Part | Name | Used for | From |
| --- | --- | --- | --- |
| Design system | [NeumorphicSwiftUI](https://github.com/A-bv/NeumorphicSwiftUI) | raised and pressed shapes | Custom |
| Design system | [ParallaxKit](https://github.com/A-bv/ParallaxKit) | pictures that move with the scroll | Custom |
| Design system | [Translation](https://developer.apple.com/documentation/translation) | translating a summary | Apple |
| Design system | [NaturalLanguage](https://developer.apple.com/documentation/naturallanguage) | finding the language of a text | Apple |
| Design system | [ImageIO](https://developer.apple.com/documentation/imageio) | loading pictures at a smaller size | Apple |
| Design system | [UIKit](https://developer.apple.com/documentation/uikit) | the title font and the date picker for VoiceOver | Apple |
| Local store | [UserDefaults](https://developer.apple.com/documentation/foundation/userdefaults) | the settings | Apple |
| Web API | [TVmaze API](https://www.tvmaze.com/api) | the shows, the people and the listings | TVmaze |

</details>

<details>
<summary><b>Architecture alternatives</b></summary>

- **MVC:** made for view controllers, which SwiftUI doesn't have.
- **Views without ViewModels:** fewer files, but the logic can't be tested without the screen.
- **MVVM-C:** adds Coordinators for the navigation, but SwiftUI's own links are enough here.
- **TCA** (The Composable Architecture): one store for the whole app, but the Local store already shares the favorites.
- **VIPER:** five parts for every screen, most of them nearly empty here.
- **Clean Architecture:** an extra layer between the ViewModels and the data, which would mostly pass calls along.

</details>

<details>
<summary><b>Example workflow: saving a show</b></summary>

1. The user taps a show. Its **View** opens and asks its **ViewModel** for the details.
2. The **ViewModel** asks the **Service**.
3. The **Service** sends the request through the **Session**, which reaches the **Web API**.
4. The **Transformer** turns the answer into the app's own data, and the **View** shows it.
5. The user taps "Add to favorites". The **View** saves the show in the **Local store**.
6. The favorites **View** reads the **Local store**, so the show appears there.

</details>

## Technical choices

### On-device translation

The iPhone translates a text itself, e.g. the summary of a show.

- **How:** when a text isn't in the app's language, a button translates it with Apple's Translation framework.
- **Why:** the user can read it without leaving the app.

### Offline use

The app keeps the answers it receives, e.g. the page of a show.

- **How:** Apple's `URLCache` saves them on the iPhone. The app reads them when the network or the server fails.
- **Why:** the user can reopen a screen without a connection.

### Screens

- **Observation (iOS 17):** Apple's latest way to update SwiftUI screens. A screen redraws when the data in its `@Observable` ViewModel changes.
- **SwiftData (iOS 17):** Apple's latest way to save data on the iPhone. The screens stay up to date with it, e.g. the favorites.
- **Liquid Glass (iOS 26):** Apple's see-through material, for what floats over the content, e.g. the Settings button.

### Concurrency

- **`async/await`:** the app stays responsive during a long task, e.g. loading the listings.
- **Task group:** runs several requests at the same time, e.g. to refresh the favorites.
- **`@MainActor` by default (Xcode 26):** the app's code stays on the main thread, where screens update.
- **`@concurrent` (Xcode 26):** moves heavy work off the main thread, e.g. shrinking a picture.
- **Swift 6:** the compiler rejects code where two threads could change the same data at once.

### Dependency injection

An object receives what it needs, instead of creating it.

- **How:** SwiftUI shares the service with the **Views**, which hand it to their **ViewModels**.
- **Why:** thanks to protocols, tests can replace the real service with a fake one.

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
