import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/pages/settings_page.dart';
import 'package:flutter/material.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  // LOG OUT
  void logout() {
    // GET AUTH SERVICE
    final auth = AuthService();
    auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              // LOGO
              DrawerHeader(
                child: Center(
                  child: Icon(
                    Icons.message,
                    size: 50,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),

              // HOME LIST TILE
              Padding(
                padding: const EdgeInsets.only(left: 25.0),
                child: ListTile(
                  leading: Icon(
                    Icons.home,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text(
                    "H O M E",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
              ),

              // SETTINGS LIST TILE
              Padding(
                padding: const EdgeInsets.only(left: 25.0),
                child: ListTile(
                  leading: Icon(
                    Icons.settings,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: const Text(
                    "S E T T I N G S",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    // POP THE DRAWER
                    Navigator.pop(context);

                    // NAVIGATE TO SETTINGS PAGE
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SettingsPage()),
                    );
                  },
                ),
              ),
            ],
          ),

          // LOGOUT LIST TILE
          Padding(
            padding: const EdgeInsets.only(left: 25.0, bottom: 25.0),
            child: ListTile(
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text(
                "L O G O U T",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onTap: logout,
            ),
          ),
        ],
      ),
    );
  }
}
