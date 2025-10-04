/*
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'pages/home_page.dart';
import 'pages/add_note_page.dart';
import 'pages/settings_page.dart';



final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/add',
        name: 'addNote',
        builder: (context, state) => const AddNotePage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}); */

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:go_router/go_router.dart';
import 'pages/home_page.dart';
import 'pages/add_note_page.dart';
import 'pages/settings_page.dart';
import 'pages/note_detail_page.dart';

part 'app_router.g.dart';

@riverpod
GoRouter goRouter(GoRouterRef ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/add',
        name: 'addNote',
        builder: (context, state) => const AddNotePage(),
      ),
      GoRoute(
        path: '/note/:id',
        name: 'noteDetail',
        builder: (context, state) {
          final noteId = state.pathParameters['id']!;
          return NoteDetailPage(noteId: noteId);
        },
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}