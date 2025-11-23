import 'package:go_router/go_router.dart';
import '../screen/list_note_screen.dart';
import '../screen/add_note_screen.dart';
import '../screen/detail_note_screen.dart';
import '../screen/edit_note_screen.dart';

class AppRouter {
  AppRouter();

  final GoRouter router = GoRouter(
    routes: [
      // List notes
      GoRoute(
        path: '/',
        name: 'list',
        builder: (context, state) => const ListNoteScreen(),
      ),

      // Add note
      GoRoute(
        path: '/add-note',
        name: 'add',
        builder: (context, state) => const AddNoteScreen(),
      ),

      // Detail note: /detail-note/123
      GoRoute(
        path: '/detail-note/:id',
        name: 'detail',
        builder: (context, state) {
          final idStr = state.pathParameters['id']; // <- pengganti state.params
          final id = int.tryParse(idStr ?? '') ?? 0;
          return DetailNoteScreen(id: id);
        },
      ),

      // Edit note: /edit-note/123?title=...&content=...
      GoRoute(
        path: '/edit-note/:id',
        name: 'edit',
        builder: (context, state) {
          final idStr = state.pathParameters['id']; // <- pengganti state.params
          final id = int.tryParse(idStr ?? '') ?? 0;

          final qp =
              state.uri.queryParameters; // <- pengganti state.queryParams
          final title = qp['title'] ?? '';
          final content = qp['content'] ?? '';

          return EditNoteScreen(id: id, title: title, content: content);
        },
      ),
    ],
  );
}
