import 'package:flutter/material.dart';

import 'security_controller.dart';
import 'security_models.dart';

/// App-lock settings page. Adapted from sutradhaar_security_flutter; no dummy data.
/// PIN is 4-digit, saved locally. Biometric toggles are UI-only (no local_auth).
class SecurityDashboardView extends StatefulWidget {
  final SecurityController controller;

  const SecurityDashboardView({super.key, required this.controller});

  @override
  State<SecurityDashboardView> createState() => _SecurityDashboardViewState();
}

class _SecurityDashboardViewState extends State<SecurityDashboardView> {
  SecurityController get _sec => widget.controller;

  Future<void> _setPin() async {
    final TextEditingController pinCtrl = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set 4-digit PIN'),
        content: TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          decoration: const InputDecoration(hintText: '4 digits'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      final bool saved = await _sec.setPin(pinCtrl.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(saved ? 'PIN saved locally' : 'Enter exactly 4 digits'),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Lock')),
      body: ListenableBuilder(
        listenable: _sec,
        builder: (context, _) {
          final SecuritySettingsState s = _sec.settings;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Master App Lock'),
                subtitle: Text(
                  s.pinIsSet ? 'PIN set' : 'Set a 4-digit PIN first',
                ),
                value: s.appLockEnabled,
                onChanged: (v) async {
                  final bool ok = await _sec.setMasterLock(v);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Set a 4-digit PIN first')),
                    );
                  }
                },
              ),
              ListTile(
                title: const Text('Set / change PIN'),
                subtitle: const Text('4-digit, saved locally'),
                trailing: const Icon(Icons.key_outlined),
                onTap: _setPin,
              ),
              if (s.pinIsSet)
                ListTile(
                  title: const Text('Clear PIN', style: TextStyle(color: Colors.red)),
                  onTap: () async => _sec.clearPin(),
                ),
              const Divider(),
              SwitchListTile(
                title: const Text('Touch ID (UI only)'),
                subtitle: const Text('Not wired to local_auth'),
                value: s.touchIdEnabled,
                onChanged: _sec.setTouchId,
              ),
              SwitchListTile(
                title: const Text('Face ID (UI only)'),
                subtitle: const Text('Not wired to local_auth'),
                value: s.faceIdEnabled,
                onChanged: _sec.setFaceId,
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Lock apps when enabled', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              for (final GuardedSectionId id in const [
                GuardedSectionId.calculator,
                GuardedSectionId.vault,
                GuardedSectionId.habit,
                GuardedSectionId.warranty,
                GuardedSectionId.khata,
                GuardedSectionId.arthaflow,
                GuardedSectionId.notes,
                GuardedSectionId.qr,
                GuardedSectionId.mandi,
                GuardedSectionId.timer,
                GuardedSectionId.profile,
              ])
                SwitchListTile(
                  title: Text(_label(id)),
                  value: s.guardedSections[id.name] ?? false,
                  onChanged: (v) => _sec.toggleSectionGuard(id, v),
                ),
            ],
          );
        },
      ),
    );
  }

  String _label(GuardedSectionId id) {
    switch (id) {
      case GuardedSectionId.calculator:
        return 'Calculator';
      case GuardedSectionId.vault:
        return 'Password Vault';
      case GuardedSectionId.habit:
        return 'Habit';
      case GuardedSectionId.warranty:
        return 'Warranty Vault';
      case GuardedSectionId.khata:
        return 'Khata';
      case GuardedSectionId.arthaflow:
        return 'ArthaFlow Budget';
      case GuardedSectionId.notes:
        return 'Notes';
      case GuardedSectionId.qr:
        return 'QR Suite';
      case GuardedSectionId.mandi:
        return 'Mandi';
      case GuardedSectionId.timer:
        return 'Timer / Stopwatch';
      case GuardedSectionId.profile:
        return 'Profile';
      default:
        return id.name;
    }
  }
}
