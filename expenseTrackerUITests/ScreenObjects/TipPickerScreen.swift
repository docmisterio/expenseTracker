import XCTest

enum TipPickerScreen {
    static func percentButton(_ percent: Int, in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.TipPicker.\(percent)Percent"]
    }
    static func cancelButton(in app: XCUIApplication) -> XCUIElement {
        app.buttons["ET.TipPicker.CancelButton"]
    }
}
