import 'package:flutter/material.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({required this.child, required this.title, super.key});

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    ),
  );
}
