import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../app/scope.dart';

/// Gizlilik politikası. Metin uygulamayla gelir; çevrimdışı okunur. Aynı metnin web sayfası
/// `tool/make_privacy.dart` ile üretilir.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final text = Theme.of(context).textTheme;
    final date = DateFormat.yMMMMd(Localizations.localeOf(context).toString()).format(DateTime.parse(kPolicyDate));
    return Scaffold(
      appBar: AppBar(title: Text(l.policyTitle)),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.policyDate(date), style: text.bodySmall),
            for (final (title, body) in policySections(l)) ...[
              const SizedBox(height: 20),
              Semantics(header: true, child: Text(title, style: text.titleMedium)),
              const SizedBox(height: 6),
              Text(body),
            ],
          ],
        ),
      ),
    );
  }
}

/// [kPolicyKeys] ile aynı sıra (test eşitliği denetler).
List<(String, String)> policySections(AppLocalizations l) => [
  (l.policySummaryTitle, l.policySummaryBody),
  (l.policyPhotosTitle, l.policyPhotosBody),
  (l.policyStorageTitle, l.policyStorageBody),
  (l.policySharingTitle, l.policySharingBody),
  (l.policyPurchaseTitle, l.policyPurchaseBody),
  (l.policyWebTitle, l.policyWebBody),
  (l.policyRightsTitle, l.policyRightsBody),
  (l.policyContactTitle, kSupportContact.isEmpty ? l.policyContactStore : l.policyContactMail(kSupportContact)),
];
