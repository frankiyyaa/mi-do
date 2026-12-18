import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'features/tasks/data/local_task_repository.dart';
import 'features/tasks/presentation/tasks_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(LocalTaskRepository(preferences)),
      ],
      child: const MiDo(),
    ),
  );
}

class MiDo extends StatelessWidget {
  const MiDo({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'mi-do',
    debugShowCheckedModeBanner: false,
    theme: theme,
    routerConfig: router,
  );
}
