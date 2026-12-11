import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'layouts/views/school_admin_layout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const RamyaEduApp());
}

class RamyaEduApp extends StatelessWidget {
  const RamyaEduApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RamyaEdu School ERP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SchoolAdminLayout(),
    );
  }
}
