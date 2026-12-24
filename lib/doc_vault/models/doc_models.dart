import 'dart:convert';

enum DocCategory {
  all('All'),
  aadhaar('Aadhaar Card'),
  pan('PAN Card'),
  dl('Driving License'),
  rc('Vehicle RC'),
  insurance('Insurance Policy'),
  bill('Bill / Invoice'),
  other('Other Document');

  const DocCategory(this.label);
  final String label;

  static DocCategory fromString(String val) {
    return DocCategory.values.firstWhere(
      (e) => e.name == val || e.label == val,
      orElse: () => DocCategory.other,
    );
  }
}

class OcrExtractionResult {
  final String? extractedDate;
  final double? extractedAmount;
  final String? extractedSerial;
  final String? storeName;
  final String rawText;

  const OcrExtractionResult({
    this.extractedDate,
    this.extractedAmount,
    this.extractedSerial,
    this.storeName,
    required this.rawText,
  });
}

class DocumentItem {
  final String id;
  final String title;
  final DocCategory category;
  final String docNumber;
  final String? issueDate;
  final String? expiryDate;
  final String? dataUrlOrPath;
  final String? notes;
  final bool isFavorite;
  final String? extractedOcrText;
  final String createdAt;

  const DocumentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.docNumber,
    this.issueDate,
    this.expiryDate,
    this.dataUrlOrPath,
    this.notes,
    this.isFavorite = false,
    this.extractedOcrText,
    required this.createdAt,
  });

  DocumentItem copyWith({
    String? id,
    String? title,
    DocCategory? category,
    String? docNumber,
    String? issueDate,
    String? expiryDate,
    String? dataUrlOrPath,
    String? notes,
    bool? isFavorite,
    String? extractedOcrText,
    String? createdAt,
  }) {
    return DocumentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      docNumber: docNumber ?? this.docNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      dataUrlOrPath: dataUrlOrPath ?? this.dataUrlOrPath,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      extractedOcrText: extractedOcrText ?? this.extractedOcrText,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'docNumber': docNumber,
      'issueDate': issueDate,
      'expiryDate': expiryDate,
      'dataUrlOrPath': dataUrlOrPath,
      'notes': notes,
      'isFavorite': isFavorite,
      'extractedOcrText': extractedOcrText,
      'createdAt': createdAt,
    };
  }

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Document').toString(),
      category: DocCategory.fromString((json['category'] ?? 'other').toString()),
      docNumber: (json['docNumber'] ?? '').toString(),
      issueDate: json['issueDate']?.toString(),
      expiryDate: json['expiryDate']?.toString(),
      dataUrlOrPath: json['dataUrlOrPath']?.toString(),
      notes: json['notes']?.toString(),
      isFavorite: json['isFavorite'] == true,
      extractedOcrText: json['extractedOcrText']?.toString(),
      createdAt: (json['createdAt'] ?? DateTime.now().toString()).toString(),
    );
  }
}
