import 'package:flutter/material.dart';
import 'package:new_chatapp/core/theme.dart';

class AuthButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const AuthButton({Key? key, required this.text, required this.onPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
          backgroundColor: DefaultColors.buttonColor,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25)
          ),
          padding: EdgeInsets.symmetric(vertical: 15)
      ),
      child: Text(
        'Login',
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}
