import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'l10n/app_localizations.dart';
import 'src/data/supabase_client.dart';
import 'src/data/repositories.dart';
import 'src/design/theme.dart';
import 'src/navigation/app_router.dart';

/// Install the two Flutter error handlers before anything that can throw.
void _installErrorHandlers() {
  FlutterError.onError = (FlutterErrorDetails details) {
    try {
      FlutterError.presentError(details);
    } catch (_) {
      // The crash logger itself must never throw.
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    try {
      if (kDebugMode) {
        debugPrint('Uncaught async error: $error\n$stack');
      }
    } catch (_) {
      // Never let an error handler throw.
    }
    return true;
  };
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  String? startupError;
  try {
    await SupabaseConnector.initialize();
  } on Exception catch (error) {
    startupError = error.toString();
  }

  runApp(
    ProviderScope(
      overrides: [
        // Start listening to Supabase auth state changes so the router guard
        // and UI stay in sync across sessions.
        authStateSubscriptionProvider,
      ],
      child: MyApp(startupError: startupError),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({this.startupError, super.key});

  final String? startupError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    if (startupError != null) {
      return MaterialApp.router(
        routerConfig: router,
        title: 'RailBondhu',
        theme: buildRBTheme(Brightness.light),
        darkTheme: buildRBTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          flutter_localizations.GlobalWidgetsLocalizations.delegate,
          cupertino.GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        restorationScopeId: 'railbondhu',
        builder: (context, child) =>
            _StartupErrorScreen(message: startupError!),
      );
    }

    return MaterialApp.router(
      routerConfig: router,
      title: 'RailBondhu',
      theme: buildRBTheme(Brightness.light),
      darkTheme: buildRBTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        flutter_localizations.GlobalWidgetsLocalizations.delegate,
        cupertino.GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      restorationScopeId: 'railbondhu',
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(
            'Configuration error\n$message',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}
