import 'package:flutter/material.dart';
import 'package:team_workspace/core/theme/app_sizes.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({required this.child, required this.title, super.key});

  final Widget child;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Padding(
      padding: EdgeInsets.all(AppSizes.lg),
      child: Center(child: child),
    ),
  );
}
