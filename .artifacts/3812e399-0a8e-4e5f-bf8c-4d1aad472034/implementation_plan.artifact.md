# Clean Up Transaction History & Calculator Export Titles Plan

Clean up transaction titles and subcategory displays in ArthaFlow so that calculator exports (both income and expenses) look clean, professional, and free of redundant text (e.g., preventing dual duplicate entries, redundant `Karan • Calculator: Karan = 4056.00` titles, and `Shopping • Shopping` subcategory displays).

## User Review Required

> [!IMPORTANT]
> - **Clean Transaction Titles (Expense & Income)**: When a user inputs a title (e.g. "Karan") in the calculator budget sheet for both income and expense, the transaction title will be `"Karan"` instead of `"Karan • Calculator: Karan = 4056.00"`.
> - **Deduplicated Subcategories**: If the subcategory name matches the category name (e.g. `Shopping • Shopping`), it will collapse to just `Shopping`.
> - **Preventing Dual/Duplicate Entries**: Ensure income and expense additions from the calculator do not create redundant dual entries or duplicate logs in ArthaFlow.

## Proposed Changes

### ArthaFlow UI & Formatting
#### [MODIFY] [arthaflow_screen.dart](file:///D:/sutradhaar/lib/arthaflow/arthaflow_screen.dart)
- Clean up transaction `title` calculation: parse out calculator export prefixes and extract clean user titles for both income and expense transactions.
- Clean up `subTitleStr` / `subMeta`: omit redundant duplicates where subcategory equals category name (e.g., show `Shopping` instead of `Shopping • Shopping`).

### Calculator & Sync Logic
#### [MODIFY] [calculator_controller.dart](file:///D:/sutradhaar/lib/calculator/state/calculator_controller.dart)
- Format `note` and title cleanly when exporting income or expense from calculator without self-duplication or dual entry bugs.
#### [MODIFY] [sutradhaar_global_sync_engine.dart](file:///D:/sutradhaar/lib/core/events/sutradhaar_global_sync_engine.dart)
- Ensure clean note formatting for calculator background sync events (income and expense).

## Verification Plan

### Automated Tests
- Analyze modified Dart files with `analyze_file`.
- Build debug APK using `flutter build apk --debug`.

### Manual Verification
- View transaction history in ArthaFlow for both income and expense entries to confirm clean titles, deduplicated subcategories, and absence of dual entries.
