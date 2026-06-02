import XCTest

final class AddExpenseScanFlowTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchWithMockScanner()
    }

    func testScanFlow_scanReceiptButtonPresent() {
        ExpenseListScreen.addButton(in: app).tap()

        XCTAssert(AddExpenseScreen.scanReceiptButton(in: app).waitForExistence(timeout: 3))
    }

    func testScanFlow_scannerCanBeDismissed() {
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(ScannerScreen.cancelButton(in: app).waitForExistence(timeout: 3))
        ScannerScreen.cancelButton(in: app).tap()

        XCTAssert(AddExpenseScreen.titleField(in: app).waitForExistence(timeout: 3))
    }
}
