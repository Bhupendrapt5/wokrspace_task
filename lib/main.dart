import 'package:flutter/material.dart';
import 'package:team_workspace/app.dart';
import 'package:team_workspace/core/di/injection.dart';

void main() {
  configureDependencies();
  runApp(const App());
}
