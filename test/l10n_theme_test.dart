import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kanavella/app/theme.dart';
import 'package:kanavella/l10n/gen/app_localizations.dart';
import 'package:kanavella/pattern_engine/color_science.dart';
import 'package:kanavella/pattern_engine/pixel_font.dart';
import 'package:material_ui/material_ui.dart';

Map<String, Object?> _arb(String lang) => (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map).cast<String, Object?>();

Set<String> _placeholders(String s) => RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

int _rgb(Color c) => c.toARGB32() & 0xFFFFFF;

void main() {
  group('K16 yerelleştirme', () {
    const langs = ['en', 'tr', 'de', 'es', 'pt'];
    final en = _arb('en');
    final keys = en.keys.where((k) => !k.startsWith('@')).toSet();

    for (final lang in langs.skip(1)) {
      test('$lang: tüm anahtarlar var, yer tutucular aynı, boş metin yok', () {
        final m = _arb(lang);
        final mk = m.keys.where((k) => !k.startsWith('@')).toSet();
        expect(keys.difference(mk), isEmpty, reason: 'eksik anahtarlar');
        expect(mk.difference(keys), isEmpty, reason: 'fazla anahtarlar');
        for (final k in keys) {
          final v = m[k] as String;
          expect(v.trim(), isNotEmpty, reason: k);
          expect(_placeholders(v), _placeholders(en[k] as String), reason: '$lang/$k yer tutucu');
        }
      });
    }

    // gen-l10n, "@anahtar" verisi olmayan metinlerde parametreleri alfabetik sıralar;
    // sizeLabel(h, w) gibi imzalar değerleri sessizce yer değiştiriyordu.
    test('çok yer tutuculu metinlerde parametre sırası metindeki sırayla aynı', () {
      final gen = File('lib/l10n/gen/app_localizations.dart').readAsStringSync();
      var checked = 0;
      for (final k in keys) {
        final names = <String>[];
        for (final m in RegExp(r'\{(\w+)\}').allMatches(en[k] as String)) {
          if (!names.contains(m.group(1))) names.add(m.group(1)!);
        }
        if (names.length < 2) continue;
        final sig = RegExp('String $k\\(([^)]*)\\);').firstMatch(gen);
        expect(sig, isNotNull, reason: k);
        final params = sig!.group(1)!.split(',').map((p) => p.trim().split(' ').last).toList();
        expect(params, names, reason: '$k parametre sırası');
        checked++;
      }
      expect(checked, greaterThanOrEqualTo(12));
    });

    test('boyut genişlik × yükseklik, revizyon "neden · tarih" sırasıyla yazılır', () {
      final l = lookupAppLocalizations(const Locale('en'));
      expect(l.sizeLabel(60, 40), '60 × 40 stitches');
      expect(l.actualSize('15.24', '10.16', 'cm'), 'Actual: 15.24 × 10.16 cm');
      expect(l.revisionReason('Edit', '18.12.2026'), 'Edit · 18.12.2026');
      expect(lookupAppLocalizations(const Locale('tr')).sizeLabel(84, 56), '84 × 56 ilmek');
    });

    test('tekil/çoğul: 1 revizyon ve 1 şema sayfası doğru yazılır (beş dil)', () {
      final en = lookupAppLocalizations(const Locale('en'));
      expect(en.backupContents(1), startsWith('Contains: 1 revision,'));
      expect(en.backupContents(3), startsWith('Contains: 3 revisions,'));
      expect(en.pdfContents(1), contains('and 1 chart page.'));
      expect(en.pdfContents(6), contains('and 6 chart pages.'));
      expect(lookupAppLocalizations(const Locale('de')).backupContents(1), startsWith('Enthält: 1 Version,'));
      expect(lookupAppLocalizations(const Locale('es')).pdfContents(1), contains('1 página del diseño.'));
      expect(lookupAppLocalizations(const Locale('pt')).backupContents(2), startsWith('Contém: 2 revisões,'));
      expect(lookupAppLocalizations(const Locale('tr')).pdfContents(1), contains('1 şema sayfası.'));
    });

    test('dil adları ve özel harfler piksel yazı tipinde desteklenir', () {
      for (final s in ['Türkçe ŞĞÜÖÇİı', 'Größe Äß', 'España ñ ¿¡', 'Ação ãõâê', '17.12.2026', 'Ayşe ♥ Ali']) {
        expect(unsupportedChars(s), isEmpty, reason: s);
      }
    });
  });

  group('K16 kontrast', () {
    for (final b in Brightness.values) {
      test('$b tema metin kontrastı ≥ 4.5', () {
        final t = buildTheme(b);
        final cs = t.colorScheme;
        final pairs = {
          'onSurface/surface': (cs.onSurface, cs.surface),
          'onPrimary/primary': (cs.onPrimary, cs.primary),
          'onSecondary/secondary': (cs.onSecondary, cs.secondary),
          'onError/error': (cs.onError, cs.error),
          'onSurfaceVariant/surface': (cs.onSurfaceVariant, cs.surface),
          'onErrorContainer/errorContainer (uyarı kutusu)': (cs.onErrorContainer, cs.errorContainer),
          'onSurface/surfaceContainerHighest (bilgi kutusu)': (cs.onSurface, cs.surfaceContainerHighest),
        };
        for (final e in pairs.entries) {
          final ratio = contrastRatio(_rgb(e.value.$1), _rgb(e.value.$2));
          expect(ratio, greaterThanOrEqualTo(4.5), reason: '${e.key} = ${ratio.toStringAsFixed(2)}');
        }
      });
    }
  });
}
