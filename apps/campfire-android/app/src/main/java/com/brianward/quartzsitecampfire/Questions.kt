package com.brianward.quartzsitecampfire

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject

// One answer to a camper's question. An answer marked guide was matched from the guide by the site's check.
class Answer(o: JSONObject) {
    val id = o.str("id"); val text = o.str("text"); val name = o.str("name"); val ts = o.optLong("ts"); val guide = o.optBoolean("guide"); val title = o.str("title")
    val up = o.optInt("up"); val said = o.optInt("said", 1); val waiting = o.optBoolean("waiting")      // waiting: not passed by the check yet, so only its poster sees it
}
class Question(row: JSONObject) {
    private val d = row.optJSONObject("data") ?: JSONObject()
    val id = row.str("id"); val text = d.str("text"); val name = d.str("name"); val ts = d.optLong("ts"); val edited = d.has("edited"); val waiting = d.optBoolean("waiting")
    val answers = d.objects("answers").map { Answer(it) }.filter { it.text.isNotEmpty() }
}

object QuestionBox {
    // The private keys this phone was given for its own posts, so their owner can edit or delete them with no account.
    fun key(id: String) = Memory.map("askKeys")[id].orEmpty()
    fun keep(id: String, key: String) = Memory.put("askKeys", id, key)
    suspend fun load(): List<Question> = JSONArray(Site.fetch("/api/questions/list", JSONObject().put("keys", JSONArray(Memory.map("askKeys").values)).toString())).objects().map { Question(it) }.filter { it.text.isNotEmpty() }
}

// "A camper is asking": a question nobody has answered yet, shown above the tabs once each time the app is opened, for 7.5 seconds.
@Composable
fun AskingStrip() {
    var asking by remember { mutableStateOf<String?>(null) }
    var more by remember { mutableIntStateOf(0) }
    LaunchedEffect(Unit) {
        if (Memo.asked || App.demo.isNotEmpty()) return@LaunchedEffect
        Memo.asked = true
        val open = runCatching { QuestionBox.load() }.getOrDefault(emptyList()).filter { it.answers.isEmpty() && !it.waiting && it.id !in Memory.list("hidden") }
        more = open.size - 1
        asking = open.randomOrNull()?.text
        delay(7500)
        asking = null
    }
    AnimatedVisibility(asking != null && !Tracking.hideBars) {
        Row(Modifier.fillMaxWidth().background(Look.soft).clickable(role = Role.Button) { asking = null; App.sheet = Sheet.Questions(true) }.padding(start = 14.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f).padding(vertical = 8.dp)) {
                Text("A camper is asking: \u201C${asking.orEmpty()}\u201D", color = Look.primary, fontSize = 13.sp, lineHeight = 17.sp, fontWeight = FontWeight.SemiBold, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Text(if (more > 0) "Can you answer? $more more waiting" else "Can you answer?", color = Look.primary, fontSize = 12.sp)
            }
            Box(Modifier.size(46.dp).clickable(role = Role.Button) { asking = null }, Alignment.Center) { Icon(Icons.Filled.Cancel, "Close", tint = Look.primary) }
        }
    }
}
private object Memo { var asked = false }

private val small = setOf("where", "what", "when", "does", "anyone", "know", "there", "have", "with", "that", "this", "from", "about", "quartzsite", "good", "best", "need", "find", "near", "area", "town", "place", "can", "the", "and", "for", "how", "are", "any", "get", "who")

