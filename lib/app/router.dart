import 'package:go_router/go_router.dart';
import '../features/tasks/presentation/home_screen.dart';
import '../features/tasks/presentation/task_detail_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'tasks/:id',
          builder: (_, state) =>
              TaskDetailScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
