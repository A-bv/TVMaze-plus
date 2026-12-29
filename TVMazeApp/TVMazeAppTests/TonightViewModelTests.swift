//
//  TonightViewModelTests.swift
//  TVMazeAppTests
//
//  Created by Alexandre Bevilacqua on 10.11.2026.
//

import Foundation
import Testing
@testable import TVMazeApp

@MainActor
struct TonightViewModelTests {
    @Test func viewModel_offersAWeekStartingToday() {
        let sut = makeSut(now: now)

        #expect(sut.days.count == 7)
        #expect(sut.days.first == Calendar.current.startOfDay(for: now))
        #expect(sut.selectedDay == sut.days.first)
        #expect(sut.isTonight)
    }

    @Test(arguments: [("US", 9), ("JP", 10)]) func viewModel_startsOnTheRegionsDay(countryCode: String, day: Int) {
        let sut = makeSut(deviceCountryCode: countryCode, now: eveningInNewYork)

        #expect(sut.days.first == makeDay(day))
        #expect(sut.isTonight)
    }

    @Test func viewModel_whenAnotherRegionIsPicked_movesTonightToItsDay() async {
        let sut = makeSut(deviceCountryCode: "JP", now: eveningInNewYork)

        sut.countryCode = "US"
        await sut.loadSchedule(now: eveningInNewYork)

        #expect(sut.selectedDay == makeDay(9))
        #expect(sut.isTonight)
    }

