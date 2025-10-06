class Story {
  final int id;
  final String title;
  final String by;
  final int time;
  final String type;
  final String url;
  final String text;
  final int descendants;
  final List<int>? kids; 

  Story({
    required this.id,
    required this.title,
    required this.by,
    required this.time,
    required this.type,
    required this.url,
    required this.text,
    required this.descendants,
    this.kids,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      by: json['by'] ?? 'unknown',
      time: json['time'] ?? 0,
      type: json['type'] ?? '',
      url: json['url'] ?? '',
      text: json['text'] ?? '',
      descendants: json['descendants'] ?? 0,
      kids: (json['kids'] != null)
          ? List<int>.from(json['kids'])
          : null, // ✅ safely decode comment IDs
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'by': by,
      'time': time,
      'type': type,
      'url': url,
      'text': text,
      'descendants': descendants,
      'kids': kids,
    };
  }
}
