import XCTest

final class AddExpenseManualFlowTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchClean()
    }

    func testAddExpenseManual_appearsInList() {
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.titleField(in: app).tap()
        AddExpenseScreen.titleField(in: app).typeText("Coffee")

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("4.50")

        AddExpenseScreen.saveButton(in: app).tap()

        XCTAssert(ExpenseListScreen.expenseCell("Coffee", in: app).waitForExistence(timeout: 3))
    }

    func testAddExpenseManual_cancelDoesNotSave() {
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.titleField(in: app).tap()
        AddExpenseScreen.titleField(in: app).typeText("Phantom Expense")

        AddExpenseScreen.cancelButton(in: app).tap()

        XCTAssertFalse(ExpenseListScreen.expenseCell("Phantom Expense", in: app).exists)
    }

    func testAddExpenseManual_saveDisabledWithoutTitle() {
        ExpenseListScreen.addButton(in: app).tap()

        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("10.00")

        XCTAssertFalse(AddExpenseScreen.saveButton(in: app).isEnabled)
    }
}
