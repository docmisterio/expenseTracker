import Foundation

/// Calls the Anthropic API to suggest an expense category from parsed receipt data.
/// Uses prompt caching on the system prompt so repeated calls within a session are fast.
actor ExpenseCategorizer {

    private let apiKey: String
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-haiku-4-5-20251001"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    /// Returns the best-matching category name from `availableCategories`, or nil on failure.
    func suggestCategory(
        for data: ReceiptData,
        availableCategories: [String]
    ) async throws -> String? {
        guard !availableCategories.isEmpty else { return nil }

        let categoryList = availableCategories.joined(separator: ", ")
        let receiptDescription = buildReceiptDescription(from: data)

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 50,
            "system": [
                [
                    "type": "text",
                    "text": """
                    You are an expense categorization assistant. Given a receipt description, \
                    respond with exactly one category name from the provided list. \
                    Reply with only the category name, nothing else.
                    Available categories: \(categoryList)
                    """,
                    "cache_control": ["type": "ephemeral"]
                ]
            ],
            "messages": [
                ["role": "user", "content": receiptDescription]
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

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            return nil
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstBlock = content.first,
              let text = firstBlock["text"] as? String else {
            return nil
        }

        let suggested = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return availableCategories.first { $0.lowercased() == suggested.lowercased() }
    }

    private func buildReceiptDescription(from data: ReceiptData) -> String {
        var parts: [String] = []
        if let merchant = data.merchantName { parts.append("Merchant: \(merchant)") }
        if let amount = data.totalAmount { parts.append("Total: $\(amount)") }
        if !data.lineItems.isEmpty {
            let items = data.lineItems.prefix(5).map { "\($0.description) $\($0.amount)" }.joined(separator: ", ")
            parts.append("Items: \(items)")
        }
        return parts.isEmpty ? data.rawText.prefix(200).description : parts.joined(separator: ". ")
    }
}
