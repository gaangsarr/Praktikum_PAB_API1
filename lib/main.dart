import 'package:flutter/material.dart';

import 'models/post_model.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum API Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService apiService = ApiService();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  List<Post> posts = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  void tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  // 1. GET: Mengambil daftar data dari server
  Future<void> ambilData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final hasil = await apiService.getPosts();
      if (!mounted) return;
      setState(() {
        posts = hasil;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // 2. POST: Mengirim data baru ke server
  Future<void> kirimData(String title, String body) async {
    try {
      final postBaru = await apiService.createPost(title, body);
      if (!mounted) return;
      setState(() => posts.insert(0, postBaru));
      tampilkanPesan('POST berhasil! (Status 201, ID: ${postBaru.id})');
    } catch (e) {
      if (!mounted) return;
      tampilkanPesan('Gagal mengirim data: $e');
    }
  }

  // 3. PUT: Mengubah data yang sudah ada berdasarkan id
  Future<void> ubahData(int index, Post postLama, String title, String body) async {
    try {
      final postUpdate = await apiService.updatePost(postLama.id!, title, body);
      if (!mounted) return;
      setState(() => posts[index] = postUpdate);
      tampilkanPesan('PUT berhasil! Data #${postLama.id} diperbarui (Status 200)');
    } catch (e) {
      if (!mounted) return;
      tampilkanPesan('Gagal mengubah data: $e');
    }
  }

  // 4. DELETE: Menghapus data berdasarkan id
  Future<void> hapusData(int index, Post post) async {
    try {
      await apiService.deletePost(post.id!);
      if (!mounted) return;
      setState(() => posts.removeAt(index));
      tampilkanPesan('DELETE berhasil! Data #${post.id} dihapus (Status 200)');
    } catch (e) {
      if (!mounted) return;
      tampilkanPesan('Gagal menghapus data: $e');
    }
  }

  // Dialog bersama untuk Tambah (POST) dan Edit (PUT)
  void tampilkanDialogForm({int? index, Post? postLama}) {
    final isEdit = postLama != null;
    titleController.text = isEdit ? postLama.title : '';
    bodyController.text = isEdit ? postLama.body : '';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEdit ? 'Edit Postingan (PUT #${postLama.id})' : 'Tambah Postingan (POST)',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Isi Catatan',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                final body = bodyController.text.trim();
                if (title.isEmpty || body.isEmpty) return;

                Navigator.pop(dialogContext);
                if (isEdit) {
                  ubahData(index!, postLama, title, body);
                } else {
                  kirimData(title, body);
                }
              },
              child: Text(isEdit ? 'Simpan' : 'Kirim'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Belajar API (CRUD Lengkap)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang (GET)',
            onPressed: ambilData,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: ambilData,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${post.id ?? '-'}')),
                        title: Text(
                          post.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          post.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              tooltip: 'Edit (PUT)',
                              onPressed: () => tampilkanDialogForm(
                                index: index,
                                postLama: post,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Hapus (DELETE)',
                              onPressed: () => hapusData(index, post),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => tampilkanDialogForm(),
        tooltip: 'Tambah Data (POST)',
        child: const Icon(Icons.add),
      ),
    );
  }
}
