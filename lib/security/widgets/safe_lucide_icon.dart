import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SafeLucideIcon extends StatelessWidget {
  final IconData icon;
  final IconData fallback;
  final double size;
  final Color color;

  const SafeLucideIcon({
    super.key,
    required this.icon,
    required this.fallback,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = icon.fontFamily == null ? fallback : icon;
    return Icon(
      resolved,
      size: size,
      color: color,
    );
  }
}

class AppIcons {
  const AppIcons._();

  static Widget shieldCheck(Color color, {double size = 20}) => SafeLucideIcon(
        icon: LucideIcons.shieldCheck,
        fallback: Icons.verified_user_rounded,
        size: size,
        color: color,
      );

  static Widget shieldAlert(Color color, {double size = 20}) => SafeLucideIcon(
        icon: LucideIcons.shieldAlert,
        fallback: Icons.gpp_maybe_rounded,
        size: size,
        color: color,
      );

  static Widget lock(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.lock,
        fallback: Icons.lock_rounded,
        size: size,
        color: color,
      );

  static Widget unlock(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.unlock,
        fallback: Icons.lock_open_rounded,
        size: size,
        color: color,
      );

  static Widget fingerprint(Color color, {double size = 28}) => SafeLucideIcon(
        icon: LucideIcons.fingerprint,
        fallback: Icons.fingerprint_rounded,
        size: size,
        color: color,
      );

  static Widget scanFace(Color color, {double size = 28}) => SafeLucideIcon(
        icon: LucideIcons.scanFace,
        fallback: Icons.face_rounded,
        size: size,
        color: color,
      );

  static Widget keyRound(Color color, {double size = 20}) => SafeLucideIcon(
        icon: LucideIcons.keyRound,
        fallback: Icons.pin_rounded,
        size: size,
        color: color,
      );

  static Widget backspace(Color color, {double size = 22}) => SafeLucideIcon(
        icon: LucideIcons.delete,
        fallback: Icons.backspace_outlined,
        size: size,
        color: color,
      );

  static Widget timer(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.timer,
        fallback: Icons.timer_rounded,
        size: size,
        color: color,
      );

  static Widget bellOff(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.bellOff,
        fallback: Icons.notifications_off_rounded,
        size: size,
        color: color,
      );

  static Widget eyeOff(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.eyeOff,
        fallback: Icons.visibility_off_rounded,
        size: size,
        color: color,
      );

  static Widget vibrate(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.vibrate,
        fallback: Icons.vibration_rounded,
        size: size,
        color: color,
      );

  static Widget camera(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.camera,
        fallback: Icons.camera_alt_rounded,
        size: size,
        color: color,
      );

  static Widget history(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.history,
        fallback: Icons.history_rounded,
        size: size,
        color: color,
      );

  static Widget trash(Color color, {double size = 16}) => SafeLucideIcon(
        icon: LucideIcons.trash2,
        fallback: Icons.delete_outline_rounded,
        size: size,
        color: color,
      );

  static Widget chevronRight(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.chevronRight,
        fallback: Icons.chevron_right_rounded,
        size: size,
        color: color,
      );

  static Widget check(Color color, {double size = 16}) => SafeLucideIcon(
        icon: LucideIcons.check,
        fallback: Icons.check_rounded,
        size: size,
        color: color,
      );

  static Widget close(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.x,
        fallback: Icons.close_rounded,
        size: size,
        color: color,
      );

  static Widget warning(Color color, {double size = 18}) => SafeLucideIcon(
        icon: LucideIcons.alertTriangle,
        fallback: Icons.warning_amber_rounded,
        size: size,
        color: color,
      );

  static Widget languages(Color color, {double size = 16}) => SafeLucideIcon(
        icon: LucideIcons.languages,
        fallback: Icons.translate_rounded,
        size: size,
        color: color,
      );

  static Widget sectionIcon(
    GuardedSectionIdFallbackType type,
    Color color, {
    double size = 18,
  }) {
    switch (type) {
      case GuardedSectionIdFallbackType.membership:
        return SafeLucideIcon(
          icon: LucideIcons.crown,
          fallback: Icons.workspace_premium_rounded,
          size: size,
          color: color,
        );
      case GuardedSectionIdFallbackType.parivaarVault:
        return SafeLucideIcon(
          icon: LucideIcons.users,
          fallback: Icons.group_rounded,
          size: size,
          color: color,
        );
      case GuardedSectionIdFallbackType.documents:
        return SafeLucideIcon(
          icon: LucideIcons.fileText,
          fallback: Icons.description_rounded,
          size: size,
          color: color,
        );
      case GuardedSectionIdFallbackType.payments:
        return SafeLucideIcon(
          icon: LucideIcons.creditCard,
          fallback: Icons.credit_card_rounded,
          size: size,
          color: color,
        );
      case GuardedSectionIdFallbackType.app:
        return SafeLucideIcon(
          icon: LucideIcons.shield,
          fallback: Icons.security_rounded,
          size: size,
          color: color,
        );
    }
  }
}

enum GuardedSectionIdFallbackType {
  app,
  membership,
  parivaarVault,
  documents,
  payments,
}
