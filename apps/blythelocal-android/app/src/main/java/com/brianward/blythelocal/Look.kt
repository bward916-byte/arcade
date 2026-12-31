package com.brianward.blythelocal

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// The colors and shapes shared by every screen: the same warm paper and clay as the website and the iPhone app.
object Look {
    val green = Color(0xFFB5542A)
    val page = Color(0xFFFAF5EC)
    val card = Color(0xFFFFFDF8)
    val ink = Color(0xFF211A14)
    val soft = Color(0xFF5C5245)
    val line = Color(0xFFDBCFBA)
    val grey = Color(0xFFF2E8D9)
    val red = Color(0xFFB3261E)
}

// The main, filled button.
@Composable
fun MainButton(words: String, modifier: Modifier = Modifier, enabled: Boolean = true, onClick: () -> Unit) {
    Button(onClick = onClick, enabled = enabled, modifier = modifier, shape = RoundedCornerShape(50),
        colors = ButtonDefaults.buttonColors(containerColor = Look.green, contentColor = Color.White, disabledContainerColor = Look.line, disabledContentColor = Look.soft),
        contentPadding = PaddingValues(horizontal = 18.dp, vertical = 12.dp)) {
        Text(tr(words), fontWeight = FontWeight.SemiBold, fontSize = 16.sp)
    }
}

// A quieter button, still filled.
@Composable
fun SoftButton(words: String, modifier: Modifier = Modifier, chosen: Boolean = false, onClick: () -> Unit) {
    Button(onClick = onClick, modifier = modifier, shape = RoundedCornerShape(50),
        colors = ButtonDefaults.buttonColors(containerColor = if (chosen) Look.green else Look.grey, contentColor = if (chosen) Color.White else Look.ink),
        contentPadding = PaddingValues(horizontal = 16.dp, vertical = 10.dp)) {
        Text(tr(words), fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
    }
}

@Composable
fun PaperCard(modifier: Modifier = Modifier, onClick: (() -> Unit)? = null, content: @Composable ColumnScope.() -> Unit) {
    val shape = RoundedCornerShape(16.dp)
    if (onClick != null) {
        Surface(onClick = onClick, modifier = modifier.fillMaxWidth(), shape = shape, color = Look.card, border = BorderStroke(1.dp, Look.line)) { Column(content = content) }
    } else {
        Surface(modifier = modifier.fillMaxWidth(), shape = shape, color = Look.card, border = BorderStroke(1.dp, Look.line)) { Column(content = content) }
    }
}

// A field with its label above it, never inside it.
@Composable
fun LabeledField(label: String, value: String, onChange: (String) -> Unit, modifier: Modifier = Modifier, lines: Int = 1, keyboard: KeyboardOptions = KeyboardOptions.Default) {
    Column(modifier.fillMaxWidth()) {
        Text(tr(label), color = Look.ink, fontWeight = FontWeight.SemiBold, fontSize = 15.sp)
        OutlinedTextField(value = value, onValueChange = onChange, modifier = Modifier.fillMaxWidth().padding(top = 4.dp), singleLine = lines == 1, minLines = lines,
            keyboardOptions = keyboard, shape = RoundedCornerShape(12.dp),
            colors = OutlinedTextFieldDefaults.colors(focusedBorderColor = Look.green, unfocusedBorderColor = Look.line, focusedContainerColor = Color.White, unfocusedContainerColor = Color.White,
                focusedTextColor = Look.ink, unfocusedTextColor = Look.ink, cursorColor = Look.green))
    }
}

@Composable
fun Tag(words: String, color: Color = Look.green) {
    Surface(shape = RoundedCornerShape(50), color = color.copy(alpha = 0.12f)) {
        Text(tr(words), color = color, fontSize = 12.sp, fontWeight = FontWeight.Bold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 3.dp))
    }
}
