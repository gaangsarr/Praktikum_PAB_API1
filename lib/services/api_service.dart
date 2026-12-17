import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class ApiService {
  // Alamat dasar endpoint API publik (JSONPlaceholder)
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  // 1. GET: Mengambil daftar postingan dari server (dibatasi 10 data)
  Future<List<Post>> getPosts() async {
    final response = await http.get(Uri.parse('$baseUrl?_limit=10'));

    if (response.statusCode == 200) {
      // Ubah teks JSON menjadi List, lalu petakan tiap item ke object Post
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => Post.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data (Status: ${response.statusCode})');
    }
  }

  // 2. POST: Mengirim postingan baru ke server
  Future<Post> createPost(String title, String body) async {
    final postBaru = Post(title: title, body: body);

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(postBaru.toJson()),
    );

    if (response.statusCode == 201) {
      // Server membalas JSON data baru beserta id yang dibuat (biasanya id: 101)
      return Post.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengirim data (Status: ${response.statusCode})');
    }
  }

  // 3. PUT: Mengubah data postingan berdasarkan id
  Future<Post> updatePost(int id, String title, String body) async {
    final postEdit = Post(id: id, title: title, body: body);

    // JSONPlaceholder hanya punya ID 1-100; fallback lokal untuk item baru hasil POST
    if (id > 100) return postEdit;

    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(postEdit.toJson()),
    );

    if (response.statusCode == 200) {
      return Post.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengubah data (Status: ${response.statusCode})');
    }
  }

  // 4. DELETE: Menghapus postingan berdasarkan id
  Future<void> deletePost(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data (Status: ${response.statusCode})');
    }
  }
}
