package com.spendtrack.app

import android.content.Context
import android.database.sqlite.SQLiteDatabase
import java.text.NumberFormat
import java.util.Locale
import kotlin.math.roundToLong

/**
 * Lightweight native mirror of SmsParserEngine for instant background/killed-app
 * notifications before Flutter UI resumes and persists into SQLite.
 */
object NativeSmsParser {
    data class NativeParsedTx(
        val title: String,
        val message: String
    )

    private val amountRegex = Regex(
        """(?:INR\.?|Rs\.?|₹)\s*[:\-]?\s*([0-9]{1,3}(?:,[0-9]{2,3})+(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)""",
        setOf(RegexOption.IGNORE_CASE, RegexOption.DOT_MATCHES_ALL)
    )

    private val amountAfterActionRegex = Regex(
        """(?:debited|credited|spent|paid|deducted|withdrawn|sent|transferred)\s+(?:by|for|with|of|amount)?\s*[:\-]?\s*([0-9]{1,3}(?:,[0-9]{2,3})+(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)""",
        setOf(RegexOption.IGNORE_CASE, RegexOption.DOT_MATCHES_ALL)
    )

    private val balanceRegex = Regex(
        """(?:Avl\.?\s*Bal(?:ance)?|Available\s*Bal(?:ance)?|Clear\s*Bal(?:ance)?|Bal(?:ance)?)(?:\s+(?:in|of|for)\s+[^.\n]{1,40}?)?\s*(?:is|:)?\s*(?:INR\.?|Rs\.?|₹)\s*[:\-]?\s*([0-9]{1,3}(?:,[0-9]{2,3})+(?:\.[0-9]{1,2})?|[0-9]+(?:\.[0-9]{1,2})?)""",
        setOf(RegexOption.IGNORE_CASE, RegexOption.DOT_MATCHES_ALL)
    )

    private val merchantRegex = Regex(
        """(?:to|at|towards|for|via\s+UPI\s+to|from)\s+([A-Za-z0-9&.\-\s@]{2,38}?)(?=\s*(?:;|\.(?:\s|$)|,|on\s+|via\s+|Ref|UPI|UTR|Avl|Bal|Info|\n|$))""",
        setOf(RegexOption.IGNORE_CASE, RegexOption.DOT_MATCHES_ALL)
    )

    private val vpaRegex = Regex("""\b([a-zA-Z0-9._-]{2,24})@[a-zA-Z]{2,14}\b""")

    private val defaultSenderCodes = listOf(
        "HDFCBK", "ICICIB", "SBIINB", "SBIPSG", "SBIUPI", "CBSSBI", "ATMSBI", "SBICRD",
        "AXISBK", "KOTAKB", "INDUSB", "YESBNK", "PAYTMB", "IDFCFB", "CANBNK", "BOFTXT",
        "BOBSMS", "BARODA", "BOBTXN", "PNBSMS", "UNIONB", "FEDBNK", "IDBIBK", "IOBCHN",
        "UCOBNK", "MAHABK", "CENTBK", "SIBSMS", "RBLBNK", "AUBANK", "BANDHN", "AIRBNK",
        "JIOPAY", "IPPB"
    )

    // Mirror of SmsParserEngine: non-settled words always ignore;
    // footer words only ignore without a clear settled transaction.
    private val alwaysIgnoreKeywords = listOf(
        "declined", "failed", "unsuccessful", "pending", "on hold",
        "mandate setup", "no debit made"
    )

    private val footerIgnoreKeywords = listOf(
        "otp", "one time password", "verification code", "do not share",
        "congratulations", "pre-approved", "apply now", "offer valid",
        "upgrade to", "cashback offer", "due date", "minimum due", "total due",
        "bill generated", "bill is generated", "is generated", "statement generated"
    )

    private val settledVerbs = listOf(
        "debited", "credited", "spent", "paid", "deducted", "withdrawn",
        "received", "deposited", "refunded", "sent", "transferred"
    )

