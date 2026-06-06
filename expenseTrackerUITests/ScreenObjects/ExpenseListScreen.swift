import XCTest

enum ExpenseListScreen {
    static func addButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.ExpenseList.AddButton"]
    }
    static func expenseCell(_ title: String, in app: XCUIApplication) -> XCUIElement {
        app.cells.containing(.staticText, identifier: "ET.ExpenseList.CellTitle.\(title)").firstMatch
    }
    static func sectionHeader(_ label: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.ExpenseList.SectionHeader.\(label)"]
    }
    static func deleteButton(for title: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.ExpenseList.Delete.\(title)"]
    }
    static func summaryTabButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.TabBar.Summary"]
    }
}
