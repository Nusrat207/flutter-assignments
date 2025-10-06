import 'package:dio/dio.dart';
import '../models/story.dart';
import 'local_database.dart';
import 'package:intl/intl.dart'; 
import 'package:intl/date_symbol_data_local.dart';
import '../models/comment.dart';
class HackerNewsApi {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://hacker-news.firebaseio.com/v0/'));
  final LocalDatabase _localDb = LocalDatabase();

  // ----  FETCH STORIES ----
  Future<List<int>> fetchStoryIds(String category) async {
    final response = await _dio.get('$category.json');
    return List<int>.from(response.data);
  }

  Future<Story> fetchStory(int id) async {
    final response = await _dio.get('item/$id.json');
    return Story.fromJson(response.data);
  }

  Future<List<Story>> fetchStories(String category, {int limit = 20}) async {
    try {
      //  Network first
      final ids = await fetchStoryIds(category);
      final limitedIds = ids.take(limit).toList();
      final stories = await Future.wait(limitedIds.map(fetchStory));

      //  Cache to local DB
      await _localDb.saveStories(stories.map((s) => {
        'id': s.id,
        'title': s.title,
        'by': s.by,
        'descendants': s.descendants,
        'url': s.url,
        'type': s.type,
        'time': s.time,
        'text': s.text,
      }).toList());

      return stories;
    } catch (e) {
      //  Offline → fallback to cached data
      final cached = await _localDb.getStories();
      return cached.map((j) => Story.fromJson(j)).toList();
    }
  }

  // ----  FETCH COMMENTS ----
  Future<List<Comment>> fetchComments(List<int> commentIds) async {
    final comments = <Comment>[];

    for (final id in commentIds) {
      try {
        final response = await _dio.get('item/$id.json');
        final data = response.data;
        if (data != null && data['text'] != null && data['deleted'] != true) {
          comments.add(Comment.fromJson(data));
        }
      } catch (_) {
        continue;
      }
    }

    return comments;
  }

  // ----  LOCALIZED TIME FORMAT ----
  String formatTime(int timestamp, {String locale = 'en'}) {
    initializeDateFormatting(locale, null);
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    final formatter = DateFormat.yMMMd(locale).add_Hm();
    return formatter.format(date);
  }
}
