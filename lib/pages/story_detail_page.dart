
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:html_unescape/html_unescape.dart';
import '../services/hacker_news_api.dart';
import '../models/story.dart';
import '../models/comment.dart';

/// Provider to fetch a story by its ID
final storyDetailProvider =
    FutureProvider.family<Story, int>((ref, id) async {
  final api = HackerNewsApi();
  return api.fetchStory(id);
});

/// Provider to fetch top-level comments for a list of comment IDs
final commentsProvider =
    FutureProvider.family<List<Comment>, List<int>>((ref, commentIds) async {
  final api = HackerNewsApi();
  return api.fetchComments(commentIds);
});

class StoryDetailPage extends ConsumerWidget {
  final int id;
  StoryDetailPage({super.key, required this.id});

  final HtmlUnescape unescape = HtmlUnescape();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyAsync = ref.watch(storyDetailProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Story Details'),
        centerTitle: true,
      ),
      body: storyAsync.when(
        data: (story) {
          final api = HackerNewsApi();
          final commentIds = story.kids ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---- STORY HEADER ----
                Text(
                  unescape.convert(story.title),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 3,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('👤 ${story.by}'),
                    const SizedBox(width: 12),
                    Text('💬 ${story.descendants} comments'),
                  ],
                ),
                const SizedBox(height: 6),
                Text('🕓 ${api.formatTime(story.time)}'),
                const SizedBox(height: 6),
                Text('🏷 Type: ${story.type}'),
                const Divider(height: 24),

                // ---- STORY BODY ----
                if (story.text.isNotEmpty)
                  SelectableText(
                    unescape.convert(
                      story.text
                          .replaceAll('<p>', '\n\n')
                          .replaceAll(RegExp(r'<[^>]*>'), ''),
                    ),
                    style: const TextStyle(fontSize: 16),
                  ),

                // ---- STORY LINK ----
                if (story.url.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(story.url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Could not open link')),
                        );
                      }
                    },
                    icon: const Icon(Icons.link),
                    label: const Text('Open Original Story'),
                  ),
                ],

                const Divider(height: 32),

                // ---- COMMENTS ----
                Text('🗨 Comments',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),

                if (commentIds.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text('No comments yet.'),
                  )
                else
                  Consumer(
                    builder: (context, ref, _) {
                      final commentsAsync =
                          ref.watch(commentsProvider(commentIds));

                      return commentsAsync.when(
                        data: (comments) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: comments
                              .map((c) => CommentWidget(comment: c))
                              .toList(),
                        ),
                        loading: () => const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Text('Error loading comments: $err'),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

/// Recursive widget to display a comment and its replies
class CommentWidget extends StatefulWidget {
  final Comment comment;
  final int indentLevel;

  const CommentWidget({super.key, required this.comment, this.indentLevel = 0});

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  final HtmlUnescape unescape = HtmlUnescape();
  List<Comment> replies = [];
  bool isLoadingReplies = false;

  @override
  void initState() {
    super.initState();
    _fetchReplies();
  }

  Future<void> _fetchReplies() async {
    final api = HackerNewsApi();
    final kids = widget.comment.kids ?? [];
    if (kids.isEmpty) return;

    setState(() {
      isLoadingReplies = true;
    });

    final fetched = await api.fetchComments(kids);

    setState(() {
      replies = fetched;
      isLoadingReplies = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final api = HackerNewsApi();

    return Padding(
      padding: EdgeInsets.only(left: 16.0 * widget.indentLevel, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.comment.by} • ${api.formatTime(widget.comment.time)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  unescape.convert(
                    widget.comment.text
                        .replaceAll('<p>', '\n\n')
                        .replaceAll(RegExp(r'<[^>]*>'), ''),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          if (isLoadingReplies)
            const Padding(
              padding: EdgeInsets.only(left: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          for (final reply in replies)
            CommentWidget(comment: reply, indentLevel: widget.indentLevel + 1),
        ],
      ),
    );
  }
}
