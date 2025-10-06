import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/hacker_news_api.dart';
import '../models/story.dart';
import 'package:go_router/go_router.dart';

final apiProvider = Provider((ref) => HackerNewsApi());

final storiesProvider =
    FutureProvider.family<List<Story>, String>((ref, category) async {
  final api = ref.watch(apiProvider);
  return api.fetchStories(category);
});

class StoryListPage extends ConsumerWidget {
  final String category;
  const StoryListPage({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesProvider(category));

    return Scaffold(
      appBar: AppBar(title: Text(category.replaceAll('stories', '').toUpperCase())),
      body: storiesAsync.when(
        data: (stories) => ListView.builder(
          itemCount: stories.length,
          itemBuilder: (context, index) {
            final s = stories[index];
            return ListTile(
              title: Text(s.title),
              subtitle: Text('by ${s.by} • ${s.descendants} comments'),
              onTap: () => context.push('/story/${s.id}'),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
