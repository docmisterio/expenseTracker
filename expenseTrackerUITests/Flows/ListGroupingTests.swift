import XCTest

final class ListGroupingTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchClean()
    }

    func testTodaySectionAppearsAfterAddingExpense() {
        ExpenseListScreen.addButton(in: app).tap()
        AddExpenseScreen.titleField(in: app).tap()
        AddExpenseScreen.titleField(in: app).typeText("Today's Coffee")
        AddExpenseScreen.amountField(in: app).tap()
        AddExpenseScreen.amountField(in: app).typeText("3.00")
        AddExpenseScreen.saveButton(in: app).tap()

        XCTAssert(ExpenseListScreen.sectionHeader("Today", in: app).waitForExistence(timeout: 3))
    }
}
