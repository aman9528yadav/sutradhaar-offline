import 'dart:async';
import 'package:flutter/material.dart';
import '../localization/app_strings.dart';
import '../services/feedback_service.dart';
import '../theme/sutradhaar_theme.dart';
import 'safe_lucide_icon.dart';

Future<void> showChangePinSheet({
  required BuildContext context,
  required AppStrings strings,
  required String currentSavedPin,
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
      currentSavedPin: currentSavedPin,
      onPinChanged: onPinChanged,
    ),
  );
}

class _ChangePinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final String currentSavedPin;
  final ValueChanged<String> onPinChanged;

  const _ChangePinSheetContent({
    required this.strings,
    required this.currentSavedPin,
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
      if (_buffer == widget.currentSavedPin) {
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
      if (_buffer == widget.currentSavedPin) {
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
      onPinRecovered: onPinRecovered,
    ),
  );
}

class _RecoverPinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final ValueChanged<String> onPinRecovered;

  const _RecoverPinSheetContent({
    required this.strings,
    required this.onPinRecovered,
  });

  @override
  State<_RecoverPinSheetContent> createState() => _RecoverPinSheetContentState();
}

class _RecoverPinSheetContentState extends State<_RecoverPinSheetContent> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  bool _otpVerified = false;
  String? _error;
  int _resendSeconds = 25;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds <= 1) {
        t.cancel();
        if (mounted) setState(() => _resendSeconds = 0);
      } else {
        if (mounted) setState(() => _resendSeconds -= 1);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _otpController.dispose();
    _newPinController.dispose();
    super.dispose();
  }

  void _verifyOtp() {
    if (_otpController.text.trim() == '8492') {
      FeedbackService.success();
      setState(() {
        _otpVerified = true;
        _error = null;
      });
    } else {
      FeedbackService.error();
      setState(() {
        _error = widget.strings.invalidOtpError;
      });
    }
  }

  void _saveRecoveredPin() {
    final pin = _newPinController.text.trim();
    if (pin.length != 4 || int.tryParse(pin) == null) {
      FeedbackService.error();
      setState(() => _error = widget.strings.newPinStep);
      return;
    }
    widget.onPinRecovered(pin);
    Navigator.of(context).pop();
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
            Text(
              widget.strings.recoverPinTitle,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.strings.recoverPinSub,
              style: TextStyle(
                fontSize: 12.5,
                color: tokens.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            if (!_otpVerified) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      style: TextStyle(
                        color: tokens.textPrimary,
                        letterSpacing: 6,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '8492',
                        hintStyle: TextStyle(color: tokens.textMuted),
                        filled: true,
                        fillColor: tokens.surfaceElevated,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: tokens.borderSubtle),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: () {
                      FeedbackService.selection();
                      setState(() {
                        _otpController.text = '8492';
                        _error = null;
                      });
                    },
                    child: Text(
                      widget.strings.autoFillOtpBtn,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: tokens.accentGold,
                      ),
                    ),
                  ),
                ],
              ),
              if (_resendSeconds > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '00:${_resendSeconds.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 11.5, color: tokens.textMuted),
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(fontSize: 12, color: tokens.danger),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accentSaffron,
                    foregroundColor: tokens.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.strings.verifyOtpBtn,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ] else ...[
              Text(
                widget.strings.newPinStep,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: tokens.accentGold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _newPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                style: TextStyle(
                  color: tokens.textPrimary,
                  letterSpacing: 8,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  hintStyle: TextStyle(color: tokens.textMuted),
                  filled: true,
                  fillColor: tokens.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: tokens.borderSubtle),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: TextStyle(fontSize: 12, color: tokens.danger),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveRecoveredPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accentSaffron,
                    foregroundColor: tokens.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.strings.changePinButton,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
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
  required String currentSavedPin,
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
      currentSavedPin: currentSavedPin,
      onVerified: onVerified,
      title: title,
    ),
  );
}

class _VerifyPinSheetContent extends StatefulWidget {
  final AppStrings strings;
  final String currentSavedPin;
  final VoidCallback onVerified;
  final String title;

  const _VerifyPinSheetContent({
    required this.strings,
    required this.currentSavedPin,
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
    if (_buffer == widget.currentSavedPin) {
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
