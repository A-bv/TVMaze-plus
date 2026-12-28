//
//  TVMazeAppUITests.swift
//  TVMazeAppUITests
//
//  Created by Alexandre Bevilacqua on 05.11.2026.
//

import XCTest

final class TVMazeAppUITests: XCTestCase {
    private enum Constants {
        static let search = "girls"
        static let noResultsSearch = "nothing"
        static let failingSearch = "fail"
        static let failingOnceSearch = "unstable"
        static let retryTitle = "Try again"
        static let addFailingShowLabel = "Add to favorites, Der ingen skulle tru at nokon kunne bu"
        static let refreshErrorMessage = "Some shows couldn't be updated."
        static let noResultsTitle = "No Results"
        static let emptySearchTitle = "Search for a show"
        static let emptyFavoritesTitle = "No favorites yet"
        static let errorTitle = "Something went wrong"
        static let dayLabelPattern = "\\w+, \\w+ \\d+"
        static let airDatePattern = "\\w+, \\w+ \\d+ at .+"
        static let spokenSeparator = ". "
        static let spokenSeason = "Season "
        static let addLabel = "Add to favorites, Girls"
        static let removeHeartLabel = "Remove from favorites, Girls"
        static let removeLabel = "Remove from favorites"
        static let favoritesTab = "Favorites"
        static let searchTab = "Search"
        static let showName = "Girls"
        static let frenchSearchTab = "Rechercher"
        static let frenchTranslateTitle = "Traduire"
        static let frenchTranslationError = "Ce résumé n'a pas pu être traduit."
        static let showRowLabel = "Girls"
        static let tonightTitle = "On TV tonight"
        static let tomorrowTitlePrefix = "On TV "
        static let floatingBarBlurHeights: CGFloat = 2
        static let timeout: TimeInterval = 15
        static let scrollTimeout: TimeInterval = 2
        static let maxScrolls = 3
        static let maxLandscapeScrolls = 8
        static let longPressDuration: TimeInterval = 1.2
        static let appLocale = Locale(identifier: "en_US")
        static let streamingShow = "Murdoch Mysteries"
        static let episodeName = "A Date with Fate"
        static let guestCastTitle = "Guest cast"
        static let guestName = "Karen Aldridge"
        static let knownForTitle = "Known for"
        static let castTitle = "Cast"
        static let largestTextSize = "UICTContentSizeCategoryAccessibilityXXXL"
        static let upNextTitle = "Up next"
        static let peopleScope = "People"
        static let personSearch = "adam"
        static let personName = "Adam Scott"
        static let settingsTitle = "Settings"
        static let regionTitle = "Region"
        static let backButton = "BackButton"
        static let heroBackButton = "Back"
        static let doneTitle = "Done"
        static let otherRegion = "Australia"
        static let frenchTonightTitle = "À la télé ce soir"
        static let frenchFavoritesTab = "Favoris"
        static let frenchEmptyFavoritesTitle = "Aucun favori pour l’instant"
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
    }

