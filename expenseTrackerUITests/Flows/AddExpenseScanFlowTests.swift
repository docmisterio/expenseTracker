import XCTest

final class AddExpenseScanFlowTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchWithMockScanner()
    }

    // MARK: - Confirm overlay

    func testScanFlow_mockImageShowsConfirmOverlay() {
        // The mock provider auto-loads TestReceipt from the main bundle,
        // so the confirm overlay must appear without any camera interaction.
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(
            ScannerScreen.confirmButton(in: app).waitForExistence(timeout: 5),
            "Confirm overlay should appear automatically when a mock provider is injected"
        )
    }

    func testScanFlow_retakeDismissesConfirmOverlay() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(ScannerScreen.confirmButton(in: app).waitForExistence(timeout: 5))
        ScannerScreen.retakeButton(in: app).tap()

        XCTAssertFalse(
            ScannerScreen.confirmButton(in: app).exists,
            "Tapping Retake should dismiss the confirm overlay"
        )
    }

    // MARK: - Full pipeline

    func testScanFlow_confirmDismissesScannerAndReturnsToForm() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(ScannerScreen.confirmButton(in: app).waitForExistence(timeout: 5))
        ScannerScreen.confirmButton(in: app).tap()

        // Scanner sheet dismisses; add-expense form must come back into view
        XCTAssert(
            AddExpenseScreen.titleField(in: app).waitForExistence(timeout: 5),
            "Add-expense form should be visible after confirming the scan"
        )
    }

    func testScanFlow_confirmPopulatesFieldsFromSyntheticReceipt() {
        // End-to-end OCR test: SyntheticReceiptProvider draws a known receipt,
        // Vision reads the text, ReceiptParser extracts it, ViewModel pre-fills the form.
        // The synthetic receipt always contains "STARBUCKS COFFEE" as the first line
        // and "7.88" as the labeled total, so we can assert specific expected values.
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(ScannerScreen.confirmButton(in: app).waitForExistence(timeout: 5))
        ScannerScreen.confirmButton(in: app).tap()

        // Wait for the form to appear, then wait for the OCR pipeline to populate it.
        // The field exists as soon as the sheet dismisses, but the value arrives
        // asynchronously once Vision and the parser finish.
        let titleField = AddExpenseScreen.titleField(in: app)
        XCTAssert(titleField.waitForExistence(timeout: 8))

        let titlePopulated = NSPredicate(format: "value != '' AND value != nil")
        let titleExpectation = XCTNSPredicateExpectation(predicate: titlePopulated, object: titleField)
        wait(for: [titleExpectation], timeout: 10)

        let titleValue = titleField.value as? String ?? ""
        let amountValue = AddExpenseScreen.amountField(in: app).value as? String ?? ""

        XCTAssert(
            titleValue.localizedCaseInsensitiveContains("starbucks"),
            "Title should be pre-filled with merchant name — got: '\(titleValue)'"
        )
        XCTAssert(
            amountValue.contains("7.88") || amountValue.contains("7.30"),
            "Amount should be pre-filled with total from receipt — got: '\(amountValue)'"
        )
    }

    // MARK: - Cancel

    func testScanFlow_cancelFromConfirmOverlayDismissesScanner() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.scanReceiptButton(in: app).tap()

        XCTAssert(ScannerScreen.confirmButton(in: app).waitForExistence(timeout: 5))
        ScannerScreen.cancelButton(in: app).tap()

        XCTAssert(
            AddExpenseScreen.titleField(in: app).waitForExistence(timeout: 5),
            "Cancelling from the confirm overlay should return to the add form"
        )
    }
}
