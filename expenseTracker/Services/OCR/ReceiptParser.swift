import Foundation

/// Pure parsing logic: raw OCR string → ReceiptData.
/// Zero UIKit, Vision, or SwiftData imports — safe to unit-test in complete isolation.
public struct ReceiptParser {

    private static let currencyPattern = #/[\$£€¥]?\s*(\d{1,6}[.,]\d{2})/#
    private static let datePatterns: [String] = [
        #"\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{2,4}"#,
        #"\d{4}[\/\-\.]\d{1,2}[\/\-\.]\d{1,2}"#,
        #"(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+\d{1,2},?\s+\d{4}"#,
    ]
    private static let totalKeywords = ["total", "amount due", "grand total", "subtotal", "balance due", "sum"]

    public init() {}

    public func parse(_ rawText: String) -> ReceiptData? {
        guard !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }

        let lines = rawText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        let merchant = extractMerchant(from: lines)
        let date = extractDate(from: rawText)
        let lineItems = extractLineItems(from: lines)
        let total = extractTotal(from: lines) ?? lineItems.map(\.amount).reduce(0, +)

        return ReceiptData(
            merchantName: merchant,
            totalAmount: total > 0 ? total : nil,
            transactionDate: date,
            lineItems: lineItems,
            rawText: rawText
        )
    }

    // MARK: - Internal extraction methods (internal for targeted unit tests)

    internal func extractMerchant(from lines: [String]) -> String? {
        // First non-empty line that isn't a pure number, date, or known header
        let skipPatterns: [String] = ["receipt", "invoice", "order", "transaction", "tel:", "phone:"]
        for line in lines.prefix(5) {
            let lower = line.lowercased()
            let isSkip = skipPatterns.contains(where: { lower.contains($0) })
            let isPureNumber = line.allSatisfy { $0.isNumber || $0 == "." || $0 == "-" }
            let hasLetters = line.contains(where: { $0.isLetter })
            if !isSkip && !isPureNumber && hasLetters && line.count >= 3 {
                return line
            }
        }
        return nil
    }

    internal func extractAmount(from token: String) -> Decimal? {
        let cleaned = token
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: "£", with: "")
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: "¥", with: "")
            .replacingOccurrences(of: " ", with: "")
            .trimmingCharacters(in: .whitespaces)

        // Handle comma-as-thousands or comma-as-decimal
        let normalized: String
        let commaCount = cleaned.filter { $0 == "," }.count
        let dotCount = cleaned.filter { $0 == "." }.count

        if commaCount == 1 && dotCount == 0 {
            // Could be "1,50" (European decimal) or "1,500" (thousands)
            if let commaIndex = cleaned.firstIndex(of: ",") {
                let afterComma = cleaned[cleaned.index(after: commaIndex)...]
                normalized = afterComma.count == 2
                    ? cleaned.replacingOccurrences(of: ",", with: ".")
                    : cleaned.replacingOccurrences(of: ",", with: "")
            } else {
                normalized = cleaned
            }
        } else {
            normalized = cleaned.replacingOccurrences(of: ",", with: "")
        }

        return Decimal(string: normalized)
    }

    internal func extractDate(from text: String) -> Date? {
        let formatters: [DateFormatter] = [
            makeDateFormatter("MM/dd/yyyy"),
            makeDateFormatter("MM-dd-yyyy"),
            makeDateFormatter("dd/MM/yyyy"),
            makeDateFormatter("yyyy-MM-dd"),
            makeDateFormatter("MMM d, yyyy"),
            makeDateFormatter("MMMM d, yyyy"),
            makeDateFormatter("MM/dd/yy"),
        ]

        for pattern in Self.datePatterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range),
               let swiftRange = Range(match.range, in: text) {
                let candidate = String(text[swiftRange])
                for formatter in formatters {
                    if let date = formatter.date(from: candidate) {
                        return date
                    }
                }
            }
        }
        return nil
    }

    // MARK: - Private helpers

    private func extractTotal(from lines: [String]) -> Decimal? {
        // Primary: find a line with a total keyword and extract its amount.
        // Vision OCR sometimes emits a label ("Total") and its value ("7.88")
        // as separate observations when they are separated by wide whitespace,
        // so we also check the line immediately following the keyword line.
        for (reverseOffset, line) in lines.reversed().enumerated() {
            let lower = line.lowercased()
            guard Self.totalKeywords.contains(where: { lower.contains($0) }) else { continue }
            if let amount = extractAmountFromLine(line) { return amount }
            let forwardIndex = lines.count - 1 - reverseOffset
            if forwardIndex + 1 < lines.count,
               let amount = extractAmountFromLine(lines[forwardIndex + 1]) {
                return amount
            }
        }
        // Fallback: largest value whose token contains a decimal separator.
        // This prevents whole numbers like street addresses ("123") from winning.
        return lines
            .flatMap { $0.components(separatedBy: .whitespaces) }
            .filter { $0.contains(".") || $0.contains(",") }
            .compactMap { extractAmount(from: $0) }
            .max()
    }

    private func extractAmountFromLine(_ line: String) -> Decimal? {
        let tokens = line.components(separatedBy: .whitespaces)
        return tokens.compactMap { extractAmount(from: $0) }.first
    }

    private func extractLineItems(from lines: [String]) -> [ReceiptData.LineItem] {
        // A line item has both text and an amount, e.g. "Americano   4.50"
        var items: [ReceiptData.LineItem] = []
        let totalKeywordsSet = Set(Self.totalKeywords)

        for line in lines {
            let lower = line.lowercased()
            // Skip lines that are totals, dates, or very short
            guard line.count > 4,
                  !totalKeywordsSet.contains(where: { lower.contains($0) }),
                  extractDate(from: line) == nil
            else { continue }

            let tokens = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            guard tokens.count >= 2,
                  let amount = extractAmount(from: tokens.last ?? ""),
                  amount > 0 && amount < 10_000
            else { continue }

            let description = tokens.dropLast().joined(separator: " ")
            guard description.contains(where: { $0.isLetter }) else { continue }

            items.append(ReceiptData.LineItem(description: description, amount: amount))
        }
        return items
    }

    private func makeDateFormatter(_ format: String) -> DateFormatter {
        let f = DateFormatter()
        f.dateFormat = format
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }
}
