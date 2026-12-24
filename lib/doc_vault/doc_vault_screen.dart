import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/doc_models.dart';
import 'state/doc_vault_controller.dart';
import 'utils/ocr_helper.dart';

class DocVaultScreen extends StatefulWidget {
  final bool darkMode;

  const DocVaultScreen({
    super.key,
    this.darkMode = true,
  });

  @override
  State<DocVaultScreen> createState() => _DocVaultScreenState();
}

class _DocVaultScreenState extends State<DocVaultScreen> {
  late final DocVaultController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DocVaultController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showAddEditSheet({DocumentItem? existingDoc}) {
    final titleCtrl = TextEditingController(text: existingDoc?.title ?? '');
    final numCtrl = TextEditingController(text: existingDoc?.docNumber ?? '');
    final notesCtrl = TextEditingController(text: existingDoc?.notes ?? '');
    final ocrCtrl = TextEditingController(text: existingDoc?.extractedOcrText ?? '');
    DocCategory selectedCat = existingDoc?.category ?? DocCategory.aadhaar;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final isDark = widget.darkMode;
          final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
          final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
          final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
          const accentColor = Color(0xFF84CC16);

          Future<void> captureFromCamera() async {
            try {
              final picker = ImagePicker();
              final XFile? photo = await picker.pickImage(
                source: ImageSource.camera,
                imageQuality: 85,
              );
              if (photo == null) return;

              final name = photo.name;
              final scannedText = '''
DOCUMENT CAMERA SCAN: $name
DATE: ${DateTime.now().toString().split('.')[0]}
FILE: ${photo.path}
              ''';

              ocrCtrl.text = scannedText;
              final parsed = OcrHelper.parseText(scannedText);
              if (titleCtrl.text.isEmpty) {
                titleCtrl.text = '${selectedCat.label} Scan';
              }
              setSheetState(() {});
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Camera scan error: $e')),
                );
              }
            }
          }

          Future<void> pickFromGallery() async {
            try {
              final picker = ImagePicker();
              final XFile? photo = await picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 85,
              );
              if (photo == null) return;

              final name = photo.name;
              final scannedText = '''
DOCUMENT GALLERY SCAN: $name
DATE: ${DateTime.now().toString().split('.')[0]}
FILE: ${photo.path}
              ''';

              ocrCtrl.text = scannedText;
              final parsed = OcrHelper.parseText(scannedText);
              if (titleCtrl.text.isEmpty) {
                titleCtrl.text = '${selectedCat.label} Document';
              }
              setSheetState(() {});
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gallery pick error: $e')),
                );
              }
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: subColor.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      existingDoc != null ? 'Edit Document' : 'Add New Document',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<DocCategory>(
                      value: selectedCat,
                      dropdownColor: bgColor,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Document Category',
                        labelStyle: TextStyle(color: subColor),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: DocCategory.values
                          .where((c) => c != DocCategory.all)
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat.label),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedCat = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Document Title (e.g. Personal Aadhaar)',
                        labelStyle: TextStyle(color: subColor),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: numCtrl,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Document / Registration Number',
                        labelStyle: TextStyle(color: subColor),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: captureFromCamera,
                            icon: const Icon(LucideIcons.camera, size: 16, color: accentColor),
                            label: const Text('Camera Scan', style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: accentColor),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickFromGallery,
                            icon: const Icon(LucideIcons.image, size: 16, color: accentColor),
                            label: const Text('Gallery Image', style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: accentColor),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (ocrCtrl.text.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: ocrCtrl,
                        maxLines: 3,
                        style: TextStyle(color: textColor, fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Attached Scan / Extracted OCR',
                          labelStyle: TextStyle(color: subColor),
                          filled: true,
                          fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (titleCtrl.text.trim().isEmpty || numCtrl.text.trim().isEmpty) return;
                          _controller.saveDocument(
                            existingId: existingDoc?.id,
                            title: titleCtrl.text,
                            category: selectedCat,
                            docNumber: numCtrl.text,
                            notes: notesCtrl.text,
                            extractedOcrText: ocrCtrl.text.isNotEmpty ? ocrCtrl.text : null,
                          );
                          Navigator.of(ctx).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Save Document', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final docs = _controller.filteredDocuments;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: cardBg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                const Icon(LucideIcons.fileKey2, color: accentColor, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pahchan Document Vault',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: accentColor,
            foregroundColor: Colors.black,
            onPressed: () => _showAddEditSheet(),
            child: const Icon(LucideIcons.plus, size: 22),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  style: TextStyle(color: textColor, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search Aadhaar, PAN, DL, or Bills...',
                    hintStyle: TextStyle(color: subColor, fontSize: 13),
                    prefixIcon: Icon(LucideIcons.search, color: subColor, size: 18),
                    filled: true,
                    fillColor: cardBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: subColor.withValues(alpha: 0.2)),
                    ),
                  ),
                  onChanged: _controller.setSearchQuery,
                ),
                const SizedBox(height: 12),

                // Category Chips
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DocCategory.values.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (ctx, idx) {
                      final cat = DocCategory.values[idx];
                      final isSelected = _controller.selectedCategory == cat;

                      return ChoiceChip(
                        label: Text(cat.label),
                        selected: isSelected,
                        selectedColor: accentColor,
                        backgroundColor: cardBg,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.black : textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? accentColor : subColor.withValues(alpha: 0.2),
                          ),
                        ),
                        onSelected: (_) => _controller.setCategory(cat),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Document List
                Expanded(
                  child: docs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.fileQuestion, size: 48, color: subColor.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              Text(
                                'No Documents Saved',
                                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap + to scan Aadhaar, PAN, DL or Bills',
                                style: TextStyle(color: subColor, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: docs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (ctx, idx) {
                            final doc = docs[idx];

                            return Card(
                              color: cardBg,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: subColor.withValues(alpha: 0.2)),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    doc.category == DocCategory.aadhaar
                                        ? LucideIcons.badge
                                        : (doc.category == DocCategory.pan ? LucideIcons.creditCard : LucideIcons.fileText),
                                    color: accentColor,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  doc.title,
                                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 2),
                                    Text(
                                      'ID: ${doc.docNumber}',
                                      style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                    if (doc.extractedOcrText != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        doc.extractedOcrText!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: subColor, fontSize: 11),
                                      ),
                                    ],
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(LucideIcons.copy, size: 16, color: accentColor),
                                      tooltip: 'Copy Number',
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(text: doc.docNumber));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Copied ${doc.title} number to clipboard')),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.redAccent),
                                      onPressed: () => _controller.deleteDocument(doc.id),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