    @Test func viewModel_whenScheduleLoads_isLoaded() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service)

        await sut.loadSchedule()

        #expect(sut.state == .loaded(try makeTonight()))
        #expect(service.requestedCountryCodes == ["US"])
    }

    @Test func viewModel_whenScheduleLoads_offersItsPick() async throws {
        let sut = makeSut(service: try makeService(scheduleCountryCode: "US"))

        await sut.loadSchedule()

        #expect(sut.pick == (try makeTonight()).pick)
    }

    @Test func viewModel_whenScheduleLoads_speaksItsPickWithItsTimeThenItsShow() async throws {
        let sut = makeSut(service: try makeService(scheduleCountryCode: "US"))

        await sut.loadSchedule()

        let spokenPick = String(try #require(sut.spokenPick(in: .current)).characters)
        #expect(spokenPick.hasPrefix(String(localized: "Suggestion for tonight")))
        #expect(spokenPick.contains(try #require(makeTonight().spokenPickAirTime(in: .current))))
        #expect(spokenPick.contains(try #require(sut.pick).show.name))
    }

    @Test func viewModel_beforeScheduleLoads_hasNoPick() {
        #expect(makeSut().pick == nil)
        #expect(makeSut().spokenPick(in: .current) == nil)
    }

    @Test func viewModel_captionsAStreamingEpisodeWithItsChannelAndCode() throws {
        let sut = makeSut()
        let entry = try #require(try makeTonight().streaming.first { $0.show.name == "Love Is Blind" })

        #expect(sut.caption(for: entry) == "Netflix · \(entry.episode.code)")
    }

    @Test func viewModel_startsWithTheDeviceRegion() {
        let sut = makeSut(deviceCountryCode: "GB")

        #expect(sut.countryCode == "GB")
        #expect(sut.region.flag == "🇬🇧")
    }

    @Test func viewModel_whenTheDeviceRegionHasNoListings_startsWithTheUS() {
        let sut = makeSut(deviceCountryCode: "CH")

        #expect(sut.countryCode == "US")
    }

    @Test func viewModel_whenARegionWasPicked_startsWithIt() {
        let defaults = makeDefaults()
        makeSut(defaults: defaults).countryCode = "JP"

        let sut = makeSut(defaults: defaults)

        #expect(sut.countryCode == "JP")
    }

    @Test func viewModel_offersTheDeviceRegionAmongItsRegions() {
        let sut = makeSut()

        #expect(sut.regions.contains(sut.region))
        #expect(sut.regions.map(\.name) == sut.regions.map(\.name).sorted { $0.localizedCompare($1) == .orderedAscending })
    }

    @Test func viewModel_whenAnotherRegionIsPicked_loadsItsSchedule() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service)

        await sut.loadSchedule()
        sut.countryCode = "GB"
        await sut.loadSchedule()

        #expect(service.requestedCountryCodes == ["US", "GB"])
    }

    @Test func viewModel_whenDayIsAlreadyLoaded_doesNotLoadAgain() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service)

        await sut.loadSchedule()
        await sut.loadSchedule()

        #expect(service.requestedCountryCodes == ["US"])
    }

    @Test func viewModel_whenAnotherDayIsSelected_loadsAgain() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service)

        await sut.loadSchedule()
        sut.selectedDay = sut.days[1]
        await sut.loadSchedule()

        #expect(service.requestedCountryCodes == ["US", "US"])
    }

    @Test func viewModel_whenTheFirstDayAnswersLast_keepsTheSelectedDay() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service)
        service.pausedDay = sut.selectedDay
        let firstDay = Task { await sut.loadSchedule() }
        while service.requestedCountryCodes.isEmpty { await Task.yield() }

        sut.selectedDay = sut.days[1]
        await sut.loadSchedule()
        service.schedules = [:]
        service.pausedDay = nil
        await firstDay.value

        #expect(sut.state == .loaded(try makeTonight()))
    }

    @Test func viewModel_whenAnotherDayIsSelected_isNotTonight() {
        let sut = makeSut()

        sut.selectedDay = sut.days[1]

        #expect(!sut.isTonight)
    }

    @Test func viewModel_tonight_titlesItsListingsAndPickForTonight() {
        let sut = makeSut()

        #expect(sut.timelineTitle == String(localized: "On TV tonight"))
        #expect(sut.pickTitle == String(localized: "Tonight's pick"))
    }

    @Test func viewModel_whenAnotherDayIsSelected_titlesItsListingsAndPickWithItsWeekday() {
        let sut = makeSut()

        sut.selectedDay = sut.days[1]

        let weekday = sut.days[1].formatted(.dateTime.weekday(.wide))
        #expect(sut.timelineTitle == String(localized: "On TV \(weekday) evening"))
        #expect(sut.pickTitle == String(localized: "Pick for \(weekday)"))
    }

    @Test func viewModel_whenScheduleFails_isFailed() async {
        let sut = makeSut(service: MockTVMazeAPIService(error: TVMazeAPIServiceError.invalidResponse))

        await sut.loadSchedule()

        #expect(sut.state == .failed(.service))
    }

    @Test func viewModel_whenOnlyStreamingFails_keepsTheTVListings() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        service.webScheduleError = TVMazeAPIServiceError.invalidResponse
        let sut = makeSut(service: service)

        await sut.loadSchedule()

        guard case .loaded(let tonight) = sut.state else {
            Issue.record("The guide is not loaded")
            return
        }
        #expect(tonight.timeSlots == (try makeTonight()).timeSlots)
        #expect(sut.failures == [.streaming: .service])
    }

    @Test func viewModel_whenOnlyTVFails_keepsTheStreamingShows() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        service.scheduleError = TVMazeAPIServiceError.invalidResponse
        let sut = makeSut(service: service)

        await sut.loadSchedule()

        guard case .loaded(let tonight) = sut.state else {
            Issue.record("The guide is not loaded")
            return
        }
        #expect(tonight.streaming == (try makeTonight()).streaming)
        #expect(sut.failures == [.tv: .service])
    }

    @Test func viewModel_whenASourceFailed_loadsItAgainNextTime() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        service.webScheduleError = TVMazeAPIServiceError.invalidResponse
        let sut = makeSut(service: service)

        await sut.loadSchedule()
        service.webScheduleError = nil
        await sut.loadSchedule()

        #expect(sut.state == .loaded(try makeTonight()))
        #expect(sut.failures.isEmpty)
    }

    @Test func viewModel_whenTheDayChanges_movesTonightToTheNewDay() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service, now: now)
        let tomorrow = now.addingTimeInterval(86_400)

        await sut.loadSchedule(now: now)
        await sut.loadSchedule(now: tomorrow)

        #expect(sut.days.first == Calendar.current.startOfDay(for: tomorrow))
        #expect(sut.isTonight)
        #expect(service.requestedCountryCodes == ["US", "US"])
    }

    @Test func viewModel_whenTheDayChanges_keepsAnotherSelectedDay() async {
        let sut = makeSut(now: now)
        let selectedDay = sut.days[2]
        sut.selectedDay = selectedDay

        await sut.loadSchedule(now: now.addingTimeInterval(86_400))

        #expect(sut.selectedDay == selectedDay)
        #expect(sut.days[1] == selectedDay)
    }

    @Test func viewModel_whenTheListingsAreOld_refreshesThem() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service, now: now)

        await sut.loadSchedule(now: now)
        await sut.loadSchedule(now: now.addingTimeInterval(3600))

        #expect(service.requestedCountryCodes == ["US", "US"])
    }

    @Test func viewModel_whenTheListingsWereCached_loadsThemAgainNextTime() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        service.isOffline = true
        let sut = makeSut(service: service, now: now)

        await sut.loadSchedule(now: now)
        #expect(sut.state == .loaded(try makeTonight()))
        service.isOffline = false
        await sut.loadSchedule(now: now)
        await sut.loadSchedule(now: now)

        #expect(service.requestedCountryCodes == ["US", "US"])
    }

    @Test func viewModel_whenARefreshFails_keepsTheListings() async throws {
        let service = try makeService(scheduleCountryCode: "US")
        let sut = makeSut(service: service, now: now)

        await sut.loadSchedule(now: now)
        service.scheduleError = TVMazeAPIServiceError.invalidResponse
        service.webScheduleError = TVMazeAPIServiceError.invalidResponse
        await sut.loadSchedule(now: now.addingTimeInterval(3600))

        #expect(sut.state == .loaded(try makeTonight()))
    }
}

