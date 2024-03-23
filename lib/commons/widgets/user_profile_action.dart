import 'package:fire_wealth_flow/theme/theme_switcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';

class UserProfileAction extends StatelessWidget {
  const UserProfileAction({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
        icon: const Icon(Icons.person),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute<ProfileScreen>(
              builder: (context) => ProfileScreen(
                appBar: AppBar(
                  title: const Text('F.I.R.E. User Profile'),
                  centerTitle: true,
                ),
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
