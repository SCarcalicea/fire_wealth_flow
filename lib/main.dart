import 'dart:ui';

import 'package:fire_wealth_flow/screen/debts/i18n/localizations_delegate.dart';
import 'package:fire_wealth_flow/screen/expenses/i18n/localizations_delegate.dart';
import 'package:fire_wealth_flow/screen/expenses/screen_state/expense_state.dart';
import 'package:fire_wealth_flow/screen/investments/i18n/localizations_delegate.dart';
import 'package:fire_wealth_flow/screen/investments/screen_state/investment_state.dart';
import 'package:fire_wealth_flow/screen/main_screen/firebase_i18n/firebase_delegate.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations_delegate.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen/authentication.dart';
import 'package:fire_wealth_flow/screen/main_screen/screen_state/auth_state.dart';
import 'package:fire_wealth_flow/screen/net_worth/i18n/localizations_delegate.dart';
import 'package:fire_wealth_flow/screen/net_worth/screen_state/asset_state.dart';
import 'package:fire_wealth_flow/theme/theme_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_ui_localizations/firebase_ui_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'navigation/page_content_builder_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
      MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => ThemeModel()),
            ChangeNotifierProvider(create: (context) => PageContentBuilderImpl()),
            ChangeNotifierProvider(create: (context) => FireAuthState()),
            ChangeNotifierProvider(create: (context) => AssetState()),
            ChangeNotifierProvider(create: (context) => InvestmentState()),
            ChangeNotifierProvider(create: (context) => IncomeExpensesState())
          ],
          builder: ((context, child) => const FireWealthFlow())
      )
  );
}

class FireWealthFlow extends StatelessWidget {
  const FireWealthFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'FIRE Wealth Flow PRO',
        theme: Provider.of<ThemeModel>(context).currentTheme,
        localeListResolutionCallback: (locales, supportedLocales) {
          for (Locale locale in locales!) {
            if (supportedLocales.any((element) => element.languageCode == locale.languageCode)) {
              return locale;
            }
          }
          return const Locale('en', 'US');
        },
        debugShowCheckedModeBanner: false,
        supportedLocales: const [
          Locale('en'), // English
          Locale('ro'), // Romanian
          Locale('fr'), // French
          Locale('es'), // Spanish
          Locale('de'), // German
          Locale('zh'), // Mandarin Chinese
          Locale('hi'), // Hindi
          Locale('bn'), // Bengali
        ],
        localizationsDelegates: [
          const MainScreenLocalizationsDelegate(),
          const DebtManagementLocalizationsDelegate(),
          const NetWorthLocalizationsDelegate(),
          const InvestmentsManagementLocalizationsDelegate(),
          const IncomeExpensesLocalizationsDelegate(),
          FlutterFireUIRoLocalizationsDelegate(),
          FormBuilderLocalizations.delegate,
          FirebaseUILocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate
        ],
        home: const SafeArea(child: Authentication())
    );
  }
}
