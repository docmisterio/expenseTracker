import XCTest

enum ExpenseDetailScreen {
    static func editButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.ExpenseDetail.EditButton"]
    }
    static func titleLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.ExpenseDetail.TitleLabel"]
    }
    static func amountLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.ExpenseDetail.AmountLabel"]
    }
    static func categoryLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.ExpenseDetail.CategoryLabel"]
    }
    static func receiptThumbnail(in app: XCUIApplication) -> XCUIElement {
        app.images["ET.ExpenseDetail.ReceiptThumbnail"]
    }
    static func deleteButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.ExpenseDetail.DeleteButton"]
    }
    static func saveButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.ExpenseDetail.SaveButton"]
    }
}
