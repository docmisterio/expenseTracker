import Testing
import Foundation
@testable import expenseTracker

@Suite("ReceiptParser")
struct ReceiptParserTests {

    let parser = ReceiptParser()

    // MARK: - Happy path

    @Test("Parses merchant name from first meaningful line")
    func merchantName() throws {
        let text = """
        STARBUCKS COFFEE
        Receipt
        Date: 06/01/2026
        Americano         4.50
        Total             4.50
        """
        let result = try #require(parser.parse(text))
        #expect(result.merchantName == "STARBUCKS COFFEE")
    }

    @Test("Parses total amount from labeled line")
    func totalAmount() throws {
        let text = """
        WHOLE FOODS
        Milk              3.99
        Eggs              5.49
        Total            9.48
        """
        let result = try #require(parser.parse(text))
        #expect(result.totalAmount == Decimal(string: "9.48"))
    }

    @Test("Parses date in MM/dd/yyyy format")
    func dateMMddyyyy() throws {
        let text = "SHOP\n06/01/2026\nTotal 10.00"
        let result = try #require(parser.parse(text))
        let components = Calendar.current.dateComponents([.year, .month, .day], from: result.transactionDate!)
        #expect(components.year == 2026)
        #expect(components.month == 6)
        #expect(components.day == 1)
    }

    @Test("Parses date in yyyy-MM-dd format")
    func dateISO() throws {
        let text = "SHOP\n2026-06-01\nTotal 10.00"
        let result = try #require(parser.parse(text))
        #expect(result.transactionDate != nil)
    }

    @Test("Parses line items from receipt body")
    func lineItems() throws {
        let text = """
        CAFE BLU
        Espresso   3.50
        Croissant  2.80
        Total      6.30
        """
        let result = try #require(parser.parse(text))
        #expect(result.lineItems.count == 2)
        #expect(result.lineItems[0].description.contains("Espresso"))
        #expect(result.lineItems[0].amount == Decimal(string: "3.50"))
    }

    @Test("Preserves rawText verbatim")
    func rawTextPreserved() throws {
        let text = "SHOP\nTotal 5.00"
        let result = try #require(parser.parse(text))
        #expect(result.rawText == text)
    }

    // MARK: - Edge cases

    @Test("Returns nil for empty string")
    func emptyString() {
        #expect(parser.parse("") == nil)
    }

    @Test("Returns nil for whitespace-only string")
    func whitespaceOnly() {
        #expect(parser.parse("   \n   ") == nil)
    }

    @Test("Handles receipt with no extractable total")
    func noTotal() throws {
        let text = "MY STORE\nSome item without price"
        let result = try #require(parser.parse(text))
        #expect(result.totalAmount == nil)
    }

    @Test("Handles European decimal comma")
    func europeanDecimal() {
        let amount = parser.extractAmount(from: "1,50")
        #expect(amount == Decimal(string: "1.50"))
    }

    @Test("Handles currency symbol prefix")
    func currencySymbol() {
        #expect(parser.extractAmount(from: "$4.50") == Decimal(string: "4.50"))
        #expect(parser.extractAmount(from: "£12.99") == Decimal(string: "12.99"))
        #expect(parser.extractAmount(from: "€8.75") == Decimal(string: "8.75"))
    }

    @Test("Skips 'receipt' as merchant name")
    func skipsReceiptKeyword() throws {
        let text = "Receipt\nSTARBUCKS\nTotal 5.00"
        let result = try #require(parser.parse(text))
        #expect(result.merchantName == "STARBUCKS")
    }

    @Test("Handles multi-word merchant name")
    func multiWordMerchant() throws {
        let text = "THE COFFEE HOUSE\nTotal 3.00"
        let result = try #require(parser.parse(text))
        #expect(result.merchantName == "THE COFFEE HOUSE")
    }

    // MARK: - Amount extraction

    @Test("extractAmount returns nil for non-numeric token")
    func extractAmountNonNumeric() {
        #expect(parser.extractAmount(from: "hello") == nil)
    }

    @Test("extractAmount handles thousands separator")
    func extractAmountThousands() {
        let amount = parser.extractAmount(from: "1,500.00")
        #expect(amount == Decimal(string: "1500.00"))
    }
}
