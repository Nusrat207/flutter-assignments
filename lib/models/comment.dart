class Comment {
  final int id;
  final String by;
  final int time;
  final String text;
  final List<int>? kids;

  Comment({
    required this.id,
    required this.by,
    required this.time,
    required this.text,
    this.kids
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? 0,
      by: json['by'] ?? 'unknown',
      time: json['time'] ?? 0,
      text: json['text'] ?? '',
    );
  }
}
