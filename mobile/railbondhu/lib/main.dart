import 'package:material_ui/material_ui.dart'
    hide GlobalMaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'src/data/supabase_client.dart';
import 'src/design/theme.dart';
import 'src/navigation/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseConnector.initialize().then((_) {
    runApp(const ProviderScope(child: MyApp()));
  });
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      routerConfig: router,
      title: 'RailBondhu',
      theme: buildRBTheme(Brightness.light),
      darkTheme: buildRBTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      restorationScopeId: 'railbondhu',
    );
  }
}
