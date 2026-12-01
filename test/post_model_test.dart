import 'package:flutter_test/flutter_test.dart';
import 'package:prak_api_integrasi_data/models/post_model.dart';

void main() {
  test('Post.fromJson mengubah Map JSON menjadi object Post', () {
    final json = {
      'id': 1,
      'title': 'Judul Contoh',
      'body': 'Isi catatan contoh',
    };

    final post = Post.fromJson(json);

    expect(post.id, 1);
    expect(post.title, 'Judul Contoh');
    expect(post.body, 'Isi catatan contoh');
  });

  test('Post.toJson mengubah object Post menjadi Map untuk POST', () {
    final post = Post(title: 'Halo API', body: 'Belajar POST di Flutter');

    final map = post.toJson();

    expect(map['title'], 'Halo API');
    expect(map['body'], 'Belajar POST di Flutter');
    expect(map['userId'], 1);
  });
}
