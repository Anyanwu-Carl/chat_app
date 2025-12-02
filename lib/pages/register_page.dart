import 'package:chat_app/services/auth/auth_service.dart';
import 'package:chat_app/components/my_button.dart';
import 'package:chat_app/components/my_text_field.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final void Function()? onTap;

  RegisterPage({super.key, required this.onTap});

  // REGISTER METHOD
  void register(BuildContext context) {
    // GET AUTH SERVICE
    final _auth = AuthService();

    // PASSWORD MATCH --> CREATE USER
    if (_passwordController.text == _confirmPasswordController.text) {
      try {
        _auth.signUpWithEmailPassword(
          _emailController.text,
          _passwordController.text,
        );
      } catch (e) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(title: Text(e.toString())),
        );
      }
    }
    // PASSWORD DON"T MATCH --> TELL USER TO FIX
    else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(title: Text("Password don't match!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // LOGO
            Icon(
              Icons.message,
              size: 60,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(height: 50),

            // CREATE AN ACCOUNT MESSAGE
            Text(
              "Let's Create an account for you",
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: 25),

            // EMAIL TEXTFIELD
            MyTextField(
              hintText: "Enter your email",
              obscureText: false,
              focusNode: FocusNode(),
              controller: _emailController,
            ),

            SizedBox(height: 15),

            // PASSWORD TEXTFIELD
            MyTextField(
              hintText: "Enter your password",
              obscureText: true,
              focusNode: FocusNode(),
              controller: _passwordController,
            ),
            SizedBox(height: 15),

            // CONFIRM PASSWORD TEXTFIELD
            MyTextField(
              hintText: "Confirm your password",
              obscureText: true,
              focusNode: FocusNode(),
              controller: _confirmPasswordController,
            ),

            // SIGN IN BUTTON
            MyButton(text: "Sign in", onTap: () => register(context)),

            // REGISTER NOW
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account?",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                SizedBox(width: 5),
                GestureDetector(
                  onTap: onTap,
                  child: Text(
                    "Login!",
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
