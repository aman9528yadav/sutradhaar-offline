import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/events/sutradhaar_event_bus.dart';
import '../models/doc_models.dart';
import '../utils/ocr_helper.dart';

const String kDocVaultStorageKey = 'sutradhaar_doc_vault_v1';

class DocVaultController extends ChangeNotifier {
  List<DocumentItem> _documents = [];
  DocCategory _selectedCategory = DocCategory.all;
  String _searchQuery = '';
  bool _onlyFavorites = false;
  bool _isLoaded = false;

  List<DocumentItem> get documents => List.unmodifiable(_documents);
  DocCategory get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get onlyFavorites => _onlyFavorites;
  bool get isLoaded => _isLoaded;

  DocVaultController() {
    loadFromStorage();
  }

  Future<void> loadFromStorage() async {
    try {
      final box = Hive.isBoxOpen('notes_box')
          ? Hive.box('notes_box')
          : await Hive.openBox('notes_box');

      final raw = box.get(kDocVaultStorageKey) as String?;
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _documents = decoded
              .whereType<Map<String, dynamic>>()
              .map(DocumentItem.fromJson)
              .toList();
        }
      }
    } catch (_) {}
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final box = Hive.isBoxOpen('notes_box')
          ? Hive.box('notes_box')
          : await Hive.openBox('notes_box');

      final payload = jsonEncode(_documents.map((d) => d.toJson()).toList());
      await box.put(kDocVaultStorageKey, payload);
    } catch (_) {}
  }

  List<DocumentItem> get filteredDocuments {
    return _documents.where((doc) {
      if (_selectedCategory != DocCategory.all && doc.category != _selectedCategory) {
        return false;
      }
      if (_onlyFavorites && !doc.isFavorite) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matchTitle = doc.title.toLowerCase().contains(q);
        final matchNum = doc.docNumber.toLowerCase().contains(q);
        final matchNotes = doc.notes?.toLowerCase().contains(q) ?? false;
        if (!matchTitle && !matchNum && !matchNotes) return false;
      }
      return true;
    }).toList();
  }

  void setCategory(DocCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  void saveDocument({
    String? existingId,
    required String title,
    required DocCategory category,
    required String docNumber,
    String? issueDate,
    String? expiryDate,
    String? dataUrlOrPath,
    String? notes,
    String? extractedOcrText,
  }) {
    if (existingId != null) {
      _documents = _documents.map((doc) {
        if (doc.id == existingId) {
          return doc.copyWith(
            title: title.trim(),
            category: category,
            docNumber: docNumber.trim(),
            issueDate: issueDate,
            expiryDate: expiryDate,
            dataUrlOrPath: dataUrlOrPath,
            notes: notes?.trim(),
            extractedOcrText: extractedOcrText,
          );
        }
        return doc;
      }).toList();
    } else {
      final newItem = DocumentItem(
        id: 'doc-${DateTime.now().millisecondsSinceEpoch}',
        title: title.trim(),
        category: category,
        docNumber: docNumber.trim(),
        issueDate: issueDate,
        expiryDate: expiryDate,
        dataUrlOrPath: dataUrlOrPath,
        notes: notes?.trim(),
        extractedOcrText: extractedOcrText,
        createdAt: DateTime.now().toString(),
      );
      _documents = [newItem, ..._documents];

      // If document has extracted warranty/invoice data, auto-emit to Warranty Vault
      if (extractedOcrText != null && extractedOcrText.isNotEmpty) {
        final parsed = OcrHelper.parseText(extractedOcrText);
        if (parsed.extractedDate != null) {
          final pDate = DateTime.tryParse(parsed.extractedDate!) ?? DateTime.now();
          final eDate = pDate.add(const Duration(days: 365));
          SutradhaarEventBus.instance.emit(
            WarrantyAddedEvent(
              itemId: newItem.id,
              title: newItem.title,
              brand: parsed.storeName ?? 'Pahchan Vault Document',
              purchaseDate: pDate,
              expiryDate: eDate,
            ),
          );
        }
      }
    }

    _persist();
    notifyListeners();
  }

  void toggleFavorite(String id) {
    _documents = _documents.map((doc) {
      if (doc.id == id) {
        return doc.copyWith(isFavorite: !doc.isFavorite);
      }
      return doc;
    }).toList();
    _persist();
    notifyListeners();
  }

  void deleteDocument(String id) {
    _documents = _documents.where((doc) => doc.id != id).toList();
    _persist();
    notifyListeners();
  }
}
