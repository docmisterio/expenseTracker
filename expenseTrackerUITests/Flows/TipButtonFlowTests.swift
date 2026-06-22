import XCTest

final class TipButtonFlowTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchClean()
    }

    // Tip button is absent before the user types a valid amount.
    func testTipButton_hiddenBeforeAmount() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        XCTAssertFalse(AddExpenseScreen.tipButton(in: app).exists)
    }

    // Tip button slides in once a non-zero amount is present.
    func testTipButton_appearsAfterValidAmount() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("20.00")

        XCTAssert(AddExpenseScreen.tipButton(in: app).waitForExistence(timeout: 2))
    }

    // Tapping Cancel on the tip sheet leaves the amount unchanged.
    func testTipButton_cancelDismissesWithoutChange() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("20.00")

        AddExpenseScreen.tipButton(in: app).tap()
        XCTAssert(TipPickerScreen.cancelButton(in: app).waitForExistence(timeout: 2))
        TipPickerScreen.cancelButton(in: app).tap()

        XCTAssertEqual(AddExpenseScreen.amountField(in: app).value as? String, "20.00")
    }

    // Selecting 20% on $50.00 updates the amount field to $60.00.
    func testTipButton_applies20PercentTip() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("50.00")

        AddExpenseScreen.tipButton(in: app).tap()
        XCTAssert(TipPickerScreen.percentButton(20, in: app).waitForExistence(timeout: 2))
        TipPickerScreen.percentButton(20, in: app).tap()

        XCTAssertEqual(AddExpenseScreen.amountField(in: app).value as? String, "60.00")
    }

    // Tapping the tip sheet row dismisses the sheet and returns focus to the form.
    func testTipButton_sheetDismissesAfterSelection() {
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("30.00")

        AddExpenseScreen.tipButton(in: app).tap()
        XCTAssert(TipPickerScreen.percentButton(15, in: app).waitForExistence(timeout: 2))
        TipPickerScreen.percentButton(15, in: app).tap()

        // Sheet gone — Cancel button no longer exists
        XCTAssertFalse(TipPickerScreen.cancelButton(in: app).exists)
    }

    // Editing an existing expense: tip button is present on pre-filled amount,
    // selecting a tip updates the saved amount visible in the detail view.
    func testTipButton_editExpense_addTip() {
        // Step 1: create the expense
        XCTAssert(ExpenseListScreen.addButton(in: app).waitForExistence(timeout: 5))
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.titleField(in: app).tap()
        AddExpenseScreen.titleField(in: app).typeText("Dinner")
        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("50.00")
        AddExpenseScreen.saveButton(in: app).tap()

        // Step 2: open detail
        let cell = ExpenseListScreen.expenseCell("Dinner", in: app)
        XCTAssert(cell.waitForExistence(timeout: 3))
        cell.tap()

        // Step 3: enter edit mode
        XCTAssert(ExpenseDetailScreen.editButton(in: app).waitForExistence(timeout: 3))
        ExpenseDetailScreen.editButton(in: app).tap()

        // Step 4: tip button visible because amount is pre-filled
        XCTAssert(AddExpenseScreen.tipButton(in: app).waitForExistence(timeout: 2))
        AddExpenseScreen.tipButton(in: app).tap()

        // Step 5: apply 20% → $50 → $60
        XCTAssert(TipPickerScreen.percentButton(20, in: app).waitForExistence(timeout: 2))
        TipPickerScreen.percentButton(20, in: app).tap()

        // Step 6: save and dismiss back to list
        ExpenseDetailScreen.saveButton(in: app).tap()

        // Step 7: re-open the expense and verify updated amount
        XCTAssert(ExpenseListScreen.expenseCell("Dinner", in: app).waitForExistence(timeout: 3))
        ExpenseListScreen.expenseCell("Dinner", in: app).tap()

        XCTAssert(ExpenseDetailScreen.amountLabel(in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(ExpenseDetailScreen.amountLabel(in: app).label.hasSuffix("$60.00"))
    }
}
