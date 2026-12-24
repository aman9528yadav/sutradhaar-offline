import 'package:flutter/material.dart';
import '../models/credential.dart';
import '../theme/vault_tokens.dart';
import 'vault_icon.dart';

class ToastBanner extends StatelessWidget {
  final ToastMessage? toast;

  const ToastBanner({super.key, required this.toast});

  @override
  Widget build(BuildContext context) {
    final tokens = VaultTokens.of(context);
    final bool reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return IgnorePointer(
      ignoring: true,
      child: AnimatedSwitcher(
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0, -0.35),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: toast == null
            ? const SizedBox.shrink(key: ValueKey('empty-toast'))
            : Container(
                key: ValueKey(toast!.id),
                constraints: const BoxConstraints(maxWidth: 360),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: tokens.surface.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tokens.accentBorder, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: tokens.textPrimary.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: tokens.successBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: tokens.successBorder, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: VaultIcon(
                        name: 'check',
                        size: 15,
                        color: tokens.successText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            toast!.message,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.textPrimary,
                            ),
                          ),
                          if (toast!.subtext.isNotEmpty)
                            Text(
                              toast!.subtext,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
