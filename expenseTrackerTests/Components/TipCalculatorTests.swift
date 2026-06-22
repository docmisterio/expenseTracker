import Testing
import Foundation
@testable import expenseTracker

@Suite("Tip Calculator")
struct TipCalculatorTests {

    // MARK: - Standard percentages

    @Test("10% on $20.00 gives $22.00")
    func tenPercent() {
        #expect(tipTotal(base: Decimal(20), percent: 10) == "22.00")
    }

    @Test("15% on $20.00 gives $23.00")
    func fifteenPercent() {
        #expect(tipTotal(base: Decimal(20), percent: 15) == "23.00")
    }

    @Test("18% on $50.00 gives $59.00")
    func eighteenPercent() {
        #expect(tipTotal(base: Decimal(50), percent: 18) == "59.00")
    }

    @Test("20% on $50.00 gives $60.00")
    func twentyPercent() {
        #expect(tipTotal(base: Decimal(50), percent: 20) == "60.00")
    }

    @Test("25% on $100.00 gives $125.00")
    func twentyFivePercent() {
        #expect(tipTotal(base: Decimal(100), percent: 25) == "125.00")
    }

    // MARK: - Fractional cent rounding

    @Test("18% on $33.33 rounds correctly to $39.33")
    func eighteenPercentFractional() {
        // 33.33 * 1.18 = 39.3294 → rounds to 39.33
        #expect(tipTotal(base: Decimal(string: "33.33")!, percent: 18) == "39.33")
    }

    @Test("15% on $33.33 rounds correctly to $38.33")
    func fifteenPercentFractional() {
        // 33.33 * 1.15 = 38.3295 → rounds to 38.33
        #expect(tipTotal(base: Decimal(string: "33.33")!, percent: 15) == "38.33")
    }

    // MARK: - Output format

    @Test("Result always has two decimal places")
    func alwaysTwoDecimalPlaces() {
        // 20 * 1.20 = 24 — must produce "24.00", not "24"
        let result = tipTotal(base: Decimal(20), percent: 20)
        #expect(result == "24.00")
    }

    @Test("15% on $1.00 gives $1.15")
    func smallAmount() {
        #expect(tipTotal(base: Decimal(1), percent: 15) == "1.15")
    }
}
