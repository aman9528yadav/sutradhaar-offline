/// Canonical 26-tool ID registry shared between `sutradhaar` and `sutradhaar-admin`.
///
/// Allows User App tool IDs (`calendar`, `mandi`, `copilot`, etc.) to resolve
/// against canonical Admin / Firestore IDs (`panchang`, `mandi_bhav`, `ai_copilot`)
/// as well as legacy keys without breaking backward compatibility.
abstract final class ToolIdAliases {
  static const Map<String, String> legacyToCanonical = {
    'calendar': 'panchang',
    'converter': 'unit_converter',
    'budget': 'budget_planner',
    'vault': 'password_vault',
    'emi': 'loan_emi',
    'discount': 'discount_calc',
    'split': 'split_bill',
    'warranty': 'warranty_tracker',
    'mandi': 'mandi_bhav',
    'qr': 'qr_studio',
    'flashlight': 'flashlight_sos',
    'datecalc': 'date_calculator',
    'history': 'calc_history',
    'habits': 'habit_tracker',
    'doc_vault': 'document_vault',
    'astrology': 'astrology_kundli',
    'copilot': 'ai_copilot',
    'membership': 'membership_hub',
  };

  static const Map<String, String> canonicalToLegacy = {
    'panchang': 'calendar',
    'unit_converter': 'converter',
    'budget_planner': 'budget',
    'password_vault': 'vault',
    'loan_emi': 'emi',
    'discount_calc': 'discount',
    'split_bill': 'split',
    'warranty_tracker': 'warranty',
    'mandi_bhav': 'mandi',
    'qr_studio': 'qr',
    'flashlight_sos': 'flashlight',
    'date_calculator': 'datecalc',
    'calc_history': 'history',
    'habit_tracker': 'habits',
    'document_vault': 'doc_vault',
    'astrology_kundli': 'astrology',
    'ai_copilot': 'copilot',
    'membership_hub': 'membership',
  };

  static String canonicalize(String rawId) {
    final normalized = rawId.trim().toLowerCase();
    return legacyToCanonical[normalized] ?? normalized;
  }

  static List<String> candidatesFor(String rawId) {
    final normalized = rawId.trim().toLowerCase();
    final canonical = canonicalize(normalized);
    final legacy = canonicalToLegacy[canonical];
    return [
      canonical,
      if (legacy != null && legacy != canonical) legacy,
      if (normalized != canonical && normalized != legacy) normalized,
    ];
  }
}