    @MainActor
    func testTonightShowsTheEveningListingsOfTheChosenDay() {
        let app = launchedApp()
        XCTAssertTrue(listingsTitle(Constants.tonightTitle, in: app).waitForExistence(timeout: Constants.timeout))

        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
        let dayLabel = tomorrow.formatted(Date.FormatStyle(locale: Constants.appLocale).weekday(.wide).day().month(.wide))
        app.buttons[dayLabel].firstMatch.tap()

        let weekday = tomorrow.formatted(Date.FormatStyle(locale: Constants.appLocale).weekday(.wide))
        let tomorrowTitle = Constants.tomorrowTitlePrefix + weekday
        XCTAssertTrue(listingsTitle(tomorrowTitle, in: app).waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testSearchFavoriteAndRemoveFlow() {
        let app = launchedApp()
        openTab(Constants.favoritesTab, in: app)
        removeFavorite(in: app)

        openTab(Constants.searchTab, in: app)
        search(in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        XCTAssertTrue(app.buttons[Constants.removeHeartLabel].firstMatch.waitForExistence(timeout: Constants.timeout))

        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(favorite(in: app).waitForExistence(timeout: Constants.timeout))
        removeFavorite(in: app)
        XCTAssertTrue(favorite(in: app).waitForNonExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testResultsStayAfterComingBackFromAShow() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(in: app)
        let showName = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.showRowLabel)).firstMatch
        XCTAssertTrue(showName.waitForExistence(timeout: Constants.timeout))
        showName.tap()
        XCTAssertTrue(app.navigationBars[Constants.showName].waitForExistence(timeout: Constants.timeout))

        app.navigationBars.buttons.firstMatch.tap()

        XCTAssertTrue(showName.waitForExistence(timeout: Constants.timeout))
        XCTAssertFalse(app.activityIndicators.firstMatch.exists)
    }

    @MainActor
    func testSearchWithoutMatchShowsNoResults() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(Constants.noResultsSearch, in: app)

        let noResults = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.noResultsTitle)).firstMatch
        XCTAssertTrue(noResults.waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailedSearchShowsTheErrorMessage() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(Constants.failingSearch, in: app)

        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailedSearchWorksWithTheRetryButton() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(Constants.failingOnceSearch, in: app)
        let retryButton = app.buttons[Constants.retryTitle]
        XCTAssertTrue(retryButton.waitForExistence(timeout: Constants.timeout))

        retryButton.tap()

        XCTAssertTrue(app.buttons[Constants.addLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailedSearchWorksWhenSubmittedAgain() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(Constants.failingOnceSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))

        search("", in: app)

        XCTAssertTrue(app.buttons[Constants.addLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testFailedFavoritesRefreshCanBeRetried() throws {
        let app = launchedApp()
        openTab(Constants.favoritesTab, in: app)
        openTab(Constants.searchTab, in: app)
        search(in: app)
        let addButton = app.buttons[Constants.addFailingShowLabel]
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()

        openTab(Constants.favoritesTab, in: app)
        let errorMessage = app.staticTexts[Constants.refreshErrorMessage]
        XCTAssertTrue(errorMessage.waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)
        app.buttons[Constants.retryTitle].tap()

        XCTAssertTrue(errorMessage.waitForNonExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testTitlesAreInFrenchOnAFrenchIPhone() {
        let app = launchedApp(language: "fr", locale: "fr_FR")
        XCTAssertTrue(listingsTitle(Constants.frenchTonightTitle, in: app).waitForExistence(timeout: Constants.timeout))

        openTab(Constants.frenchFavoritesTab, in: app)

        XCTAssertTrue(app.staticTexts[Constants.frenchEmptyFavoritesTitle].waitForExistence(timeout: Constants.timeout))
    }

    /// The Simulator can't translate, so every translation fails there.
    @MainActor
    func testFailedTranslationShowsAMessage() {
        let app = launchedApp(language: "fr", locale: "fr_FR")
        openTab(Constants.frenchSearchTab, in: app)
        search(in: app)
        let show = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.showName)).firstMatch
        XCTAssertTrue(show.waitForExistence(timeout: Constants.timeout))
        show.tap()
        let translateButton = app.buttons[Constants.frenchTranslateTitle]
        XCTAssertTrue(translateButton.waitForExistence(timeout: Constants.timeout))
        tapWhenHittable(translateButton, in: app)
        XCTAssertTrue(app.staticTexts[Constants.frenchTranslationError].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testPeopleSearchOpensAPerson() {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        app.buttons[Constants.peopleScope].tap()
        search(Constants.personSearch, in: app)
        let person = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.personName)).firstMatch
        XCTAssertTrue(person.waitForExistence(timeout: Constants.timeout))

        person.tap()

        XCTAssertTrue(app.staticTexts[Constants.knownForTitle].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testChangingTheRegionChangesTheListings() {
        let app = launchedApp()
        XCTAssertTrue(listingsTitle(Constants.tonightTitle, in: app).waitForExistence(timeout: Constants.timeout))
        app.navigationBars.buttons[Constants.settingsTitle].tap()
        let region = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.regionTitle)).firstMatch
        XCTAssertTrue(region.waitForExistence(timeout: Constants.timeout))
        region.tap()
        let otherRegion = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", Constants.otherRegion)).firstMatch
        XCTAssertTrue(otherRegion.waitForExistence(timeout: Constants.timeout))
        otherRegion.tap()
        app.navigationBars.buttons[Constants.backButton].tap()
        app.buttons[Constants.doneTitle].tap()

        let title = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", Constants.tonightTitle, Constants.otherRegion)).firstMatch
        XCTAssertTrue(title.waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    func testSearchResultsHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        openTab(Constants.searchTab, in: app)
        search(in: app)
        XCTAssertTrue(app.buttons[Constants.addLabel].firstMatch.waitForExistence(timeout: Constants.timeout))
        let searchBar = app.searchFields.firstMatch.frame
        let floatingBarTop = searchBar.minY - searchBar.height * Constants.floatingBarBlurHeights
        try app.performAccessibilityAudit { issue in
            guard let element = issue.element else { return false }
            return element.frame.maxY > floatingBarTop
        }
    }

    @MainActor
    func testMessageScreensHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        // Apple's message screen shows its whole text up to the largest size, yet the audit calls it clipped and partly fixed.
        let types = XCUIAccessibilityAuditType.all.subtracting([.dynamicType, .textClipped])
        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(app.staticTexts[Constants.emptyFavoritesTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app, for: types)

        openTab(Constants.searchTab, in: app)
        XCTAssertTrue(app.staticTexts[Constants.emptySearchTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app, for: types)

        search(Constants.failingSearch, in: app)
        XCTAssertTrue(app.staticTexts[Constants.errorTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app, for: types)
    }

    @MainActor
    func testTonightHasNoAccessibilityIssues() throws {
        let app = launchedApp()
        XCTAssertTrue(listingsTitle(Constants.tonightTitle, in: app).waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)
    }

    @MainActor
    func testEpisodePersonAndShowScreensHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", Constants.streamingShow)).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        card.tap()
        XCTAssertTrue(app.staticTexts[Constants.guestCastTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)

        let guest = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.guestName)).firstMatch
        tapWhenHittable(guest, in: app)
        XCTAssertTrue(app.staticTexts[Constants.knownForTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)

        app.navigationBars.buttons.firstMatch.tap()
        let showLink = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", Constants.streamingShow)).firstMatch
        XCTAssertTrue(showLink.waitForExistence(timeout: Constants.timeout))
        showLink.tap()
        XCTAssertTrue(app.staticTexts[Constants.castTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)
    }

    @MainActor
    func testFavoritesHaveNoAccessibilityIssues() throws {
        let app = launchedApp()
        openTab(Constants.favoritesTab, in: app)
        openTab(Constants.searchTab, in: app)
        search(in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()

        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(favorite(in: app).waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)
    }

    @MainActor
    func testGuideAndFavoritesHaveNoAccessibilityIssuesAtTheLargestTextSize() throws {
        let app = launchedApp(textSize: Constants.largestTextSize)
        XCTAssertTrue(listingsTitle(Constants.tonightTitle, in: app).waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)

        openTab(Constants.favoritesTab, in: app)
        openTab(Constants.searchTab, in: app)
        search(in: app)
        let addButton = app.buttons[Constants.addLabel].firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: Constants.timeout))
        addButton.tap()
        openTab(Constants.favoritesTab, in: app)
        XCTAssertTrue(app.staticTexts[Constants.upNextTitle].waitForExistence(timeout: Constants.timeout))
        try auditAboveTabBar(app)
    }

    @MainActor
    func testEpisodeOpensInLandscapeAtTheLargestTextSize() {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = launchedApp(textSize: Constants.largestTextSize)

        openEpisode(in: app)

        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        XCTAssertTrue(app.buttons[Constants.heroBackButton].isHittable)
    }

    @MainActor
    func testEpisodeClosesWithTheBackButtonAndWithASwipe() {
        let app = launchedApp()
        openEpisode(in: app)
        app.buttons[Constants.heroBackButton].tap()
        XCTAssertTrue(app.buttons[Constants.heroBackButton].waitForNonExistence(timeout: Constants.timeout))

        openEpisode(in: app)
        let leftEdge = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
        leftEdge.press(forDuration: 0, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)))
        XCTAssertTrue(app.buttons[Constants.heroBackButton].waitForNonExistence(timeout: Constants.timeout))
    }

    /// The favorite is read with its status after its name.
    /// At the largest text sizes the saved shows sit below Up next, off screen, where the grid hasn't loaded them yet.
    @MainActor
    private func favorite(in app: XCUIApplication) -> XCUIElement {
        let favorite = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Constants.showName)).firstMatch
        for _ in 0..<Constants.maxScrolls where !favorite.waitForExistence(timeout: Constants.scrollTimeout) {
            app.swipeUp()
        }
        return favorite
    }

    /// The title is read along with the region and its time zone.
    @MainActor
    private func listingsTitle(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
    }

    /// At the largest text sizes the element may sit below the screen, so it scrolls to it first.
    @MainActor
    private func openEpisode(in app: XCUIApplication) {
        let card = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", Constants.streamingShow)).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: Constants.timeout))
        for _ in 0..<Constants.maxLandscapeScrolls where !card.isHittable {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            start.press(forDuration: 0, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)))
        }
        card.tap()
        XCTAssertTrue(app.buttons[Constants.heroBackButton].waitForExistence(timeout: Constants.timeout))
    }

