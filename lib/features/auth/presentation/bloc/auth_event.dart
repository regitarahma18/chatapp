import 'package:flutter/cupertino.dart';

@immutable
abstract class AuthEvent {}

class RegisterEvent extends AuthEvent {
  final String username;
  final String email;
  final String password;
  final String prodiId;
  final String role;

  RegisterEvent({
    required this.username,
    required this.email,
    required this.password,
    required this.prodiId,
    required this.role,
  });
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  LoginEvent({required this.email, required this.password});
}

// Tambahkan event baru ini
class LogoutEvent extends AuthEvent {}
