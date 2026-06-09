# Expense Tracker — iOS Portfolio App

If you're here from LinkedIn, welcome! This is a personal portfolio project I built to demonstrate modern iOS engineering across the full stack — from camera hardware to an AI backend. Feel free to browse the code; everything is organized to be readable.

---

## What the app does

Expense Tracker lets you log expenses manually or by pointing your camera at a receipt. It reads the receipt, figures out what you bought and how much you spent, suggests a category, and saves it — all in a few seconds.

---

## How the code works

The app is built around a pipeline. Each stage has one job and hands off to the next:

```
Camera  →  Vision OCR  →  Claude AI  →  SwiftData
```

**Camera (`CameraRepresentable` / `ReceiptCameraViewController`)**
A custom `AVFoundation` camera session configured for close-up document scanning — continuous autofocus restricted to near objects, continuous auto-exposure, and tap-to-focus. When the user taps the shutter button, `AVCapturePhotoOutput` delivers a full-resolution `UIImage`.

**Vision OCR (`VisionOCRService`)**
An `actor` that wraps Apple's `VNRecognizeTextRequest`. It processes the captured image and returns a raw string of everything printed on the receipt. A key detail here is how the observations are reassembled: Vision returns each block of text with a bounding box, so the service groups blocks that share the same vertical position into rows and joins them left-to-right. This is what allows "Total" (flush left) and "$29.88" (flush right) to end up on the same line of text rather than split across two separate lines.

**Receipt Parser (`ReceiptParser`)**
A pure `struct` with zero framework dependencies — it exists as a fast, offline fallback and is the primary target for unit tests. It uses pattern matching to extract a merchant name, transaction date, total amount, and line items from the OCR string.

**Claude AI (`ReceiptExtractor`)**
When an API key is present, the raw OCR text is sent to `claude-haiku-4-5` with a structured prompt. Claude understands receipt layouts the way a human would — it knows "Mastercard 1521 (Contactless)" is a payment confirmation and not a purchased item, it picks the true grand total over a subtotal, and it reassembles multi-line item descriptions. The result comes back as JSON and maps directly into the app's data model. The system prompt is prompt-cached so repeated scans in a session are faster and cost roughly $0.001 per receipt.

**Auto-categorization (`ExpenseCategorizer`)**
A second Claude call (also `claude-haiku-4-5`) takes the extracted receipt data and the user's category list, and returns the best matching category name. This also uses prompt caching on the category list.

**Persistence (`ExpenseStore` / SwiftData)**
A `@MainActor` class that wraps a SwiftData `ModelContext`. The app uses `PersistentIdentifier` to pass references across actor boundaries rather than passing `@Model` objects directly — a requirement of Swift 6 strict concurrency.

**Views**
Built entirely in SwiftUI with the `@Observable` macro (iOS 18). The summary screen uses Swift Charts to visualize spending by category and over time.

---

## Concurrency model

The project runs with `SWIFT_STRICT_CONCURRENCY = complete`. The rules are straightforward:

- `VisionOCRService` and `ExpenseCategorizer` and `ReceiptExtractor` are `actor`s — they own their state and their async work happens off the main thread
- All ViewModels are `@Observable @MainActor` — UI mutations are compile-checked to the main actor
- `ReceiptData` is a `Sendable` value type, safe to pass across isolation boundaries
- SwiftData models (`Expense`, `Category`) never cross actor boundaries — only their `PersistentIdentifier`s do

---

## Test suite

**Unit tests (`expenseTrackerTests`) — Swift Testing**

The unit tests focus on logic that can be verified without a device or network. The primary target is `ReceiptParser`, which is a pure struct with no framework dependencies, making it fast and deterministic to test:

- Valid receipts with total keywords, line items, and dates
- Malformed or incomplete input (empty strings, numbers-only, no total line)
- Edge cases in amount parsing — European decimal commas, thousands separators, currency symbols
- The split-label case where Vision emits a total keyword and its value as separate observations

The `ExpenseStore` tests use an in-memory `ModelContainer` so each test gets a clean slate with no disk I/O.

**UI tests (`expenseTrackerUITests`) — XCUITest**

The UI tests cover full user flows against the running app. A mock image provider is injected at launch via a command-line argument (`--use-mock-image-provider`) so the camera is never needed — the scanner sheet receives a programmatically drawn synthetic receipt and processes it through the real OCR and parsing pipeline. A second argument (`--in-memory-store`) ensures the SwiftData store is empty at the start of every test run.

The screen objects follow the Page Object pattern: each screen is an uninhabited `enum` with `static func` accessors that return `XCUIElement` by accessibility identifier. Test bodies never contain raw identifier strings.

Flows covered:
- Add expense manually → verify it appears in the list
- Scan receipt → confirm overlay appears → confirm → form pre-fills with merchant name and amount
- Retake from confirm overlay → confirm overlay dismisses
- Cancel from scanner → returns to add form
- Swipe to delete an expense → verify it is removed from the list
