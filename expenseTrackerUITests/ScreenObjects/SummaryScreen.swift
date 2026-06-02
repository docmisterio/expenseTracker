import XCTest

enum SummaryScreen {
    static func byCategoryChart(in app: XCUIApplication) -> XCUIElement {
        app.otherElements["ET.Summary.ByCategoryChart"]
    }
    static func overTimeChart(in app: XCUIApplication) -> XCUIElement {
        app.otherElements["ET.Summary.OverTimeChart"]
    }
    static func totalAmountLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.Summary.TotalAmountLabel"]
    }
    static func periodSegmentedControl(in app: XCUIApplication) -> XCUIElement {
        app.segmentedControls["ET.Summary.PeriodControl"]
    }
}
