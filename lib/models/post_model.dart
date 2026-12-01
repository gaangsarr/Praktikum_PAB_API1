class Post {
  final int? id;
  final String title;
  final String body;

  Post({this.id, required this.title, required this.body});

  // Mengubah data JSON (Map) dari server menjadi object Post
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }

  // Mengubah object Post menjadi Map untuk dikirim ke server sebagai JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      'userId': 1,
    };
  }
}
