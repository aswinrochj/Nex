String? Function(String?) requiredText(String field) =>
    (value) => (value ?? '').trim().isEmpty ? '$field is required' : null;

/// Accepts an empty value, or a web address with or without `https://`.
String? optionalUrl(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return null;
  return parseWebUrl(text) == null ? 'Enter a valid web address' : null;
}

/// Parses a web address, adding `https://` if there is no scheme. Returns null
/// for anything that is not http or https, so links cannot launch other apps.
Uri? parseWebUrl(String text) {
  final trimmed = text.trim();
  if (trimmed.contains(RegExp(r'\s'))) return null;
  final uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  if (uri == null || !{'http', 'https'}.contains(uri.scheme)) return null;
  return uri.host.contains('.') && !uri.host.endsWith('.') ? uri : null;
}

/// The trimmed text, or null if there is none.
String? blankToNull(String text) => text.trim().isEmpty ? null : text.trim();