    private val refundKeywords = listOf(
        "refund", "refunded", "reversed", "reversal", "credited back", "cashback credited"
    )

    private val transferKeywords = listOf(
        "self transfer", "own account", "self account",
        "wallet load", "credit card bill", "cc bill", "card bill payment",
        "payment towards credit card", "towards your credit card"
    )

    private val creditKeywords = listOf(
        "credited", "credit", "cr", "received", "deposited", "salary", "neft cr"
    )

    private val debitKeywords = listOf(
        "debited", "debit", "dr", "spent", "paid", "deducted", "withdrawn", "sent",
        "purchase", "transferred"
    )

    fun parseForNotification(
        context: Context,
        sender: String,
        body: String,
        receivedAtMs: Long = System.currentTimeMillis()
    ): NativeParsedTx? {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val autoTracking = prefs.getBoolean("flutter.auto_tracking_enabled", true)
        if (!autoTracking) return null

        val lower = body.lowercase(Locale.ROOT)
        for (kw in alwaysIgnoreKeywords) {
            if (containsPhrase(lower, kw)) return null
        }
        if (!hasSettledTransaction(body, lower)) {
            for (kw in footerIgnoreKeywords) {
                if (containsPhrase(lower, kw)) return null
            }
        }
        // Do not notify for a sender the user disabled, and do not
        // re-notify an SMS Dart already processed (duplicate carrier SMS).
        if (isSenderDisabledInDb(context, sender)) return null
        if (isAlreadyProcessedInDb(context, sender, body, receivedAtMs)) return null

        val senderUpper = sender.uppercase(Locale.ROOT)
        val knownSender = defaultSenderCodes.any { senderUpper.contains(it) } ||
            isEnabledSenderInDb(context, sender)
        val looksFinancial = lower.contains("a/c") ||
            lower.contains("acct") ||
            lower.contains("account") ||
            lower.contains("card") ||
            lower.contains("upi") ||
            lower.contains("imps") ||
            lower.contains("neft") ||
            lower.contains("rtgs")

        if (!knownSender && !looksFinancial) return null

        val balMatch = balanceRegex.find(body)
        val bodyWithoutBalance = if (balMatch != null) {
            body.replaceFirst(balMatch.value, " ")
        } else {
            body
        }

        val amountMatch = extractAmountMatch(bodyWithoutBalance)
            ?: amountAfterActionRegex.find(bodyWithoutBalance)
            ?: return null

        val amount = amountMatch.groupValues[1].replace(",", "").toDoubleOrNull() ?: return null
        if (amount <= 0.0) return null

        val detectRefunds = prefs.getBoolean("flutter.detect_refunds", true)
        val detectTransfers = prefs.getBoolean("flutter.detect_transfers", true)

        val isIncome: Boolean
        val actionLabel: String
        when {
            anyWord(lower, refundKeywords) -> {
                isIncome = true
                actionLabel = if (detectRefunds) "refunded" else "credited"
            }
            anyWord(lower, transferKeywords) -> {
                isIncome = false
                actionLabel = if (detectTransfers) "transferred" else "debited"
            }
            anyWord(lower, debitKeywords) -> {
                isIncome = false
                actionLabel = "debited"
            }
            anyWord(lower, creditKeywords) -> {
                isIncome = true
                actionLabel = "credited"
            }
            else -> return null
        }

        val merchant = extractMerchant(body)
        val currencyFormat = prefs.getString("flutter.currency_format", "indian") ?: "indian"
        val formattedAmount = formatInr(amount, currencyFormat == "intl")
        val title = if (merchant != null) {
            merchant
        } else if (isIncome) {
            "Amount Credited"
        } else {
            "Amount Debited"
        }
        return NativeParsedTx(
            title = title,
            message = "$formattedAmount $actionLabel"
        )
    }

