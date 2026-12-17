# Panduan Singkat Lanjutan API: `PUT` (Edit) & `DELETE` (Hapus)

Panduan lanjutan dari sesi sebelumnya ([PANDUAN_PRAKTIKUM.md](./PANDUAN_PRAKTIKUM.md)). Praktikan **tidak perlu install package baru** dan **tidak perlu ubah `post_model.dart`**, cukup menambah kode di `api_service.dart` dan `main.dart`.

---

## 1. Materi Papan Tulis (5-10 Menit)

### Perbedaan URL: `GET`/`POST` vs `PUT`/`DELETE`

Tulis 4 baris ini sejajar di papan tulis agar praktikan langsung lihat polanya:

```text
GET    https://jsonplaceholder.typicode.com/posts       -> Ambil semua data (Status 200)
POST   https://jsonplaceholder.typicode.com/posts       -> Tambah data baru (Status 201)
PUT    https://jsonplaceholder.typicode.com/posts/1     -> Ubah data nomor 1 (Status 200)
DELETE https://jsonplaceholder.typicode.com/posts/1     -> Hapus data nomor 1 (Status 200)
```

**Kalimat penjelasan singkat:**
> "Kemarin saat `POST`, kita kirim ke `/posts` karena datanya baru (belum punya nomor ID). Sekarang kalau mau mengubah (`PUT`) atau menghapus (`DELETE`), kita wajib menambahkan **`/id`** di ujung URL supaya server tahu persis data nomor berapa yang mau diubah atau dihapus."

### Alur Pergerakan Data
```text
[UI: main.dart]                 [Service: api_service.dart]          [Server JSONPlaceholder]
Klik Edit / Hapus  --(1 id)-->  http.put / http.delete('/posts/id')  ---> Proses di server
                                                                      <--- Status 200 OK
setState()         <--(2 ok)--  Kembalikan hasil / selesai
(List berubah + SnackBar)
```

---

## 2. Urutan Live Coding (Cukup 2 File!)

1. **Edit `lib/services/api_service.dart`**:
   - Tambah `updatePost(int id, String title, String body)` memakai `http.put(Uri.parse('$baseUrl/$id'), ...)`.
   - Tambah `deletePost(int id)` memakai `http.delete(Uri.parse('$baseUrl/$id'))`.
2. **Edit `lib/main.dart`**:
   - Tambah `ubahData(...)` (panggil `updatePost` lalu perbarui `posts[index]`).
   - Tambah `hapusData(...)` (panggil `deletePost` lalu `posts.removeAt(index)`).
   - Ubah `tampilkanDialogTambah()` menjadi 1 fungsi bersama `tampilkanDialogForm({int? index, Post? postLama})` supaya dialog yang sama bisa dipakai untuk Tambah maupun Edit.
   - Tambah `trailing: Row(...)` berisi ikon `Icons.edit` dan `Icons.delete` di dalam `ListTile`.

---

## 3. Poin Penting untuk Dijelaskan saat Bedah Kode

- **Kenapa `PUT` tetap pakai `headers` dan `jsonEncode(...)`, sedangkan `DELETE` tidak?**
  - Karena `PUT` mengirim **data baru (isi JSON)** untuk menggantikan data lama, sedangkan `DELETE` cukup mengirim **alamat URL + ID** yang ingin dihapus.
- **Kenapa ada 1 dialog bersama (`tampilkanDialogForm`)?**
  - Kalau `postLama == null`, artinya mode **Tambah (`POST`)** dengan input kosong.
  - Kalau `postLama != null`, artinya mode **Edit (`PUT`)** sehingga `TextField` otomatis terisi teks lama (`postLama.title` dan `postLama.body`).
- **Kenapa di `updatePost` ada baris `if (id > 100) return postEdit;`?**
  - Server dummy JSONPlaceholder hanya punya data ID `1` sampai `100`. Item baru hasil `POST` diberi ID simulasi `101` yang tidak benar-benar disimpan di server mereka, sehingga `PUT /posts/101` akan dibalas status `500`. Baris ini menjaga agar saat praktikan mencoba edit item `#101`, aplikasi tetap mulus tanpa error.

---

## 4. Urutan Demo di Kelas (3 Menit)

1. Klik ikon **Edit (biru)** pada item **`#1`** -> ubah judul/isi -> klik **Simpan** -> kartu `#1` langsung berubah + muncul `SnackBar: PUT berhasil! (Status 200)`.
2. Klik ikon **Hapus (merah)** pada item **`#2`** -> kartu `#2` langsung hilang + muncul `SnackBar: DELETE berhasil! (Status 200)`.
3. Klik tombol **`+`** untuk `POST` item baru (`#101`), lalu coba **Edit** item `#101` tersebut -> tetap berhasil diperbarui.
4. Klik ikon **Refresh** di `AppBar` -> semua data kembali ke 10 data awal bawaan JSONPlaceholder (mengingatkan kembali sifat fake/mock API).
