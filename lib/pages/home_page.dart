import 'package:chat_app/components/my_drawer.dart';
import 'package:chat_app/components/user_tile.dart';
import 'package:chat_app/pages/chat_page.dart';
import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/services/chat/chat_service.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  // CHAT AND AUTH SERVICES
  final ChatService _chatservice = ChatService();
  final AuthService _authservice = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text("Home"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      drawer: MyDrawer(),
      body: _buildUserList(),
    );
  }

  // BUILD USER LIST EXCEPT FOR THE CURRENT LOGGED IN USER
  Widget _buildUserList() {
    return StreamBuilder(
      stream: _chatservice.getUsersStream(),
      builder: (context, snapshot) {
        // ERROR HANDLING
        if (snapshot.hasError) {
          return const Text("Error occurred");
        }

        // LOADING STATE
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: const CircularProgressIndicator());
        }

        // RETURN LIST VIEW OF USERS
        return ListView(
          children: snapshot.data!
              .map<Widget>((userData) => _buildUserListItem(userData, context))
              .toList(),
        );
      },
    );
  }

  // BUILD INDIVIDUAL LIST TILE FOR EACH USER
  Widget _buildUserListItem(
    Map<String, dynamic> userData,
    BuildContext context,
  ) {
    // DISPLAY ALL USERS EXCEPT CURRENT USER
    if (userData["email"] != _authservice.getCurrentUser()!.email) {
      return UserTile(
        text: userData["email"],
        onTap: () {
          // TAP ON A USER --> GO TO CHAT PAGE
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatPage(
                receiverEmail: userData["email"],
                receiverID: userData["uid"],
              ),
            ),
          );
        },
      );
    } else {
      return Container();
    }
  }
}
