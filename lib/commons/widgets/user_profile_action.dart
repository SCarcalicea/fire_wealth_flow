import 'package:fire_wealth_flow/screen/main_screen/i18n/localizations.dart';
import 'package:fire_wealth_flow/screen/main_screen/i18n/main_screen_key_words.dart';
import 'package:fire_wealth_flow/theme/theme_switcher.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

class UserProfileAction extends StatelessWidget {
  const UserProfileAction({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    MainScreenLocalizations localizations = MainScreenLocalizations.of(context)!;

    return IconButton(
        icon: const Icon(Icons.person),
        color: Colors.black,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<ProfileScreen>(
              builder: (context) => ProfileScreen(
                appBar: AppBar(
                  title: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(localizations.translate(MainScreenKeyWords.fireUserProfileTitle)),
                  ),
                  centerTitle: true,
                ),
                providers: [
                  EmailAuthProvider(),
                ],
                actions: [
                  SignedOutAction((context) {
                    FirebaseAuth.instance.signOut();
                    Navigator.of(context).pop();
                  })
                ],
                showUnlinkConfirmationDialog: true,
                showDeleteConfirmationDialog: true,
                children: const [
                  Divider(),
                  ThemeSwitcher(),
                  Divider(),
                ],
              ),
            ),
          );
        });
  }
}
