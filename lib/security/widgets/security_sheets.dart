import 'dart:async';
import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../services/feedback_service.dart';
import '../services/local_biometric_service.dart';
import '../theme/sutradhaar_theme.dart';
import 'safe_lucide_icon.dart';

Future<void> showChangePinSheet({
  required BuildContext context,
  required AppStrings strings,
  required bool Function(String pin) verifyPin,
  required ValueChanged<String> onPinChanged,
}) {
  final tokens = SutradhaarTheme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ChangePinSheetContent(
      strings: strings,
      verifyPin: verifyPin,
      onPinChanged: onPinChanged,
    ),
  );
}

class _ChangePinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final bool Function(String pin) verifyPin;
  final ValueChanged<String> onPinChanged;

  const _ChangePinSheetContent({
    required this.strings,
    required this.verifyPin,
    required this.onPinChanged,
  });

  @override
  State<_ChangePinSheetContent> createState() => _ChangePinSheetContentState();
}

class _ChangePinSheetContentState extends State<_ChangePinSheetContent> {
  int _step = 0;
  String _buffer = '';
  String _pendingNewPin = '';
  String? _error;

  void _onDigit(String d) {
    if (_buffer.length >= 4) return;
    FeedbackService.tapLight();
    setState(() {
      _error = null;
      _buffer += d;
    });

    if (_buffer.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), _evaluateStep);
    }
  }

  void _onBackspace() {
    if (_buffer.isEmpty) return;
    FeedbackService.selection();
    setState(() {
      _error = null;
      _buffer = _buffer.substring(0, _buffer.length - 1);
    });
  }

  void _evaluateStep() {
    if (!mounted) return;
    if (_step == 0) {
      if (widget.verifyPin(_buffer)) {
        FeedbackService.selection();
        setState(() {
          _step = 1;
          _buffer = '';
          _error = null;
        });
      } else {
        FeedbackService.error();
        setState(() {
          _buffer = '';
          _error = widget.strings.wrongPinError;
        });
      }
    } else if (_step == 1) {
      if (widget.verifyPin(_buffer)) {
        FeedbackService.error();
        setState(() {
          _buffer = '';
          _error = widget.strings.pinSameError;
        });
      } else {
        FeedbackService.selection();
        setState(() {
          _pendingNewPin = _buffer;
          _step = 2;
          _buffer = '';
          _error = null;
        });
      }
    } else {
      if (_buffer == _pendingNewPin) {
        widget.onPinChanged(_pendingNewPin);
        Navigator.of(context).pop();
      } else {
        FeedbackService.error();
        setState(() {
          _buffer = '';
          _error = widget.strings.pinMismatchError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final stepTitle = switch (_step) {
      0 => widget.strings.currentPinStep,
      1 => widget.strings.newPinStep,
      _ => widget.strings.confirmPinStep,
    };

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.strings.changePinTitle,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: AppIcons.close(tokens.textSecondary, size: 20),
                ),
              ],
            ),
            Text(
              stepTitle,
              style: TextStyle(
                fontSize: 13,
                color: tokens.accentGold,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _buffer.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? tokens.accentSaffron : Colors.transparent,
                    border: Border.all(
                      color: _error != null ? tokens.danger : tokens.accentGold,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12,
                  color: tokens.danger,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              const SizedBox(height: 16),
            const SizedBox(height: 8),
            _MiniNumberPad(
              onDigit: _onDigit,
              onBackspace: _onBackspace,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showRecoverPinSheet({
  required BuildContext context,
  required AppStrings strings,
  required Future<BiometricAuthResult> Function({required String localizedReason})
      onVerifyDeviceCredential,
  required ValueChanged<String> onPinRecovered,
}) {
  final tokens = SutradhaarTheme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _RecoverPinSheetContent(
      strings: strings,
      onVerifyDeviceCredential: onVerifyDeviceCredential,
      onPinRecovered: onPinRecovered,
    ),
  );
}

class _RecoverPinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final Future<BiometricAuthResult> Function({required String localizedReason})
      onVerifyDeviceCredential;
  final ValueChanged<String> onPinRecovered;

  const _RecoverPinSheetContent({
    required this.strings,
    required this.onVerifyDeviceCredential,
    required this.onPinRecovered,
  });

  @override
  State<_RecoverPinSheetContent> createState() => _RecoverPinSheetContentState();
}

class _RecoverPinSheetContentState extends State<_RecoverPinSheetContent> {
  bool _deviceVerified = false;
  bool _verifying = false;
  int _pinStep = 0; // 0 = create, 1 = confirm
  String _buffer = '';
  String _pendingPin = '';
  String? _error;

  Future<void> _verifyWithDevice() async {
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });

    final result = await widget.onVerifyDeviceCredential(
      localizedReason: widget.strings.recoverPinReason,
    );
    if (!mounted) return;

    if (result.isSuccess) {
      FeedbackService.success();
      setState(() {
        _verifying = false;
        _deviceVerified = true;
        _error = null;
      });
      return;
    }

    FeedbackService.error();
    final errText = switch (result.outcome) {
      BiometricOutcome.unavailable => widget.strings.deviceCredentialUnavailable,
      BiometricOutcome.notEnrolled => widget.strings.deviceCredentialUnavailable,
      BiometricOutcome.cancelled => widget.strings.biometricCancelled,
      BiometricOutcome.lockedOut => widget.strings.biometricLockedOut,
      _ => widget.strings.biometricError,
    };
    setState(() {
      _verifying = false;
      _error = errText;
    });
  }

  void _onDigit(String d) {
    if (_buffer.length >= 4) return;
    FeedbackService.tapLight();
    setState(() {
      _error = null;
      _buffer += d;
    });

    if (_buffer.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), _evaluatePinStep);
    }
  }

  void _onBackspace() {
    if (_buffer.isEmpty) return;
    FeedbackService.selection();
    setState(() {
      _error = null;
      _buffer = _buffer.substring(0, _buffer.length - 1);
    });
  }

  void _evaluatePinStep() {
    if (!mounted) return;
    if (_pinStep == 0) {
      FeedbackService.selection();
      setState(() {
        _pendingPin = _buffer;
        _pinStep = 1;
        _buffer = '';
        _error = null;
      });
    } else {
      if (_buffer == _pendingPin) {
        widget.onPinRecovered(_pendingPin);
        Navigator.of(context).pop();
      } else {
        FeedbackService.error();
        setState(() {
          _buffer = '';
          _pinStep = 0;
          _error = widget.strings.pinMismatchError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.strings.recoverPinTitle,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: AppIcons.close(tokens.textSecondary, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              widget.strings.recoverPinSub,
              style: TextStyle(
                fontSize: 12.5,
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            if (!_deviceVerified) ...[
              if (_error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tokens.dangerSurface,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: tokens.danger.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _verifying ? null : _verifyWithDevice,
                  icon: _verifying
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: tokens.onAccent,
                          ),
                        )
                      : AppIcons.shieldCheck(tokens.onAccent, size: 18),
                  label: Text(
                    widget.strings.verifyDeviceLockBtn,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accentSaffron,
                    foregroundColor: tokens.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ] else ...[
              Center(
                child: Text(
                  _pinStep == 0
                      ? widget.strings.newPinStep
                      : widget.strings.confirmPinStep,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: tokens.accentGold,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _buffer.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? tokens.accentSaffron : Colors.transparent,
                      border: Border.all(
                        color:
                            _error != null ? tokens.danger : tokens.accentGold,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              if (_error != null)
                Center(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 12,
                      color: tokens.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                const SizedBox(height: 16),
              const SizedBox(height: 8),
              _MiniNumberPad(
                onDigit: _onDigit,
                onBackspace: _onBackspace,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniNumberPad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  const _MiniNumberPad({
    required this.onDigit,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    const grid = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: grid.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((item) {
              if (item.isEmpty) return const SizedBox(width: 56, height: 44);
              if (item == 'del') {
                return SizedBox(
                  width: 56,
                  height: 44,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: onBackspace,
                    child: Center(
                      child: AppIcons.backspace(tokens.textSecondary, size: 20),
                    ),
                  ),
                );
              }
              return SizedBox(
                width: 56,
                height: 44,
                child: Material(
                  color: tokens.surfaceElevated,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => onDigit(item),
                    child: Center(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

Future<void> showCreatePinSheet({
  required BuildContext context,
  required AppStrings strings,
  required ValueChanged<String> onPinCreated,
}) {
  final tokens = SutradhaarTheme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _CreatePinSheetContent(
      strings: strings,
      onPinCreated: onPinCreated,
    ),
  );
}

class _CreatePinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final ValueChanged<String> onPinCreated;

  const _CreatePinSheetContent({
    required this.strings,
    required this.onPinCreated,
  });

  @override
  State<_CreatePinSheetContent> createState() => _CreatePinSheetContentState();
}

class _CreatePinSheetContentState extends State<_CreatePinSheetContent> {
  int _step = 0; // 0 = enter new pin, 1 = confirm pin
  String _buffer = '';
  String _pendingPin = '';
  String? _error;

  void _onDigit(String d) {
    if (_buffer.length >= 4) return;
    FeedbackService.tapLight();
    setState(() {
      _error = null;
      _buffer += d;
    });

    if (_buffer.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), _evaluateStep);
    }
  }

  void _onBackspace() {
    if (_buffer.isEmpty) return;
    FeedbackService.selection();
    setState(() {
      _error = null;
      _buffer = _buffer.substring(0, _buffer.length - 1);
    });
  }

  void _evaluateStep() {
    if (!mounted) return;
    if (_step == 0) {
      FeedbackService.selection();
      setState(() {
        _pendingPin = _buffer;
        _step = 1;
        _buffer = '';
        _error = null;
      });
    } else {
      if (_buffer == _pendingPin) {
        widget.onPinCreated(_pendingPin);
        Navigator.of(context).pop();
      } else {
        FeedbackService.error();
        setState(() {
          _buffer = '';
          _error = widget.strings.pinMismatchError;
          _step = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final stepTitle = _step == 0 ? 'Create 4-Digit PIN' : 'Confirm 4-Digit PIN';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Set Security PIN',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: AppIcons.close(tokens.textSecondary, size: 20),
                ),
              ],
            ),
            Text(
              stepTitle,
              style: TextStyle(
                fontSize: 13,
                color: tokens.accentGold,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _buffer.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? tokens.accentSaffron : Colors.transparent,
                    border: Border.all(
                      color: _error != null ? tokens.danger : tokens.accentGold,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12,
                  color: tokens.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 16),
            _MiniNumberPad(
              onDigit: _onDigit,
              onBackspace: _onBackspace,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showVerifyPinSheet({
  required BuildContext context,
  required AppStrings strings,
  required bool Function(String pin) verifyPin,
  required VoidCallback onVerified,
  String title = 'Enter PIN to Disable Lock',
}) {
  final tokens = SutradhaarTheme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _VerifyPinSheetContent(
      strings: strings,
      verifyPin: verifyPin,
      onVerified: onVerified,
      title: title,
    ),
  );
}

class _VerifyPinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final bool Function(String pin) verifyPin;
  final VoidCallback onVerified;
  final String title;

  const _VerifyPinSheetContent({
    required this.strings,
    required this.verifyPin,
    required this.onVerified,
    required this.title,
  });

  @override
  State<_VerifyPinSheetContent> createState() => _VerifyPinSheetContentState();
}

class _VerifyPinSheetContentState extends State<_VerifyPinSheetContent> {
  String _buffer = '';
  String? _error;

  void _onDigit(String d) {
    if (_buffer.length >= 4) return;
    FeedbackService.tapLight();
    setState(() {
      _error = null;
      _buffer += d;
    });

    if (_buffer.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), _evaluatePin);
    }
  }

  void _onBackspace() {
    if (_buffer.isEmpty) return;
    FeedbackService.selection();
    setState(() {
      _error = null;
      _buffer = _buffer.substring(0, _buffer.length - 1);
    });
  }

  void _evaluatePin() {
    if (!mounted) return;
    if (widget.verifyPin(_buffer)) {
      FeedbackService.success();
      widget.onVerified();
      Navigator.of(context).pop();
    } else {
      FeedbackService.error();
      setState(() {
        _buffer = '';
        _error = widget.strings.wrongPinError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = SutradhaarTheme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: AppIcons.close(tokens.textSecondary, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                final filled = i < _buffer.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled ? tokens.accentSaffron : Colors.transparent,
                    border: Border.all(
                      color: _error != null ? tokens.danger : tokens.accentGold,
                      width: 2,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(
                  fontSize: 12,
                  color: tokens.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 16),
            _MiniNumberPad(
              onDigit: _onDigit,
              onBackspace: _onBackspace,
            ),
          ],
        ),
      ),
    );
  }
}
