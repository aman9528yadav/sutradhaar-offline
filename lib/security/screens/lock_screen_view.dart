import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../models/security_models.dart';
import '../state/security_controller.dart';
import '../theme/sutradhaar_theme.dart';
import '../widgets/biometric_scanners.dart';
import '../widgets/pin_keypad_widget.dart';
import '../widgets/safe_lucide_icon.dart';
import '../widgets/security_sheets.dart';
import '../widgets/sutradhaar_emblem.dart';

class LockScreenView extends StatefulWidget {
  final SecurityController controller;
  final AppStrings strings;
  final VoidCallback? onCancelSectionChallenge;
  final bool autoPromptBiometrics;

  const LockScreenView({
    super.key,
    required this.controller,
    required this.strings,
    this.onCancelSectionChallenge,
    this.autoPromptBiometrics = false,
  });

  @override
  State<LockScreenView> createState() => _LockScreenViewState();
}

class _LockScreenViewState extends State<LockScreenView> {
  int _selectedModeIndex = 0;
  bool _autoPromptAttempted = false;

  @override
  void initState() {
    super.initState();
    _scheduleAutoBiometricPromptIfNeeded();
  }

  @override
  void didUpdateWidget(covariant LockScreenView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.sectionChallenge !=
        widget.controller.sectionChallenge) {
      _autoPromptAttempted = false;
      _scheduleAutoBiometricPromptIfNeeded();
    }
  }

  void _scheduleAutoBiometricPromptIfNeeded() {
    if (!widget.autoPromptBiometrics || _autoPromptAttempted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _autoPromptAttempted) return;
      final c = widget.controller;
      final tabs = _availableTabs(c.settings);
      final safeIndex = _selectedModeIndex.clamp(0, tabs.length - 1);
      final activeMethod = tabs[safeIndex].method;
      if ((activeMethod == AuthMethodType.touchId ||
              activeMethod == AuthMethodType.faceId) &&
          !c.isLockedOut &&
          !c.isAuthenticatingBiometric) {
        _autoPromptAttempted = true;
        c.authenticateWithBiometrics(
          activeMethod,
          localizedReason: activeMethod == AuthMethodType.touchId
              ? widget.strings.biometricReasonTouch
              : widget.strings.biometricReasonFace,
        );
      }
    });
  }

  List<_AuthTab> _availableTabs(SecuritySettingsState s) {
    final tabs = <_AuthTab>[];
    if (s.touchIdEnabled) {
      tabs.add(_AuthTab(
        method: AuthMethodType.touchId,
        label: widget.strings.touchIdLabel,
      ));
    }
    if (s.faceIdEnabled) {
      tabs.add(_AuthTab(
        method: AuthMethodType.faceId,
        label: widget.strings.faceIdLabel,
      ));
    }
    if (s.pinFallbackEnabled) {
      tabs.add(_AuthTab(
        method: AuthMethodType.pin,
        label: widget.strings.pinPadLabel,
      ));
    }
    if (tabs.isEmpty) {
      tabs.add(_AuthTab(
        method: AuthMethodType.pin,
        label: widget.strings.pinPadLabel,
      ));
    }
    return tabs;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final c = widget.controller;
    final s = c.settings;
    final str = widget.strings;
    final tabs = _availableTabs(s);
    final safeIndex = _selectedModeIndex.clamp(0, tabs.length - 1);
    final activeMethod = tabs[safeIndex].method;

    GuardedSectionInfo? challengeInfo;
    if (!c.isLocked && c.sectionChallenge != null) {
      final matches =
          GuardedSectionInfo.all.where((e) => e.id == c.sectionChallenge);
      if (matches.isNotEmpty) {
        challengeInfo = matches.first;
      }
    }

    String? resolvedError;
    if (c.pinErrorMessage == 'wrong_pin') {
      final remaining = (3 - c.failedAttempts).clamp(1, 3);
      resolvedError = '${str.wrongPinError} • ${str.attemptsLeft(remaining)}';
    }

    final biometricError = switch (c.biometricErrorKey) {
      'biometric_failed' => str.biometricFailed,
      'biometric_cancelled' => str.biometricCancelled,
      'biometric_not_enrolled' => str.biometricNotEnrolled,
      'biometric_unavailable' => str.biometricUnavailable,
      'biometric_locked_out' => str.biometricLockedOut,
      'biometric_error' => str.biometricError,
      _ => null,
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tokens.bgSecondary,
            tokens.bgPrimary,
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: challengeInfo != null
                          ? tokens.warningSurface
                          : tokens.accentSaffron.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: challengeInfo != null
                            ? tokens.warning.withValues(alpha: 0.5)
                            : tokens.borderAccent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcons.lock(
                          challengeInfo != null
                              ? tokens.warning
                              : tokens.accentGold,
                          size: 13,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          challengeInfo != null
                              ? str.sectionLockedBadge
                              : str.appLockedBadge,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            color: challengeInfo != null
                                ? tokens.warning
                                : tokens.accentGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (challengeInfo != null)
                        TextButton(
                          onPressed: () {
                            c.cancelSectionChallenge();
                            widget.onCancelSectionChallenge?.call();
                          },
                          child: Text(
                            str.cancelChallenge,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const SutradhaarMandalaEmblem(size: 64),
              const SizedBox(height: 12),
              Text(
                challengeInfo != null
                    ? challengeInfo.title(s.language)
                    : str.unlockPromptTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                challengeInfo != null
                    ? challengeInfo.subtitle(s.language)
                    : str.unlockPromptSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              if (tabs.length > 1)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: tokens.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: tokens.borderSubtle),
                  ),
                  child: Row(
                    children: List.generate(tabs.length, (i) {
                      final selected = i == safeIndex;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            c.clearBiometricError();
                            setState(() => _selectedModeIndex = i);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? tokens.surfaceElevated
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: selected
                                  ? Border.all(color: tokens.borderAccent)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                tabs[i].label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? tokens.accentGold
                                      : tokens.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              const SizedBox(height: 22),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                child: switch (activeMethod) {
                  AuthMethodType.touchId => Column(
                      key: const ValueKey('touch_id'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TouchIdScannerWidget(
                          idleLabel: str.holdOrTapFinger,
                          scanningLabel: str.scanningFinger,
                          errorText: biometricError,
                          onAuthenticate: () => c.authenticateWithBiometrics(
                            AuthMethodType.touchId,
                            localizedReason: str.biometricReasonTouch,
                          ),
                        ),
                        if (biometricError != null &&
                            s.pinFallbackEnabled &&
                            s.pinIsSet) ...[
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              final pinIdx = tabs.indexWhere(
                                (t) => t.method == AuthMethodType.pin,
                              );
                              if (pinIdx >= 0) {
                                c.clearBiometricError();
                                setState(() => _selectedModeIndex = pinIdx);
                              }
                            },
                            child: Text(
                              str.usePinButton,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: tokens.accentGold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  AuthMethodType.faceId => Column(
                      key: const ValueKey('face_id'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaceIdScannerWidget(
                          idleLabel: str.tapFaceScan,
                          scanningLabel: str.scanningFace,
                          errorText: biometricError,
                          onAuthenticate: () => c.authenticateWithBiometrics(
                            AuthMethodType.faceId,
                            localizedReason: str.biometricReasonFace,
                          ),
                        ),
                        if (biometricError != null &&
                            s.pinFallbackEnabled &&
                            s.pinIsSet) ...[
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              final pinIdx = tabs.indexWhere(
                                (t) => t.method == AuthMethodType.pin,
                              );
                              if (pinIdx >= 0) {
                                c.clearBiometricError();
                                setState(() => _selectedModeIndex = pinIdx);
                              }
                            },
                            child: Text(
                              str.usePinButton,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: tokens.accentGold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  AuthMethodType.pin => PinKeypadWidget(
                      key: const ValueKey('pin_pad'),
                      enteredPin: c.enteredPin,
                      errorSequence: c.pinErrorSequence,
                      errorText: resolvedError,
                      isLockedOut: c.isLockedOut,
                      lockoutSeconds: c.lockoutRemaining,
                      lockoutTitle: str.lockoutTitle,
                      lockoutSubtitle: str.lockoutWait(c.lockoutRemaining),
                      onDigit: c.enterPinDigit,
                      onBackspace: c.deletePinDigit,
                      forgotPinLabel: str.forgotPin,
                      onForgotPin: () => showRecoverPinSheet(
                        context: context,
                        strings: str,
                        onVerifyDeviceCredential:
                            c.verifyDeviceCredentialForPinReset,
                        onPinRecovered: (newPin) {
                          c.updatePinCode(newPin, viaRecovery: true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(str.pinResetSuccess),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthTab {
  final AuthMethodType method;
  final String label;
  const _AuthTab({required this.method, required this.label});
}


