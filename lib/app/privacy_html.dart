import 'dart:convert';

import 'app_info.dart';

const _langs = {'en': 'English', 'tr': 'Türkçe', 'de': 'Deutsch', 'es': 'Español', 'pt': 'Português'};

/// Gizlilik politikasının web sayfası. ARB metinlerinden üretilir; [read] depo köküne göre dosya okur.
/// Uygulama kullanmaz (derlemeye girmez); tool/make_privacy.dart ve test kullanır.
String buildPrivacyHtml(String Function(String path) read) {
  const esc = HtmlEscape(HtmlEscapeMode.element);
  final out = StringBuffer('''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Kanavella · Privacy policy</title>
  <link rel="icon" type="image/png" href="favicon.png">
  <style>
    :root { color-scheme: light dark; --bg: #FFF8F0; --fg: #2B2325; --accent: #8E3B57; --line: #E3D3CC; }
    @media (prefers-color-scheme: dark) { :root { --bg: #1F1A1B; --fg: #F1E6E3; --accent: #F0AFC0; --line: #4A3F41; } }
    body { margin: 0; background: var(--bg); color: var(--fg); font: 17px/1.6 system-ui, sans-serif; }
    main { max-width: 42rem; margin: 0 auto; padding: 2rem 1.25rem 4rem; }
    nav { display: flex; flex-wrap: wrap; gap: .25rem 1.25rem; padding-bottom: 1rem; border-bottom: 1px solid var(--line); }
    a { color: var(--accent); display: inline-block; padding: .35rem 0; }
    section { padding: 2rem 0; border-bottom: 1px solid var(--line); }
    h1 { font-size: 1.7rem; line-height: 1.25; margin: 0 0 .25rem; }
    h2 { font-size: 1.1rem; margin: 1.6rem 0 .25rem; }
    p { margin: 0; }
    .date { font-size: .9rem; }
  </style>
</head>
<body>
<main>
  <nav>
''');
  for (final e in _langs.entries) {
    out.writeln('    <a href="#${e.key}" lang="${e.key}">${e.value}</a>');
  }
  out.writeln('  </nav>');
  for (final lang in _langs.keys) {
    final arb = jsonDecode(read('lib/l10n/app_$lang.arb')) as Map<String, Object?>;
    String t(String key) => esc.convert(arb[key]! as String);
    out
      ..writeln('  <section id="$lang" lang="$lang">')
      ..writeln('    <h1>Kanavella · ${t('policyTitle')}</h1>')
      ..writeln('    <p class="date">${t('policyDate').replaceAll('{date}', kPolicyDate)}</p>');
    for (final (title, body) in kPolicyKeys) {
      out
        ..writeln('    <h2>${t(title)}</h2>')
        ..writeln('    <p>${t(body).replaceAll('{contact}', esc.convert(kSupportContact))}</p>');
    }
    out.writeln('  </section>');
  }
  out.write('</main>\n</body>\n</html>\n');
  return out.toString();
}
