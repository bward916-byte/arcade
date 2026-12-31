package com.brianward.blythelocal

import android.content.Context
import org.json.JSONObject
import java.util.Locale

// Spanish for the words the app shows. The key is the English text; anything not listed stays as written.
object Words {
    private var es: Map<String, String> = emptyMap()

    fun start(context: Context) {
        try {
            val out = HashMap<String, String>()
            for (file in listOf("es.json", "es-more.json")) {
                val all = JSONObject(context.assets.open(file).bufferedReader(Charsets.UTF_8).use { it.readText() })
                for (k in all.keys()) out[k] = all.getString(k)
            }
            es = out
        } catch (e: Exception) { }
    }

    // Spanish when the person chose it, or when they chose nothing and the phone is set to Spanish.
    val spanish: Boolean get() = Account.lang == "es" || (Account.lang.isEmpty() && Locale.getDefault().language == "es")

    fun of(english: String): String = if (spanish) es[english] ?: english else english
}

fun tr(english: String): String = Words.of(english)
