import 'package:flutter/material.dart';
import 'package:online_clinc/data/database_helper.dart';
import 'package:path/path.dart';
import '../LicenseService.dart';

final _usernameController = TextEditingController();
final _passwordController = TextEditingController();

Future<void> _handleLogin() async {
  final db = await DatabaseHelper().db;

  // Check if user exists in local SQLite
  List<Map> result = await db.query(
    'users',
    where: 'username = ? AND password = ?',
    whereArgs: [_usernameController.text, _passwordController.text],
  );

  if (result.isNotEmpty) {
    // Navigate to Dashboard on success
    Navigator.pushReplacementNamed(context as BuildContext, '/dashboard');
  } else {
    // Show error
    ScaffoldMessenger.of(
      context as BuildContext,
    ).showSnackBar(SnackBar(content: Text("Invalid Username or Password")));
  }
}
