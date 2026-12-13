package dev.moriya.webviewprobe

import android.annotation.SuppressLint
import android.app.Activity
import android.os.Bundle
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient

/**
 * Minimal Kotlin + WebView probe: a fullscreen WebView loading the
 * Google search results page for "release", nothing else.
 *
 * Purpose: isolate whether the vertical browser's scroll smoothness
 * gap vs Brave is Flutter-specific. This app has no Flutter engine,
 * no overlay UI, no warm spare WebView — just the system WebView in
 * a native Activity. The WebView renderer priority is set to
 * RENDERER_PRIORITY_BOUND, the same policy the vertical browser
 * applies since v0.1.12, so the only difference from the browser is
 * the absence of Flutter.
 *
 * Measure with: adb shell dumpsys SurfaceFlinger --latency for this
 * Activity's SurfaceView layer during a 2s swipe, same as the
 * vertical browser measurement.
 */
class MainActivity : Activity() {
    @SuppressLint("SetJavaScriptEnabled")
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val webView = WebView(this)
        setContentView(webView)
        webView.webViewClient = WebViewClient()
        // Same renderer priority policy as the vertical browser
        // (v0.1.12+), so the comparison isolates Flutter, not the
        // renderer priority.
        webView.setRendererPriorityPolicy(
            WebView.RENDERER_PRIORITY_BOUND,
            true,
        )
        val settings: WebSettings = webView.settings
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        webView.loadUrl("https://www.google.com/search?q=release")
    }
}
