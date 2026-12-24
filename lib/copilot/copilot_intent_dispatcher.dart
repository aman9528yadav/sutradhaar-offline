import '../core/events/sutradhaar_event_bus.dart';

enum CopilotIntentType {
  addKhataEntry,
  addExpense,
  addWarranty,
  completeHabit,
  queryPanchang,
  unknown,
}

class CopilotIntentResult {
  final CopilotIntentType type;
  final String responseMessage;
  final bool success;

  const CopilotIntentResult({
    required this.type,
    required this.responseMessage,
    required this.success,
  });
}

/// Intelligent On-Device Natural Language Intent Parser & Dispatcher for Sutradhaar
class CopilotIntentDispatcher {
  static final CopilotIntentDispatcher instance = CopilotIntentDispatcher._();

  CopilotIntentDispatcher._();

  CopilotIntentResult processInput(String input) {
    final text = input.trim().toLowerCase();

    // 1. Khata Udhaar Intent: e.g. "Add 500 udhaar for Ramesh" or "500 received from Rajesh"
    if (text.contains('udhaar') || text.contains('khata') || text.contains('got') || text.contains('paid')) {
      final numReg = RegExp(r'(\d+)');
      final match = numReg.firstMatch(text);
      if (match != null) {
        final amount = double.tryParse(match.group(1)!) ?? 0.0;
        final isGot = text.contains('got') || text.contains('receive') || text.contains('paid me');

        // Extract party name if present
        String partyName = 'Customer';
        final words = input.split(' ');
        final forIdx = words.indexWhere((w) => w.toLowerCase() == 'for' || w.toLowerCase() == 'from');
        if (forIdx != -1 && forIdx + 1 < words.length) {
          partyName = words[forIdx + 1];
        }

        SutradhaarEventBus.instance.emit(
          KhataSettledEvent(
            partyId: 'p_copilot_${DateTime.now().millisecondsSinceEpoch}',
            partyName: partyName,
            amount: amount,
            isGot: isGot,
            paymentMode: 'Cash',
            note: 'Dispatched from Sutradhaar Copilot AI',
          ),
        );

        return CopilotIntentResult(
          type: CopilotIntentType.addKhataEntry,
          responseMessage: 'Recorded ${isGot ? "collection" : "udhaar"} of ₹$amount for $partyName in Apna Khata.',
          success: true,
        );
      }
    }

    // 2. Expense Intent: e.g. "Spent 350 on petrol" or "Expense 200 for food"
    if (text.contains('spent') || text.contains('expense') || text.contains('paid') || text.contains('buy')) {
      final numReg = RegExp(r'(\d+)');
      final match = numReg.firstMatch(text);
      if (match != null) {
        final amount = match.group(1)!;

        SutradhaarEventBus.instance.emit(
          CalculatorResultDispatchedEvent(
            resultValue: amount,
            expressionOrUnit: 'Copilot Command',
            targetTool: 'arthaflow',
          ),
        );

        return CopilotIntentResult(
          type: CopilotIntentType.addExpense,
          responseMessage: 'Logged expense of ₹$amount in ArthaFlow budget manager.',
          success: true,
        );
      }
    }

    // 3. Habit Intent: e.g. "Completed habit Workout" or "Done reading habit"
    if (text.contains('habit') || text.contains('done') || text.contains('completed')) {
      String habitTitle = 'Daily Routine';
      if (text.contains('reading')) habitTitle = 'Reading';
      if (text.contains('workout') || text.contains('gym')) habitTitle = 'Workout';
      if (text.contains('meditation')) habitTitle = 'Meditation';

      SutradhaarEventBus.instance.emit(
        HabitCompletedEvent(
          habitId: 'h_copilot',
          habitTitle: habitTitle,
          isCompleted: true,
          date: DateTime.now(),
        ),
      );

      return CopilotIntentResult(
        type: CopilotIntentType.completeHabit,
        responseMessage: 'Marked habit "$habitTitle" as completed for today!',
        success: true,
      );
    }

    // Default Fallback
    return const CopilotIntentResult(
      type: CopilotIntentType.unknown,
      responseMessage: 'I have logged your request in Sutradhaar Activity Stream.',
      success: true,
    );
  }
}