// Ask a question, see what the guide already says, and answer other campers. No account needed.
@Composable
fun QuestionsScreen(waitingOnly: Boolean, close: () -> Unit) {
    val scope = rememberCoroutineScope()
    val focus = LocalFocusManager.current
    val terms = rememberTerms()
    var rows by remember { mutableStateOf<List<Question>?>(null) }
    var failed by remember { mutableStateOf(false) }
    var show by remember { mutableStateOf(if (waitingOnly) "open" else "all") }
    var asking by remember { mutableStateOf("") }
    var name by remember { mutableStateOf(Memory["askName"]) }
    var sending by remember { mutableStateOf(false) }
    var note by remember { mutableStateOf("") }
    var bad by remember { mutableStateOf(false) }
    var hidden by remember { mutableStateOf(Memory.list("hidden")) }
    var open by remember { mutableStateOf("") }
    var editing by remember { mutableStateOf("") }
    var editText by remember { mutableStateOf("") }
    var deleting by remember { mutableStateOf<Triple<String, String, String>?>(null) }
    var thanked by remember { mutableStateOf(Memory.list("askThanks")) }
    val drafts = remember { mutableStateMapOf<String, String>() }

    suspend fun load() { runCatching { QuestionBox.load() }.onSuccess { rows = it; failed = false }.onFailure { failed = true } }
    LaunchedEffect(Account.key) {
        // Signed in: posts made with this email on another phone can be changed here too.
        if (Account.signedIn) Site.mine()?.questions?.forEach { (id, key) -> QuestionBox.keep(id, key) }
        load()
    }
    val all = rows.orEmpty().filter { it.id !in hidden }
    val waiting = all.filter { it.answers.none { a -> a.id !in hidden } }; val done = all - waiting.toSet()
    val shown = when (show) { "open" -> waiting; "done" -> done; else -> waiting + done }
    // Guide entries that share words with what is being typed.
    val matches = remember(asking) {
        val words = asking.lowercase().split(Regex("[^\\p{L}\\p{N}]+")).filter { it.length >= 3 && it !in small }
        if (words.isEmpty()) emptyList() else App.guide?.lists.orEmpty().flatMap { it.cards }.map { c -> words.sumOf { w -> (if (c.title.lowercase().contains(w)) 3 else 0) + (if (c.text.lowercase().contains(w)) 1 else 0) } to c }.filter { it.first >= 3 }.sortedByDescending { it.first }.take(3).map { it.second }
    }
    fun words(e: Throwable) = (e as? SiteError)?.message ?: "That did not post. Check your signal and try again."
    fun email() = if (Account.signedIn) Account.email else ""
    fun ask() {
        focus.clearFocus()
        if (asking.trim().length < 8) { bad = true; note = "Write a few more words so campers know what you need."; return }
        bad = false; note = ""
        terms { scope.launch {
            sending = true
            runCatching { Site.post("/api/questions", "text" to asking.trim(), "name" to name.trim(), "email" to email()) }.onSuccess { QuestionBox.keep(it.str("id"), it.str("key")); Memory["askName"] = name.trim(); asking = ""; note = "Posted. You can see it now; other campers will see it after a quick check."; load() }.onFailure { bad = true; note = words(it) }
            sending = false
        } }
    }
    fun change(q: String, a: String, key: String, action: String, text: String) = scope.launch {
        runCatching { Site.post("/api/questions/$q/mine", "key" to key, "aid" to a, "action" to action, "text" to text.trim()) }.onSuccess { editing = ""; load() }.onFailure { bad = true; note = words(it) }
    }

    // Edit and Delete on this phone's own posts; Report on everyone else's.
    @Composable fun Tools(q: String, a: String, text: String, joined: Boolean) {
        val id = a.ifEmpty { q }; val key = QuestionBox.key(id)
        if (key.isEmpty()) WideButton("Report", Icons.Filled.Flag, Modifier, strong = false, tint = alarm) {
            Memory.keep("hidden", Memory.list("hidden") + id); hidden = Memory.list("hidden"); bad = false; note = "Reported, and hidden on this phone. The owner will look at it within 24 hours. Thank you."
            scope.launch { runCatching { Site.post("/api/questions/$q/report", "aid" to a) } }
        } else if (!joined) {
            if (editing == id) {
                TypeBox("Your words", editText, { editText = it }, lines = 3)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { WideButton("Save", Icons.Filled.Check, Modifier.weight(1f)) { change(q, a, key, "edit", editText) }; WideButton("Cancel", modifier = Modifier.weight(1f), strong = false) { editing = "" } }
            } else Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) { WideButton("Edit mine", Icons.Filled.Edit, Modifier.weight(1f), strong = false) { editText = text; editing = id }; WideButton("Delete mine", Icons.Filled.Delete, Modifier.weight(1f), strong = false, tint = alarm) { deleting = Triple(q, a, key) } }
        }
    }

    OverScreen("Questions", close, scroll = false) {
        LazyColumn(contentPadding = PaddingValues(16.dp, 4.dp, 16.dp, 24.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            item {
                Column(Modifier.fillMaxWidth().card().padding(14.dp), Arrangement.spacedBy(10.dp)) {
                    Heading("Ask a question")
                    TypeBox("Your question", asking, { asking = it }, lines = 3, wrong = bad && asking.trim().length < 8)
                    Small("Like: Where can I fill propane on a Sunday?")
                    if (matches.isNotEmpty()) { Small("The guide may already say:", weight = FontWeight.SemiBold); for (c in matches) Fold(c.title) { Text(linked(c.text), fontSize = 15.sp, lineHeight = 21.sp) } }
                    TypeBox("Your first name or camp (optional)", name, { name = it })
                    TermsLine("asking or answering")
                    WideButton(if (sending) "Posting…" else "Ask campers", Icons.AutoMirrored.Filled.Send, enabled = !sending) { ask() }
                    if (note.isNotEmpty()) Small(note, color = if (bad) alarm else Look.primary, weight = FontWeight.SemiBold)
                    Small(if (Account.signedIn) "Signed in as ${Account.email}: you can change your posts from any phone." else "You can edit or delete your posts from this phone. Sign in with the person button on the Guide to do that from another phone too.")
                }
            }
            item { Chips(listOf("all" to "All ${all.size}", "open" to "Needs an answer ${waiting.size}", "done" to "Answered ${done.size}"), show) { show = it } }
            if (rows == null) item { Waiting(failed, "Questions need a signal to load. Close this and try again.") }
            else if (all.isEmpty()) item { Body("No questions yet. Be the first.", color = Look.quiet) }
            items(shown, key = { it.id }) { q ->
                val answers = q.answers.filter { it.id !in hidden }.sortedWith(compareBy({ -it.up }, { it.ts }))
                Column(Modifier.fillMaxWidth().card(14.dp)) {
                    Row(Modifier.fillMaxWidth().clickable(role = Role.Button) { open = if (open == q.id) "" else q.id }.padding(14.dp), Arrangement.spacedBy(8.dp), Alignment.CenterVertically) {
                        Column(Modifier.weight(1f), Arrangement.spacedBy(5.dp)) {
                            Text(q.text, fontSize = 16.sp, lineHeight = 21.sp, fontWeight = FontWeight.SemiBold)
                            if (answers.isEmpty()) Text("Needs an answer", Modifier.clip(CircleShape).background(Look.accent).padding(9.dp, 3.dp), color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.Bold) else Small(if (answers.size == 1) "1 answer" else "${answers.size} answers")
                        }
                        Icon(if (open == q.id) Icons.Filled.ExpandLess else Icons.Filled.ExpandMore, if (open == q.id) "Close" else "Open", tint = Look.primary)
                    }
                    AnimatedVisibility(open == q.id) {
                        Column(Modifier.padding(14.dp, 0.dp, 14.dp, 14.dp), Arrangement.spacedBy(10.dp)) {
                            Small(q.name.ifEmpty { "A camper" } + " · " + Site.ago(q.ts) + if (q.edited) " · edited" else "")
                            if (q.waiting) Small("Only you can see this until a quick check passes it.")
                            Tools(q.id, "", q.text, false)
                            for (a in answers) Column(Modifier.fillMaxWidth().clip(androidx.compose.foundation.shape.RoundedCornerShape(12.dp)).background(Look.soft.copy(alpha = 0.6f)).padding(12.dp), Arrangement.spacedBy(8.dp)) {
                                if (a.guide) Body("From the guide: " + a.title, color = Look.primary, weight = FontWeight.SemiBold)
                                Text(linked(a.text), fontSize = 15.sp, lineHeight = 21.sp)
                                Small((if (a.guide) "Matched by the site's check" else if (a.said > 1) "${a.said} campers said this" else a.name.ifEmpty { "A camper" }) + " · " + Site.ago(a.ts))
                                if (a.waiting) Small("Only you can see this until a quick check passes it.")
                                WideButton((if (a.id in thanked) "Thanked" else "Thanks") + if (a.up > 0) " · ${a.up}" else "", Icons.Filled.ThumbUp, Modifier, strong = false, enabled = a.id !in thanked) {
                                    scope.launch { runCatching { Site.post("/api/questions/${q.id}/thanks", "aid" to a.id) }.onSuccess { Memory.keep("askThanks", Memory.list("askThanks") + a.id); thanked = Memory.list("askThanks"); load() } }
                                }
                                if (!a.guide) Tools(q.id, a.id, a.text, a.said > 1)
                            }
                            TypeBox("Know the answer? Share it.", drafts[q.id].orEmpty(), { drafts[q.id] = it }, lines = 2)
                            WideButton("Answer", Icons.AutoMirrored.Filled.Send) {
                                val text = drafts[q.id].orEmpty().trim(); focus.clearFocus()
                                if (text.length >= 2) terms { scope.launch {
                                    runCatching { Site.post("/api/questions/${q.id}/answer", "text" to text, "name" to name.trim(), "email" to email()) }.onSuccess { QuestionBox.keep(it.str("aid"), it.str("key")); drafts.remove(q.id); bad = false; note = "Posted. Thank you."; load() }.onFailure { bad = true; note = words(it) }
                                } }
                            }
                            if (note.isNotEmpty()) Small(note, color = if (bad) alarm else Look.primary, weight = FontWeight.SemiBold)
                        }
                    }
                }
            }
        }
    }
    deleting?.let { (q, a, key) -> Sure("Delete this post? This cannot be undone.", "Delete it", close = { deleting = null }) { change(q, a, key, "delete", "") } }
}
