import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../presentation/screens/home_screen.dart';
import 'app_controller.dart';
import 'scope.dart';
import 'theme.dart';

export 'app_info.dart' show kAppVersion, kVersionText;

const supportedLanguageCodes = ['tr', 'en', 'de', 'es', 'pt'];

/// İlk açılışta cihaz dili; desteklenmiyorsa İngilizce.
Locale resolveLocale(List<Locale>? device) {
  for (final l in device ?? const <Locale>[]) {
    if (supportedLanguageCodes.contains(l.languageCode)) return Locale(l.languageCode);
  }
  return const Locale('en');
}

/// Uygulamanın yerelleştirme kaynakları; testler de aynılarını kullanır.
const kAppLocalizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

final _messenger = GlobalKey<ScaffoldMessengerState>();

/// Ekranların yakalamadığı depolama hatasını kullanıcıya bildirir.
void showStorageError() {
  final s = _messenger.currentState;
  if (s == null) return;
  s
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(s.context).errorStorage)));
}

/// Açılışta veriler okunamadığında gösterilir.
class StartupErrorApp extends StatefulWidget {
  const StartupErrorApp({super.key, required this.detail, required this.onRetry});
  final String detail;
  final Future<void> Function() onRetry;

  @override
  State<StartupErrorApp> createState() => _StartupErrorAppState();
}

class _StartupErrorAppState extends State<StartupErrorApp> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: kAppLocalizationsDelegates,
    localeListResolutionCallback: (device, supported) => resolveLocale(device),
    home: Builder(
      builder: (context) {
        final l = AppLocalizations.of(context);
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    Text(l.startupError, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(widget.detail, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              await widget.onRetry();
                              if (mounted) setState(() => _busy = false);
                            },
                      child: Text(l.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class KanavellaApp extends StatelessWidget {
  const KanavellaApp({super.key, required this.controller, this.home});

  final AppController controller;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => MaterialApp(
          scaffoldMessengerKey: _messenger,
          onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: controller.themeMode,
          locale: controller.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationsDelegates,
          localeListResolutionCallback: (device, supported) => resolveLocale(device),
          home: home ?? const HomeScreen(),
        ),
      ),
    );
  }
}
