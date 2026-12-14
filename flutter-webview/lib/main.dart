import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Minimal Flutter + WebView probe: a fullscreen WebView loading the
/// Google search results page for "release", nothing else — no overlay
/// UI, no pills, no sidebar, no warm spare WebView.
///
/// Purpose: isolate whether the vertical browser's scroll smoothness
/// gap vs Brave is Flutter-specific. If this minimal app scrolls at
/// the same ~60fps as the vertical browser while the Kotlin probe
/// reaches ~74fps, the cause is Flutter's engine overhead (the
/// per-frame compositing of the platform view), not our overlay UI.
/// If this app is also fast, the cause was our overlay UI and the
/// v0.1.13 fix (shadow removal + RepaintBoundary) should have closed
/// the gap.
void main() {
  runApp(const WebViewProbeApp());
}

class WebViewProbeApp extends StatelessWidget {
  const WebViewProbeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: ProbeScreen(),
    );
  }
}

class ProbeScreen extends StatefulWidget {
  const ProbeScreen({super.key});

  @override
  State<ProbeScreen> createState() => _ProbeScreenState();
}

class _ProbeScreenState extends State<ProbeScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(
        // TEMPORARY for the HCPP light-page measurement only (see commit
        // message). example.com turned out to have no scrollable content
        // (0 frames on swipe), so use a long plain-text page instead:
        // RFC 2616 as .txt, no images, no JS. Reverted right after
        // measuring; the heavy-page URL is
        // https://www.google.com/search?q=release
        Uri.parse('https://www.rfc-editor.org/rfc/rfc2616.txt'),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WebViewWidget(controller: _controller),
    );
  }
}
