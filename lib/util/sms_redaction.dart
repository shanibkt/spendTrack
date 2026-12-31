/// Redacts sensitive digit sequences from an SMS body before it is stored
/// at rest (SQLite logs / transaction original SMS / backups).
///
/// Amounts, dates and short account suffixes stay readable; long digit
/// runs (OTP codes, full account numbers, phone numbers, long reference
/// numbers) are masked. The reference number itself is stored separately
/// in its own column, so nothing needed for dedupe is lost.
String redactSmsBody(String body) {
  return body.replaceAllMapped(RegExp(r'\d[\d\s-]{4,}\d'), (match) {
    final text = match.group(0)!;
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6) return text;
    // Keep amounts like 1,18,500 readable: comma-grouped numbers are money,
    // not identifiers.
    if (text.contains(',')) return text;
    return '••••${digits.substring(digits.length - 2)}';
  });
}
