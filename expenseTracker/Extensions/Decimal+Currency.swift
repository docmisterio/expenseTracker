import Foundation

extension Decimal {
    func currencyString(code: String = "USD") -> String {
        formatted(.currency(code: code))
    }
}