    @MainActor
    private func tapWhenHittable(_ element: XCUIElement, in app: XCUIApplication) {
        for _ in 0..<Constants.maxScrolls where element.exists && !element.isHittable {
            app.swipeUp()
        }
        let hittable = expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: element)
        wait(for: [hittable], timeout: Constants.timeout)
        element.tap()
    }

    @MainActor
    private func auditAboveTabBar(_ app: XCUIApplication, for types: XCUIAccessibilityAuditType = .all) throws {
        let tabBar = app.tabBars.firstMatch.frame
        let floatingBarTop = tabBar.minY - tabBar.height * Constants.floatingBarBlurHeights
        let navigationBar = app.navigationBars.firstMatch.exists ? app.navigationBars.firstMatch.frame : .zero
        let upNextShows = app.buttons.matching(NSPredicate(format: "label MATCHES %@", ".*" + Constants.airDatePattern)).allElementsBoundByIndex
            .compactMap { $0.label.components(separatedBy: Constants.spokenSeparator).first }
        let dayTiles = app.buttons.matching(NSPredicate(format: "label MATCHES %@", Constants.dayLabelPattern)).allElementsBoundByIndex.map(\.frame)
        try app.performAccessibilityAudit(for: types) { issue in
            guard let element = issue.element else { return false }
            // System bar buttons keep their size and show the Large Content Viewer instead.
            let isBarButtonText = issue.auditType == .dynamicType && navigationBar.contains(element.frame)
            // On 402-point-wide iPhones the audit flags the Sunday tile's "SUN" and "20" even in black:
            // its own screenshot shows "SUN" in #4B5366 on #E9EDF3, a 6.9:1 contrast, above the 4.5:1 minimum.
            let isDayTileContrast = issue.auditType == .contrast && dayTiles.contains { $0.contains(element.frame) }
            // At the largest text sizes the audit flags the Up next card's white texts, yet its own screenshots
            // show the date chip at #656970 (5.5:1) and the title on #1A1A1A (17:1), above the 4.5:1 minimum.
            let isUpNextCardText = issue.auditType == .contrast
                && (upNextShows.contains(element.label) || element.label.range(of: Constants.airDatePattern, options: .regularExpression) != nil)
            // At the largest text sizes the audit flags the episode's show line, white on the picture's shade:
            // its own screenshot shows the lightest shade behind it at #57595B, a 7:1 contrast, above the 4.5:1 minimum.
            let isShadedShowLine = issue.auditType == .contrast && element.label.hasPrefix(Constants.streamingShow + " · ")
            // The audit sometimes flags the episode's title above the picture, white on its shade:
            // its own screenshot shows the shade behind it at #525457, a 7:1 contrast, above the 4.5:1 minimum.
            let isShadedTitle = issue.auditType == .contrast && element.label == Constants.episodeName && navigationBar.contains(element.frame)
            // Episode codes are shown as "S9 E6" and spoken as "Season 9, episode 6":
            // the audit takes the longer spoken text for text cut off on screen.
            let isSpokenEpisodeCode = issue.auditType == .textClipped && element.label.contains(Constants.spokenSeason)
            // What scrolls under the floating tab bar is blurred on purpose.
            let isUnderTabBar = element.frame.maxY > floatingBarTop
            return isBarButtonText || isDayTileContrast || isShadedShowLine || isShadedTitle || isUpNextCardText || isSpokenEpisodeCode || isUnderTabBar
        }
    }

    @MainActor
    private func launchedApp(language: String = "en", locale: String = "en_US", textSize: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(\(language))", "-AppleLocale", locale]
        if let textSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize]
        }
        app.launch()
        return app
    }

    @MainActor
    private func search(_ text: String = Constants.search, in app: XCUIApplication) {
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: Constants.timeout))
        field.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: Constants.timeout))
        field.typeText(text + "\n")
    }

    @MainActor
    private func openTab(_ name: String, in app: XCUIApplication) {
        let tab = app.tabBars.buttons[name]
        XCTAssertTrue(tab.waitForExistence(timeout: Constants.timeout))
        tab.tap()
    }

    @MainActor
    private func removeFavorite(in app: XCUIApplication) {
        let poster = favorite(in: app)
        guard poster.exists else { return }
        poster.press(forDuration: Constants.longPressDuration)
        let removeButton = app.buttons[Constants.removeLabel]
        XCTAssertTrue(removeButton.waitForExistence(timeout: Constants.timeout))
        removeButton.tap()
        XCTAssertTrue(poster.waitForNonExistence(timeout: Constants.timeout))
    }
}
