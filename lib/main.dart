import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:team_workspace/app.dart';
import 'package:team_workspace/core/di/injection.dart';
import 'package:team_workspace/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  configureDependencies();
  runApp(const App());
}
