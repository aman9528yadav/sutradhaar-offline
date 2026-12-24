import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../auth/sutradhaar_id_screen.dart';
import 'tawk_config.dart';

class TawkSupportSheet extends StatefulWidget {
  final bool darkMode;

  const TawkSupportSheet({
    super.key,
    this.darkMode = true,
  });

  static Future<void> show(BuildContext context, {bool darkMode = true}) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Show Login Guard Sheet if user is not logged in
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (ctx) => _buildLoginGuardSheet(ctx, darkMode: darkMode),
      );
      return;
    }

    // User is logged in -> Push Full-Page Live Support Chat Screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TawkSupportSheet(darkMode: darkMode),
      ),
    );
  }

  static Widget _buildLoginGuardSheet(BuildContext context, {required bool darkMode}) {
    final bgColor = darkMode ? const Color(0xFF1E293B) : Colors.white;
    final textColor = darkMode ? Colors.white : const Color(0xFF0F172A);
    final subColor = darkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: subColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.userCheck, size: 32, color: accentColor),
          ),
          const SizedBox(height: 16),
          Text(
            'Sign In Required for Live Chat',
            textAlign: TextAlign.center,
            style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'To connect with a live customer support agent, please sign in to your Sutradhaar account first.',
            textAlign: TextAlign.center,
            style: TextStyle(color: subColor, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => SutradhaarIdScreen(controller: SutradhaarIdController())),
                );
              },
              icon: const Icon(LucideIcons.logIn, size: 18),
              label: const Text('Sign In with Google / Email', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  State<TawkSupportSheet> createState() => _TawkSupportSheetState();
}

class _TawkSupportSheetState extends State<TawkSupportSheet> {
  WebViewController? _webViewController;
  bool _isLoading = true;
  bool _hasError = false;
  int _loadingProgress = 0;

  @override
  void initState() {
    super.initState();
    _initWebViewController();
  }

  void _initWebViewController() {
    final user = FirebaseAuth.instance.currentUser;
    final userName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : (user?.email?.split('@').first ?? 'Sutradhaar User');
    final userEmail = user?.email ?? '';

    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(widget.darkMode ? const Color(0xFF0F172A) : Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _loadingProgress = progress);
            }
          },
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
            // Inject user identity metadata into Tawk.to JavaScript API
            _injectUserIdentity(userName: userName, userEmail: userEmail);
          },
          onWebResourceError: (error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasError = true;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(TawkConfig.directChatUrl));

    _webViewController = controller;
  }

  void _injectUserIdentity({required String userName, required String userEmail}) {
    final jsCode = '''
      try {
        window.Tawk_API = window.Tawk_API || {};
        window.Tawk_API.onLoad = function(){
          window.Tawk_API.setAttributes({
            'name': '$userName',
            'email': '$userEmail',
            'appVersion': '2.4.0',
            'platform': 'Android'
          }, function(error){});
        };
        if (typeof window.Tawk_API.setAttributes === 'function') {
          window.Tawk_API.setAttributes({
            'name': '$userName',
            'email': '$userEmail',
            'appVersion': '2.4.0',
            'platform': 'Android'
          }, function(error){});
        }
      } catch(e) {}
    ''';
    _webViewController?.runJavaScript(jsCode);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.darkMode;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    const accentColor = Color(0xFF84CC16);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: textColor, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            const Icon(LucideIcons.messageSquare, color: accentColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'Live Customer Support',
              style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.rotateCcw, color: textColor, size: 18),
            tooltip: 'Refresh Chat',
            onPressed: () => _webViewController?.reload(),
          ),
          const SizedBox(width: 8),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: _loadingProgress / 100.0,
                  backgroundColor: cardBg,
                  valueColor: const AlwaysStoppedAnimation<Color>(accentColor),
                  minHeight: 3,
                ),
              )
            : null,
      ),
      body: _hasError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.wifiOff, size: 48, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    'Connection Issue',
                    style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Unable to load live support chat right now.',
                    style: TextStyle(color: subColor, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _webViewController?.reload(),
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: const Text('Retry Connection'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            )
          : (_webViewController != null
              ? WebViewWidget(controller: _webViewController!)
              : const SizedBox.shrink()),
    );
  }
}
