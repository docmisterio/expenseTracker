import XCTest

enum ScannerScreen {
    static func cancelButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.Scanner.CancelButton"]
    }
    static func captureButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.Scanner.CaptureButton"]
    }
    static func confirmButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.Scanner.ConfirmButton"]
    }
    static func retakeButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.Scanner.RetakeButton"]
    }
    static func merchantLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.Scanner.MerchantLabel"]
    }
    static func totalLabel(in app: XCUIApplication) -> XCUIElement {
        app.staticTexts["ET.Scanner.TotalLabel"]
    }
    static func editAmountField(in app: XCUIApplication) -> XCUIElement {
        app.textFields["ET.Scanner.EditAmountField"]
    }
}
