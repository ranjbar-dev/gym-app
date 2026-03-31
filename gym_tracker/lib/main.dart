import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'database/database_helper.dart';
import 'database/program_dao.dart';
import 'database/gym_log_dao.dart';
import 'database/running_log_dao.dart';
import 'providers/program_provider.dart';
import 'providers/gym_log_provider.dart';
import 'providers/running_log_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final dbHelper = DatabaseHelper.instance;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProgramProvider(ProgramDao(dbHelper)),
        ),
        ChangeNotifierProvider(
          create: (_) => GymLogProvider(GymLogDao(dbHelper)),
        ),
        ChangeNotifierProvider(
          create: (_) => RunningLogProvider(RunningLogDao(dbHelper)),
        ),
      ],
      child: const GymTrackerApp(),
    ),
  );
}
