import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme_tokens.dart';
import 'app_icon.dart';
import 'motion_primitives.dart';

Future<void> showHowToUseModalSheet({
  required BuildContext context,
  required AppThemeTokens ui,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xA6020617),
    builder: (sheetCtx) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetCtx);
      return Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.85,
          ),
          decoration: BoxDecoration(
            color: ui.cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: ui.cardBorder, width: 1)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40000000),
                blurRadius: 24,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'कैसे इस्तेमाल करें? (मदद गाइड)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: ui.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'मंडी भाव, तुलना, तौल और गल्ला हिसाब की सरल जानकारी',
                            style: TextStyle(
                              fontSize: 11,
                              color: ui.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PressScaleBox(
                      onTap: () => Navigator.of(sheetCtx).pop(),
                      triggerHaptic: true,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: ui.softSurface,
                          shape: BoxShape.circle,
                        ),
                        child: AppIcon(
                          lucideIcon: LucideIcons.x,
                          fallbackIcon: Icons.close,
                          size: 16,
                          color: ui.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: ui.softBorder),
                const SizedBox(height: 14),
                _GuideBlock(
                  ui: ui,
                  title: '1. मंडी भाव व इकाई (Qtl / kg)',
                  titleColor: ui.accentPrice,
                  body:
                      'अपना राज्य, ज़िला, तारीख और उप-मंडी (जैसे मैनपुरी, बेवर, घिरोर, करहल या कन्नौज) चुनें। ₹ / Qtl या ₹ / kg बटन से दर बदलें (1 Qtl = 100 kg)। किसी भी फ़सल पर तौल करें → दबाकर सीधे तौल हिसाब में जाएँ।',
                ),
                const SizedBox(height: 10),
                _GuideBlock(
                  ui: ui,
                  title: '2. भाव तुलना',
                  titleColor: ui.textPrimary,
                  body:
                      'एक ही फ़सल व किस्म (जैसे धान • 1692 या आलू • New Holland) का भाव अलग-अलग ज़िलों व उप-मंडियों में एक साथ तुलना करें और भाड़ा काटकर शुद्ध हाथ में रकम देखें।',
                ),
                const SizedBox(height: 10),
                _GuideBlock(
                  ui: ui,
                  title: '3. तौल हिसाब (बोरा / बरदाना / आढ़त)',
                  titleColor: ui.textPrimary,
                  body:
                      'सकल वज़न में से बोरा संख्या × प्रति बोरा बरदाना घटाकर शुद्ध तौल निकलती है। आढ़त (%) व भाड़ा जोड़कर कुल राशि और हिसाब कॉपी करें से पर्ची कॉपी की जा सकती है।',
                ),
                const SizedBox(height: 10),
                _GuideBlock(
                  ui: ui,
                  title: '4. गल्ला हिसाब व ऑफ़लाइन मोड',
                  titleColor: ui.textPrimary,
                  body:
                      'शुरुआती गल्ला + आवक − खर्च से अनुमानित गल्ला और गिनी गई रोकड़ का अंतर तुरंत दिखता है। कम नेटवर्क होने पर ऑफ़लाइन मोड में भी सहेजा गया डेटा सुरक्षित रहता है।',
                ),
                const SizedBox(height: 10),
                _GuideBlock(
                  ui: ui,
                  title: '5. किसान हेल्पलाइन व मंडी सहायता',
                  titleColor: ui.accentPrice,
                  body:
                      'किसान कॉल सेंटर: 1800-180-1551 (निःशुल्क) • मंडी बोली समय: सुबह 7:00 – 11:30 AM व दोपहर सत्र।',
                ),
                const SizedBox(height: 16),
                PressScaleBox(
                  pressedScale: 0.98,
                  triggerHaptic: true,
                  onTap: () => Navigator.of(sheetCtx).pop(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF065F46),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'समझ गया, ऐप पर लौटें',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _GuideBlock extends StatelessWidget {
  final AppThemeTokens ui;
  final String title;
  final Color titleColor;
  final String body;

  const _GuideBlock({
    required this.ui,
    required this.title,
    required this.titleColor,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ui.softSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ui.softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: ui.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
