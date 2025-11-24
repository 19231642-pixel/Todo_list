import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/todo/presentation/todo_detail_screen.dart';
import '../features/todo/presentation/todo_list_screen.dart';
import '../features/todo/presentation/todo_form_screen.dart';

GoRouter buildRouter(AuthController auth) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: auth, // listen perubahan login/logout
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final goingToLogin = state.uri.path == '/login';

      if (!loggedIn && !goingToLogin) {
        return '/login';
      }
      if (loggedIn && goingToLogin) {
        return '/todos';
      }
      return null;
    },

    routes: [
      // ==============================
      // LOGIN
      // ==============================
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // ==============================
      // TODOS LIST
      // ==============================
      GoRoute(
        path: '/todos',
        builder: (context, state) => const TodoListScreen(),
      ),

      // ==============================
      // CREATE
      // ==============================
      GoRoute(
        path: '/todos/new',
        builder: (context, state) => const TodoFormScreen(),
      ),

      // ==============================
      // EDIT
      // ==============================
      GoRoute(
        path: '/todos/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          if (id == null) {
            return const Scaffold(
              body: Center(child: Text("ID tidak valid")),
            );
          }

          return TodoFormScreen(todoId: id);
        },
      ),

      // ==============================
      // DETAIL
      // ==============================
      GoRoute(
        path: '/todos/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');

          if (id == null) {
            return const Scaffold(
              body: Center(child: Text("Tugas tidak ditemukan")),
            );
          }

          return TodoDetailScreen(id: id);
        },
      ),
    ],
  );
}
