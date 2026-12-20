import 'package:flutter/widgets.dart';

import '../l10n/gen/app_localizations.dart';
import 'app_controller.dart';

/// Uygulama denetleyicisine erişim.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child}) : super(notifier: controller);

  static AppController of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppController read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}
