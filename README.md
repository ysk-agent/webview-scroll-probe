# webview-scroll-probe

Minimal WebView scroll probes to isolate the vertical browser's scroll
smoothness gap vs Brave on moto g05.

## The question

The vertical browser (Flutter + WebView) scrolls a heavy Google search
results page at ~60fps, while Brave (native Chromium) records ~74fps on
the same page. Is the gap Flutter-specific, or is it the WebView / the
device?

## The probes

Both load the same page (`https://www.google.com/search?q=release`)
fullscreen, with no other UI:

- `kotlin-webview/` — native Android app, single Activity + WebView.
  WebView renderer priority is `RENDERER_PRIORITY_BOUND`, the same
  policy the vertical browser applies since v0.1.12, so the only
  difference from the browser is the absence of Flutter.
- `flutter-webview/` — minimal Flutter app, single `WebViewWidget`
  fullscreen. No overlay UI, no pills, no sidebar, no warm spare
  WebView.

## How to compare

Install each APK on moto g05 via adb, open it, wait for the page to
load, then during a 2s swipe measure the WebView's SurfaceView layer
present rate:

```
adb shell dumpsys SurfaceFlinger --list | grep "SurfaceView\[<package>"
adb shell dumpsys SurfaceFlinger --latency "<layer name>"
```

Compare the average present interval / fps with:

- vertical browser v0.1.12, heavy page: **59.8fps** (16.7ms)
- Brave, same page (screen recording): **~74fps**

## Reading the result

- Kotlin probe ~74fps and Flutter probe ~60fps → the gap is
  Flutter-specific (the engine's per-frame compositing of the
  platform view). The fix must reduce Flutter's per-frame work or
  move the WebView out of Flutter's compositor.
- Both probes ~60fps → the gap is the WebView / the device (Helio
  G81 renderer, memory pressure), not Flutter. No Flutter-side fix
  will close it.
- Flutter probe ~74fps → the cause was the vertical browser's overlay
  UI, and the v0.1.13 fix (shadow removal + RepaintBoundary) should
  have closed the gap.

## Building

GitHub Actions (`.github/workflows/build-probes.yml`) builds both
release APKs. The VM cannot run Gradle (JVM loopback is intercepted)
and has no Android SDK / JDK installed, so the manual pipeline is not
available there. Both APKs are signed with the debug keystore (probe
only; signing does not affect the WebView's runtime frame rate).
