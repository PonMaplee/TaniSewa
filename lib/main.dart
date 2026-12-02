import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'services/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppDatabase.initDesktop();
  Intl.defaultLocale = 'id_ID';
  await initializeDateFormatting('id_ID');
  runApp(const TaniSewaApp());
}
