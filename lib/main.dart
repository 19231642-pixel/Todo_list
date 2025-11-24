import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'common/utils/notification_helper.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/todo/application/todo_controller.dart';
import 'features/todo/domain/todo.dart';
import 'features/todo/infrastructure/todo_db.dart';
import 'features/todo/infrastructure/todo_dao.dart';
import 'features/todo/infrastructure/todo_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());
  
  await initializeDateFormatting('id_ID', null);
  await NotificationHelper.init();

  final db = TodoDB.instance;
  final dao = TodoDao(db);
  final repo = TodoRepository(dao);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => TodoController(repo)),
      ],
      child: const _RootApp(),
    ),
  );
}

class _RootApp extends StatelessWidget {
  const _RootApp();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final router = buildRouter(auth);
    return MaterialApp.router(
      title: 'Todo (Hive)',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
    );
  }
}