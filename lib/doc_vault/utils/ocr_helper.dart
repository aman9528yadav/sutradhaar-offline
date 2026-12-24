import '../models/doc_models.dart';

class OcrHelper {
  /// On-device text analysis & regex parser for scanned receipts, Aadhaar, PAN, and bills
  static OcrExtractionResult parseText(String rawText) {
    if (rawText.trim().isEmpty) {
      return const OcrExtractionResult(rawText: '');
    }

    String? extractedDate;
    double? extractedAmount;
    String? extractedSerial;
    String? storeName;

    // 1. Extract Date
    final dateReg = RegExp(
      r'(\d{2}[\/\.-]\d{2}[\/\.-]\d{4}|\d{4}[\/\.-]\d{2}[\/\.-]\d{2})',
    );
    final dateMatch = dateReg.firstMatch(rawText);
    if (dateMatch != null) {
      extractedDate = dateMatch.group(1);
    }

    // 2. Extract Total Amount
    final amountReg = RegExp(
      r'(?:total|amount|grand total|net amount|paid|rs\.?|₹)\s*[:=]?\s*([0-9,]+\.?[0-9]*)',
      caseSensitive: false,
    );
    final amountMatch = amountReg.firstMatch(rawText);
    if (amountMatch != null) {
      final rawVal = amountMatch.group(1)?.replaceAll(',', '');
      if (rawVal != null) {
        extractedAmount = double.tryParse(rawVal);
      }
    }

    // 3. Extract Serial / Document Number
    final panReg = RegExp(r'[A-Z]{5}[0-9]{4}[A-Z]{1}');
    final aadhaarReg = RegExp(r'\d{4}\s?\d{4}\s?\d{4}');
    final serialReg = RegExp(r'(?:s/n|sn|serial|bill no|invoice no|policy no)\s*[:=]?\s*([a-z0-9\-]+)', caseSensitive: false);

    if (panReg.hasMatch(rawText)) {
      extractedSerial = panReg.firstMatch(rawText)?.group(0);
    } else if (aadhaarReg.hasMatch(rawText)) {
      extractedSerial = aadhaarReg.firstMatch(rawText)?.group(0);
    } else if (serialReg.hasMatch(rawText)) {
      extractedSerial = serialReg.firstMatch(rawText)?.group(1);
    }

    // 4. Extract Store/Merchant Name (first non-empty line)
    final lines = rawText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    if (lines.isNotEmpty) {
      storeName = lines.first;
    }

    return OcrExtractionResult(
      extractedDate: extractedDate,
      extractedAmount: extractedAmount,
      extractedSerial: extractedSerial,
      storeName: storeName,
      rawText: rawText,
    );
  }
}
