import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/main_screen_key_words.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:flutter/material.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:provider/provider.dart';

import '../../../navigation/navigation_controller.dart';
import '../screen_state/auth_state.dart';
import 'initial_settings.dart';

class Authentication extends StatefulWidget {
  const Authentication({super.key});

  @override
  State<Authentication> createState() => _AuthenticationState();
}

class _AuthenticationState extends State<Authentication> {
  @override
  Widget build(BuildContext context) {
    final providers = [EmailAuthProvider()];
    MainScreenLocalizations localizations = MainScreenLocalizations.of(context)!;

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SignInScreen(
            providers: providers,
            headerBuilder: (context, constraints, shrinkOffset) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child:
                  Image(image: AssetImage('assets/logo.png')),
                ),
              );
            },
            subtitleBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: action == AuthAction.signIn
                    ? Text(localizations.translate(MainScreenKeyWords.logIn))
                    : Text(localizations.translate(MainScreenKeyWords.register)),
              );
            },
            footerBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(localizations.translate(MainScreenKeyWords.termsAndConditions),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              );
            },
            sideBuilder: (context, shrinkOffset) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 1,
                  child:
                  Image(image: AssetImage('assets/logo.png')),
                ),
              );
            },
          );
        } else {
          return Consumer<FireAuthState>(builder: (context, fireAuthState, _) {
            if (fireAuthState.userSettings == null) {
              return const InitialSettings();
            } else {
              return const NavigationController();
            }
          });
        }
      },
    );
  }
}