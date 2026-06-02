import XCTest

extension XCUIApplication {

    /// Launches with a mock image provider and an in-memory data store.
    /// Used for all scanner-related UI tests.
    func launchWithMockScanner() {
        launchArguments += ["--use-mock-image-provider", "--in-memory-store"]
        launch()
    }

    /// Launches with an in-memory store only (no mock image provider).
    func launchClean() {
        launchArguments += ["--in-memory-store"]
        launch()
    }
}
