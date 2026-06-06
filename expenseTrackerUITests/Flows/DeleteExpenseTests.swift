import XCTest

final class DeleteExpenseTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchClean()
    }

    func testSwipeToDelete_removesExpense() {
        // Add an expense first
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.titleField(in: app).tap()
        AddExpenseScreen.titleField(in: app).typeText("Deletable Item")
        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("1.00")
        AddExpenseScreen.saveButton(in: app).tap()

        let cell = ExpenseListScreen.expenseCell("Deletable Item", in: app)
        XCTAssert(cell.waitForExistence(timeout: 3))

        cell.swipeLeft()
        app.buttons["Delete"].tap()

        XCTAssertFalse(ExpenseListScreen.expenseCell("Deletable Item", in: app).exists)
    }
}