    private fun hasSettledTransaction(body: String, lower: String): Boolean {
        val conditional = listOf(
            "to be debited", "to be credited", "will be debited",
            "will be credited", "about to be"
        )
        if (conditional.any { lower.contains(it) }) return false
        if (!anyWord(lower, settledVerbs)) return false
        val balMatch = balanceRegex.find(body)
        val withoutBalance = if (balMatch != null) {
            body.replaceFirst(balMatch.value, " ")
        } else {
            body
        }
        return amountRegex.containsMatchIn(withoutBalance) ||
            amountAfterActionRegex.containsMatchIn(withoutBalance)
    }

    private fun extractAmountMatch(body: String): MatchResult? {
        val matches = amountRegex.findAll(body).toList()
        if (matches.isEmpty()) return null
        if (matches.size == 1) return matches.first()
        val lower = body.lowercase(Locale.ROOT)
        val verbPositions = mutableListOf<Int>()
        for (verb in settledVerbs) {
            for (m in Regex("\\b$verb\\b").findAll(lower)) {
                verbPositions.add(m.range.first)
            }
        }
        val penaltyWords = listOf(
            "limit", "fee", "charge", "charges",
            "minimum due", "total due", "outstanding"
        )
        var best: MatchResult? = null
        var bestScore = Int.MAX_VALUE
        for (match in matches) {
            var score = if (verbPositions.isEmpty()) {
                0
            } else {
                verbPositions.minOf { kotlin.math.abs(it - match.range.first) }
            }
            val windowStart = maxOf(0, match.range.first - 48)
            val before = lower.substring(windowStart, match.range.first)
            if (penaltyWords.any { before.contains(it) }) score += 100000
            if (score < bestScore) {
                bestScore = score
                best = match
            }
        }
        return best
    }

