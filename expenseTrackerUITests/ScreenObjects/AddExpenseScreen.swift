import XCTest

enum AddExpenseScreen {
    static func titleField(in app: XCUIApplication) -> XCUIElement {
        app.textFields["ET.AddExpense.TitleField"]
    }
    static func amountField(in app: XCUIApplication) -> XCUIElement {
        app.textFields["ET.AddExpense.AmountField"]
    }
    static func datePicker(in app: XCUIApplication) -> XCUIElement {
        app.datePickers["ET.AddExpense.DatePicker"]
    }
    static func categoryPicker(in app: XCUIApplication) -> XCUIElement {
        app.pickers["ET.AddExpense.CategoryPicker"]
    }
    static func scanReceiptButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.AddExpense.ScanReceiptButton"]
    }
    static func saveButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.AddExpense.SaveButton"]
    }
    static func cancelButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.AddExpense.CancelButton"]
    }
    static func notesField(in app: XCUIApplication) -> XCUIElement {
        app.textViews["ET.AddExpense.NotesField"]
    }
    static func tipButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.AddExpense.TipButton"]
    }
}
