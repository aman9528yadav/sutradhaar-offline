import 'dart:async';

/// Base class for all cross-module events in Sutradhaar
abstract class SutradhaarBaseEvent {
  final DateTime timestamp;
  final String sourceModule;

  SutradhaarBaseEvent({
    DateTime? timestamp,
    required this.sourceModule,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Emitted when a customer or supplier balance is settled in Apna Khata
class KhataSettledEvent extends SutradhaarBaseEvent {
  final String partyId;
  final String partyName;
  final double amount;
  final bool isGot; // true if received money, false if paid
  final String paymentMode; // 'Cash', 'UPI', 'Bank'
  final String? note;

  KhataSettledEvent({
    required this.partyId,
    required this.partyName,
    required this.amount,
    required this.isGot,
    required this.paymentMode,
    this.note,
    super.sourceModule = 'apna_khata',
  });
}

/// Emitted when a new Give/Take transaction is created in Apna Khata
class KhataTransactionCreatedEvent extends SutradhaarBaseEvent {
  final String partyId;
  final String partyName;
  final double amount;
  final bool isGot;
  final String? note;

  KhataTransactionCreatedEvent({
    required this.partyId,
    required this.partyName,
    required this.amount,
    required this.isGot,
    this.note,
    super.sourceModule = 'apna_khata',
  });
}

/// Emitted when a Mandi Galla shift is closed
class MandiGallaShiftClosedEvent extends SutradhaarBaseEvent {
  final String shiftId;
  final double totalCashCollected;
  final double totalExpenses;
  final double netShiftBalance;

  MandiGallaShiftClosedEvent({
    required this.shiftId,
    required this.totalCashCollected,
    required this.totalExpenses,
    required this.netShiftBalance,
    super.sourceModule = 'mandi',
  });
}

/// Emitted when a Mandi Weigh calculation is finalized for a farmer/trader
class MandiWeighLoggedEvent extends SutradhaarBaseEvent {
  final String commodityName;
  final double totalBags;
  final double netWeightKg;
  final double ratePerQuintal;
  final double finalPayableAmount;
  final String? partyName;

  MandiWeighLoggedEvent({
    required this.commodityName,
    required this.totalBags,
    required this.netWeightKg,
    required this.ratePerQuintal,
    required this.finalPayableAmount,
    this.partyName,
    super.sourceModule = 'mandi',
  });
}

/// Emitted when a new item is added to Warranty Vault
class WarrantyAddedEvent extends SutradhaarBaseEvent {
  final String itemId;
  final String title;
  final String? brand;
  final DateTime purchaseDate;
  final DateTime expiryDate;

  WarrantyAddedEvent({
    required this.itemId,
    required this.title,
    this.brand,
    required this.purchaseDate,
    required this.expiryDate,
    super.sourceModule = 'warranty_vault',
  });
}

/// Emitted when a QR code is scanned in QR Hub
class QrCodeScannedEvent extends SutradhaarBaseEvent {
  final String rawData;
  final String qrType; // 'upi', 'vcard', 'wifi', 'url', 'text'
  final Map<String, String>? parsedFields;

  QrCodeScannedEvent({
    required this.rawData,
    required this.qrType,
    this.parsedFields,
    super.sourceModule = 'qr_suite',
  });
}

/// Emitted when a calculator or converter result is dispatched to another tool
class CalculatorResultDispatchedEvent extends SutradhaarBaseEvent {
  final String resultValue;
  final String expressionOrUnit;
  final String targetTool; // 'arthaflow', 'khata', 'mandi', 'notes'
  final String? title;
  final String? type; // 'expense' or 'income'
  final String? categoryId;
  final String? subcategory;
  final String? accountId;

  CalculatorResultDispatchedEvent({
    required this.resultValue,
    required this.expressionOrUnit,
    required this.targetTool,
    this.title,
    this.type,
    this.categoryId,
    this.subcategory,
    this.accountId,
    super.sourceModule = 'calculator',
  });
}

/// Emitted when a daily habit is toggled / completed
class HabitCompletedEvent extends SutradhaarBaseEvent {
  final String habitId;
  final String habitTitle;
  final bool isCompleted;
  final DateTime date;

  HabitCompletedEvent({
    required this.habitId,
    required this.habitTitle,
    required this.isCompleted,
    required this.date,
    super.sourceModule = 'habit',
  });
}

/// Reactive Central Event Bus Singleton for Sutradhaar
class SutradhaarEventBus {
  static final SutradhaarEventBus instance = SutradhaarEventBus._internal();

  final StreamController<SutradhaarBaseEvent> _streamController;

  SutradhaarEventBus._internal()
      : _streamController = StreamController<SutradhaarBaseEvent>.broadcast();

  /// Returns a filtered stream of events of type [T]
  Stream<T> on<T extends SutradhaarBaseEvent>() {
    return _streamController.stream.where((event) => event is T).cast<T>();
  }

  /// Emits a new event onto the central bus
  void emit(SutradhaarBaseEvent event) {
    if (!_streamController.isClosed) {
      _streamController.add(event);
    }
  }

  /// Disposes the underlying stream controller
  void dispose() {
    _streamController.close();
  }
}