    private fun openAppDb(context: Context): SQLiteDatabase? {
        return try {
            val file = context.getDatabasePath("paisa_flow_offline.db")
            if (file == null || !file.exists()) {
                null
            } else {
                SQLiteDatabase.openDatabase(
                    file.absolutePath,
                    null,
                    SQLiteDatabase.OPEN_READONLY
                )
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun senderStateInDb(context: Context, sender: String): Pair<Boolean, Boolean> {
        var matchedEnabled = false
        var matchedDisabled = false
        val db = openAppDb(context) ?: return Pair(false, false)
        try {
            db.rawQuery("SELECT sender_code, is_enabled FROM bank_senders", null).use { cursor ->
                val senderUpper = sender.uppercase(Locale.ROOT)
                while (cursor.moveToNext()) {
                    val code = cursor.getString(0)?.uppercase(Locale.ROOT) ?: continue
                    if (code.isNotEmpty() && senderUpper.contains(code)) {
                        if (cursor.getInt(1) == 0) matchedDisabled = true else matchedEnabled = true
                    }
                }
            }
        } catch (_: Exception) {
            return Pair(false, false)
        } finally {
            db.close()
        }
        return Pair(matchedEnabled, matchedDisabled)
    }

    private fun isEnabledSenderInDb(context: Context, sender: String): Boolean =
        senderStateInDb(context, sender).first

    private fun isSenderDisabledInDb(context: Context, sender: String): Boolean =
        senderStateInDb(context, sender).second

    private fun isAlreadyProcessedInDb(
        context: Context,
        sender: String,
        body: String,
        receivedAtMs: Long
    ): Boolean {
        val db = openAppDb(context) ?: return false
        return try {
            val windowMs = 10 * 60 * 1000L
            db.rawQuery(
                "SELECT 1 FROM processed_sms WHERE body_fingerprint = ? " +
                    "AND received_at_ms BETWEEN ? AND ? LIMIT 1",
                arrayOf(
                    bodyFingerprint(sender, body),
                    (receivedAtMs - windowMs).toString(),
                    (receivedAtMs + windowMs).toString()
                )
            ).use { cursor -> cursor.moveToFirst() }
        } catch (_: Exception) {
            false
        } finally {
            db.close()
        }
    }

    // Must stay identical to SmsParserEngine.computeBodyFingerprint.
    private fun bodyFingerprint(sender: String, body: String): String {
        val payload = normalizeSender(sender) + "|" +
            body.replace(Regex("\\s+"), " ").trim().lowercase(Locale.ROOT)
        var h1 = 0x811c9dc5L
        var h2 = 0x9e3779b9L
        for (ch in payload) {
            val code = ch.code.toLong()
            h1 = h1 xor code
            h1 = (h1 * 0x01000193L) and 0xFFFFFFFFL
            h2 = ((h2 shl 5) + h2 + code) and 0xFFFFFFFFL
        }
        return "fp_" + h1.toString(16).padStart(8, '0') + "_" +
            h2.toString(16).padStart(8, '0')
    }

    private fun normalizeSender(sender: String): String {
        var s = sender.trim().uppercase(Locale.ROOT).replace(Regex("\\s+"), "")
        if (s.isEmpty()) return ""
        s = s.replaceFirst(Regex("^[A-Z]{2}[-_](?=.{3,})"), "")
        val suffix = Regex("^(.{3,})[-_][STPG]$").find(s)
        if (suffix != null) s = suffix.groupValues[1]
        return s
    }

    private fun extractMerchant(body: String): String? {
        for (match in merchantRegex.findAll(body)) {
            val candidate = match.groupValues[1].trim()
            if (!isInvalidMerchant(candidate)) {
                val cleaned = if (candidate.contains("@")) {
                    candidate.substringBefore("@").replace(".", " ")
                } else {
                    candidate
                }
                return titleCase(cleaned)
            }
        }
        val vpa = vpaRegex.find(body)
        if (vpa != null) {
            return titleCase(vpa.groupValues[1].replace(".", " "))
        }
        return null
    }

    private fun isInvalidMerchant(candidate: String): Boolean {
        val lower = candidate.lowercase(Locale.ROOT).trim()
        if (lower.isEmpty()) return true
        if (Regex("""^(a/c|acct|account|card|xx|\*+|\d+)""", RegexOption.IGNORE_CASE).containsMatchIn(candidate)) {
            return true
        }
        if (Regex("""\b(a/c|acct|account|card|bank)\b""", RegexOption.IGNORE_CASE).containsMatchIn(candidate)) {
            return true
        }
        val invalid = listOf(
            "help", "helpline", "helpdesk", "support", "customer care", "care",
            "toll free", "tollfree", "info", "query", "queries", "transaction",
            "txn", "alert", "sms", "message", "bank", "branch", "atm", "pos"
        )
        return invalid.any {
            lower == it || lower.startsWith("$it ") || lower.endsWith(" $it")
        }
    }

    private fun titleCase(input: String): String {
        return input.split(Regex("""\s+"""))
            .filter { it.isNotEmpty() }
            .joinToString(" ") { w ->
                if (w.length <= 2) w.uppercase(Locale.ROOT)
                else w[0].uppercaseChar() + w.substring(1).lowercase(Locale.ROOT)
            }
    }

    private fun anyWord(text: String, keywords: List<String>): Boolean =
        keywords.any { containsPhrase(text, it) }

    private fun containsPhrase(text: String, phrase: String): Boolean {
        val escaped = Regex.escape(phrase)
        return Regex("""\b$escaped\b""", RegexOption.IGNORE_CASE).containsMatchIn(text)
    }

    private fun formatInr(amount: Double, intl: Boolean): String {
        val paise = (amount * 100.0).roundToLong()
        val hasFraction = (paise % 100L) != 0L
        val locale = if (intl) Locale.US else Locale("en", "IN")
        val formatter = NumberFormat.getNumberInstance(locale).apply {
            minimumFractionDigits = if (hasFraction) 2 else 0
            maximumFractionDigits = if (hasFraction) 2 else 0
        }
        return "₹${formatter.format(paise / 100.0)}"
    }
}
