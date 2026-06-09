# 📱 Expense Tracker

> If you're here from LinkedIn — welcome! This is a portfolio project built to demonstrate modern iOS engineering end-to-end. Dig around, the code is meant to be read.

---

## 🗺 What it does

Scan a receipt with your camera. The app reads it, extracts what you bought and what you paid, suggests a category, and saves it — in a few seconds, no typing required. Expenses can also be logged manually and are visualized by category and over time using Swift Charts.

---

## ⚙️ How the pipeline works

```
📷 Camera  →  👁 Vision OCR  →  🤖 Claude AI  →  💾 SwiftData
```

| Stage | File | What it does |
|---|---|---|
| **Camera** | `CameraRepresentable` | Custom `AVFoundation` session — continuous autofocus restricted to near objects so it locks onto the receipt rather than the wall behind it. `AVCapturePhotoOutput` delivers a full-resolution photo on tap. |
| **OCR** | `VisionOCRService` | `actor` wrapping `VNRecognizeTextRequest`. Observations are sorted by bounding box and grouped into rows so "Total" (flush left) and "$29.88" (flush right) land on the same line of text rather than splitting across two. |
| **Extraction** | `ReceiptExtractor` | Sends raw OCR text to `claude-haiku-4-5` with a structured prompt. Claude knows "Mastercard 1521" is a payment confirmation, not a line item, and picks the grand total over a subtotal. Returns JSON → `ReceiptData`. ~$0.001 per scan. |
| **Categorization** | `ExpenseCategorizer` | A second Haiku call maps the receipt to one of the user's categories. Both AI calls use prompt caching — the system prompt is billed once per session. |
| **Persistence** | `ExpenseStore` | `@MainActor` SwiftData wrapper. `PersistentIdentifier` is used at every actor boundary — `@Model` objects never cross isolation contexts. |

---

## 🧵 Concurrency model

Built with `SWIFT_STRICT_CONCURRENCY = complete` from day one.

- `VisionOCRService`, `ReceiptExtractor`, and `ExpenseCategorizer` are **`actor`s** — async work stays off the main thread
- All ViewModels are **`@Observable @MainActor`** — UI mutations are compile-checked to the main actor
- `ReceiptData` is a **`Sendable` value type** — safe to pass across isolation boundaries without copying
- SwiftData models never cross actor boundaries — only their **`PersistentIdentifier`s** do

---

## 🧪 Testing

Testing is treated as a first-class concern, not an afterthought. The suite covers both pure logic and full end-to-end user flows.

### Unit Tests — Swift Testing framework

> **Target:** `expenseTrackerTests`

The unit tests are built around the Swift Testing framework (`@Suite`, `@Test`, `#expect`, `#require`) rather than XCTest. The primary subject is `ReceiptParser` — a pure `struct` with zero framework dependencies, which makes it fast, deterministic, and straightforward to test in isolation.

**What's covered:**

- ✅ Happy path — valid receipt text with merchant, date, total, and line items
- ✅ Malformed input — empty strings, numbers-only text, no recognisable total line
- ✅ Amount parsing edge cases — European decimal commas (`1,50`), thousands separators (`1.500`), currency symbols (`£`, `€`, `¥`)
- ✅ Split-label receipts — where Vision emits a total keyword and its value as separate OCR observations, requiring the parser's next-line lookahead
- ✅ Store operations — `addExpense`, `deleteExpense`, and fetch all verified against a real in-memory `ModelContainer` (no mocks that could diverge from the actual SwiftData behaviour)

---

### UI Tests — XCUITest

> **Target:** `expenseTrackerUITests`

The UI tests exercise complete user flows against the live running app. Two architectural decisions make them reliable and fast:

**🎭 Mock injection via launch arguments**

The camera is never involved in a UI test. Instead, a `SyntheticReceiptProvider` is injected at launch via `--use-mock-image-provider`. It draws a known receipt programmatically using `UIGraphicsImageRenderer` — no bundle dependency, no real photo, fully deterministic — and hands it straight to the OCR pipeline. The pipeline (Vision → `ReceiptParser`) runs for real; only the camera is bypassed.

A second argument, `--in-memory-store`, ensures the SwiftData store is empty at the start of every run. Tests never interfere with each other.

**📋 Screen Object Model**

Test bodies contain zero raw accessibility identifier strings. Every screen is an uninhabited `enum` with `static func` accessors:

```swift
// In a test:
ExpenseListScreen.addButton(in: app).tap()
ScannerScreen.confirmButton(in: app).tap()

// Not this:
app.buttons["ET.AddExpense.ScanReceiptButton"].tap()
```

This means renaming a UI element means updating one place — the screen object — not hunting through every test that touches it.

**Flows covered:**

- ➕ Add expense manually → appears in list with correct title and amount
- 📷 Scan receipt → confirm overlay appears → confirm → form pre-fills merchant name and amount from the synthetic receipt
- 🔄 Retake from confirm overlay → overlay dismisses, scanner stays open
- ❌ Cancel from scanner → returns to add expense form
- 🗑 Swipe to delete → expense is removed from the list