extension TonightViewModelTests {
    private var now: Date {
        Date(timeIntervalSince1970: 1_794_300_000)
    }

    /// 9 November at 19:00 in New York, and 10 November at 9:00 in Tokyo.
    private var eveningInNewYork: Date {
        Date(timeIntervalSince1970: 1_794_268_800)
    }

    private func makeDay(_ day: Int) -> Date? {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 11, day: day))
    }

    @discardableResult
    private func makeSut(
        service: TVMazeAPIService = MockTVMazeAPIService(),
        defaults: UserDefaults? = nil,
        deviceCountryCode: String = "US",
        now: Date = .now
    ) -> TonightViewModel {
        TonightViewModel(
            service: service,
            defaults: defaults ?? makeDefaults(),
            deviceCountryCode: deviceCountryCode,
            now: now)
    }

    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: UUID().uuidString) ?? .standard
    }

    private func makeService(scheduleCountryCode: String) throws -> MockTVMazeAPIService {
        let service = MockTVMazeAPIService()
        service.schedules[scheduleCountryCode] = try Fixtures.decode([ScheduleEpisodeModel].self, named: "schedule_response")
        service.webSchedule = try Fixtures.decode([ScheduleEpisodeModel].self, named: "web_schedule_response")
        return service
    }

    private func makeTonight() throws -> TonightItemModel {
        TonightTransformer().transform(
            schedule: try Fixtures.decode([ScheduleEpisodeModel].self, named: "schedule_response"),
            webSchedule: try Fixtures.decode([ScheduleEpisodeModel].self, named: "web_schedule_response"),
            countryCode: "US")
    }
}
