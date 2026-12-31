package com.brianward.blythelocal

import android.annotation.SuppressLint
import android.content.Intent
import android.graphics.Bitmap
import android.view.ViewGroup
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature

// One of the website's sections as a whole tab of the app. The site leaves out its own header and menu when it is opened this way.
// The app's sign-in goes to the site's own pages, so nobody signs in twice. A link that leaves Blythe Local opens in the browser.
@SuppressLint("SetJavaScriptEnabled")
@Composable
fun WebTab(page: String) {
    val memberKey = Account.key
    val language = Account.lang
    var canBack by remember(page, memberKey, language) { mutableStateOf(false) }
    var web by remember(page, memberKey, language) { mutableStateOf<WebView?>(null) }
    BackHandler(enabled = canBack) { web?.goBack() }
    // Signing in or out, or a new language, loads the page again.
    key(page, memberKey, language) {
        AndroidView(modifier = Modifier.fillMaxSize(), factory = { context ->
            WebView(context).apply {
                layoutParams = ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT)
                settings.javaScriptEnabled = true
                settings.domStorageEnabled = true
                setBackgroundColor(0xFFFAF5EC.toInt())
                val safe = if (memberKey.all { it.isLetterOrDigit() || it == '-' || it == '_' }) memberKey else ""
                val lang = if (language == "es" || language == "en") "localStorage.setItem('bl_lang',JSON.stringify('$language'));" else ""
                val script = "try{if(location.hostname==='" + Site.HOST + "'){var k='" + safe + "';if(k){localStorage.setItem('bl_rv',JSON.stringify(k));localStorage.setItem('bl_app','1');}else if(localStorage.getItem('bl_app')){localStorage.setItem('bl_rv','\"\"');localStorage.removeItem('bl_app');}" + lang + "}}catch(e){}"
                val early = WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)
                if (early) WebViewCompat.addDocumentStartJavaScript(this, script, setOf("https://" + Site.HOST))
                webViewClient = object : WebViewClient() {
                    override fun onPageStarted(view: WebView, url: String?, favicon: Bitmap?) {
                        if (!early) view.evaluateJavascript(script, null)
                    }
                    override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                        val to = request.url
                        if (to.host == Site.HOST) return false
                        try { context.startActivity(Intent(Intent.ACTION_VIEW, to).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) } catch (e: Exception) { }
                        return true
                    }
                    override fun doUpdateVisitedHistory(view: WebView, url: String?, isReload: Boolean) {
                        canBack = view.canGoBack()
                    }
                }
                loadUrl(Site.BASE + "/?app=1#" + page)
                web = this
            }
        })
    }
}
