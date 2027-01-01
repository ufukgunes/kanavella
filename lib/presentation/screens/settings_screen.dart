import 'package:material_ui/material_ui.dart';

import '../../app/app.dart';
import '../../app/scope.dart';
import '../../catalog/demo_catalog.dart';
import '../../domain/fabric.dart';
import '../widgets/common.dart';
import '../widgets/paywall.dart';
import 'backup_screen.dart';
import 'privacy_screen.dart';

const _languageNames = {'tr': 'Türkçe', 'en': 'English', 'de': 'Deutsch', 'es': 'Español', 'pt': 'Português'};

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = context.l;
    final title = Theme.of(context).textTheme.titleMedium;
    return PurchaseNoticeListener(
      child: Scaffold(
        appBar: AppBar(title: Text(l.settingsTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.language, style: title),
            const SizedBox(height: 6),
            DropdownButton<String?>(
              isExpanded: true,
              value: app.locale?.languageCode,
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l.systemLanguage)),
                for (final c in supportedLanguageCodes) DropdownMenuItem<String?>(value: c, child: Text(_languageNames[c] ?? c)),
              ],
              onChanged: (v) => app.setLocale(v == null ? null : Locale(v)),
            ),
            const SizedBox(height: 16),
            Text(l.appearance, style: title),
            const SizedBox(height: 6),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
              ],
              selected: {app.themeMode},
              onSelectionChanged: (s) => app.setThemeMode(s.first),
            ),
            const SizedBox(height: 16),
            Text(l.units, style: title),
            const SizedBox(height: 6),
            SegmentedButton<LengthUnit>(
              segments: [
                ButtonSegment(value: LengthUnit.cm, label: Text(l.unitCm)),
                ButtonSegment(value: LengthUnit.inch, label: Text(l.unitInch)),
              ],
              selected: {app.unit},
              onSelectionChanged: (s) => app.setUnit(s.first),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.keepScreenOn),
              subtitle: Text(l.keepScreenOnHint),
              value: app.keepScreenOn,
              onChanged: app.setKeepScreenOn,
            ),
            const Divider(height: 32),
            Text(l.proStatus, style: title),
            const SizedBox(height: 6),
            Card(
              child: ListTile(
                leading: Icon(app.isPro ? Icons.star : Icons.star_outline),
                title: Text(app.isPro ? l.proActive : l.freeVersion),
                subtitle: app.entitlement.test ? Text(l.testStoreLabel) : (app.entitlement.pending ? Text(l.purchasePending) : null),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (!app.isPro)
                  FilledButton(
                    onPressed: () => showPaywall(context, reasons: const []),
                    child: Text(l.paywallTitle),
                  ),
                if (app.canPurchaseHere) TextButton.icon(onPressed: app.restorePurchases, icon: const Icon(Icons.restore), label: Text(l.restorePurchases)),
              ],
            ),
            const Divider(height: 32),
            Text(l.backupScreenTitle, style: title),
            const SizedBox(height: 6),
            Text(l.backupAllIntro),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackupScreen())),
                icon: const Icon(Icons.backup_outlined),
                label: Text(l.menuBackupAll),
              ),
            ),
            const Divider(height: 32),
            Text(l.privacy, style: title),
            const SizedBox(height: 6),
            Text(l.privacyText),
            const SizedBox(height: 6),
            Text(l.deviceOnlyNote, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen())),
                icon: const Icon(Icons.privacy_tip_outlined),
                label: Text(l.policyTitle),
              ),
            ),
            const Divider(height: 32),
            Text(l.catalogSources, style: title),
            const SizedBox(height: 6),
            Card(
              child: ListTile(
                title: Text('${kDemoCatalogInfo.brand} · ${kDemoCatalogInfo.version}'),
                subtitle: Text(l.demoCatalogSource(demoCatalog.threads.length, kDemoCatalogInfo.sourceDate)),
              ),
            ),
            const SizedBox(height: 6),
            Text(l.fontSource, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => showLicensePage(context: context, applicationName: l.appTitle, applicationVersion: kVersionText),
              child: Text(l.licenses),
            ),
            const SizedBox(height: 12),
            Text('${l.appTitle} $kVersionText', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
