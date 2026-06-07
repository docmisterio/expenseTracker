import Foundation

/// Uses Claude to extract structured receipt data from raw OCR text.
/// Dramatically more robust than rule-based parsing: handles arbitrary receipt
/// layouts, multi-line item descriptions, varied total labelling, and
/// international date/currency formats.
actor ReceiptExtractor {

    private let apiKey: String
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-haiku-4-5-20251001"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    /// Returns structured `ReceiptData` from raw OCR text, or `nil` if extraction fails.
    func extract(from rawText: String) async throws -> ReceiptData? {
        let body: [String: Any] = [
            "model": model,
            "max_tokens": 1024,
            "system": [
                [
                    "type": "text",
                    "text": Self.systemPrompt,
                    "cache_control": ["type": "ephemeral"]
                ]
            ],
            "messages": [
                ["role": "user", "content": "Receipt OCR text:\n\n\(rawText)"]
            ]
        ]

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("prompt-caching-2024-07-31", forHTTPHeaderField: "anthropic-beta")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            return nil
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            return nil
        }

        return parseResponse(text, rawText: rawText)
    }

    // MARK: - Response parsing

    private func parseResponse(_ text: String, rawText: String) -> ReceiptData? {
        // Claude may wrap output in ```json ... ``` — locate the outermost { }.
        guard let startIdx = text.firstIndex(of: "{"),
              let endIdx = text.lastIndex(of: "}") else { return nil }

        let jsonSlice = String(text[startIdx...endIdx])

        guard let jsonData = jsonSlice.data(using: .utf8),
              let parsed = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            return nil
        }

        let merchantName = parsed["merchantName"] as? String

        let totalAmount: Decimal? = {
            switch parsed["totalAmount"] {
            case let d as Double: return Decimal(d)
            case let i as Int:    return Decimal(i)
            default:              return nil
            }
        }()

        let transactionDate: Date? = {
            guard let s = parsed["transactionDate"] as? String else { return nil }
            let f = DateFormatter()
            f.locale = Locale(identifier: "en_US_POSIX")
            f.dateFormat = "yyyy-MM-dd"
            return f.date(from: s)
        }()

        let lineItems: [ReceiptData.LineItem] = {
            guard let items = parsed["lineItems"] as? [[String: Any]] else { return [] }
            return items.compactMap { item -> ReceiptData.LineItem? in
                guard let desc = item["description"] as? String, !desc.isEmpty else { return nil }
                let amount: Decimal
                switch item["amount"] {
                case let d as Double: amount = Decimal(d)
                case let i as Int:    amount = Decimal(i)
                default:              return nil
                }
                return ReceiptData.LineItem(description: desc, amount: amount)
            }
        }()

        guard merchantName != nil || totalAmount != nil else { return nil }

        return ReceiptData(
            merchantName: merchantName,
            totalAmount: totalAmount,
            transactionDate: transactionDate,
            lineItems: lineItems,
            rawText: rawText
        )
    }

    // MARK: - Prompt

    private static let systemPrompt = """
    You are a receipt data extraction assistant. Extract structured information \
    from receipt OCR text and respond with ONLY a JSON object — no markdown, no explanation.

    Required format:
    {
      "merchantName": "Business Name",
      "totalAmount": 29.88,
      "transactionDate": "2026-06-02",
      "lineItems": [
        {"description": "Item name", "amount": 5.00}
      ]
    }

    Extraction rules:

    merchantName
    - The trading name of the business (e.g. "'ssippi", "Starbucks Coffee").
    - Not the address, phone number, website, or tagline.
    - Use null if genuinely unclear.

    totalAmount
    - The final amount actually charged after all taxes and any included tip/gratuity.
    - Prefer lines labelled: Total, Grand Total, Amount Due, Balance Due, Charged, Your Total.
    - Do NOT use Subtotal, Sub-total, or any before-tax figure.
    - If there is a tip line and the grand total includes it, use that grand total.
    - Use null if not found.

    transactionDate
    - ISO 8601 format YYYY-MM-DD only.
    - Use null if not found.

    lineItems
    - Include only purchased goods or services with an associated price.
    - Combine multi-line item descriptions into a single entry.
    - EXCLUDE: tax lines (Sales Tax, GST, VAT, HST, etc.), subtotals, tips shown \
    separately, service charges, payment method lines (Visa, Mastercard, Debit, Cash), \
    authorization codes, receipt/ticket/order numbers, server/table/order type labels, \
    loyalty points, and any line without a meaningful item description.
    - Amounts are positive numbers without currency symbols.

    Use null for any field that cannot be confidently determined. \
    Respond with only the JSON object.
    """
}
