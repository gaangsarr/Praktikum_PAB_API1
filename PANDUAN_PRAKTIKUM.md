# Panduan Praktikum: API dan Integrasi Data di Flutter

Panduan ini disusun khusus untuk **Asisten Lab** agar sesi praktikum berjalan runtut: mulai dari **gambar pergerakan data di papan tulis**, **setup anti-error**, **live coding 3 file singkat**, sampai **bedah source code dengan bahasa yang mudah dipahami pemula**.

---

## Ringkasan Sesi (Estimasi 60–90 Menit)

| Tahap | Kegiatan | Estimasi |
| :--- | :--- | :--- |
| **1. Papan Tulis** | Konsep API, JSON, 4 HTTP Method (`GET`, `POST`, `PUT`, `DELETE`), Status Code, dan **Gambar Pergerakan Data** | 15 menit |
| **2. Setup & Demo URL** | Buka URL API di browser, pasang package `http`, dan tambah izin `INTERNET` | 10 menit |
| **3. Live Coding** | Mengetik bareng 3 file: `post_model.dart` → `api_service.dart` → `main.dart` | 25–35 menit |
| **4. Bedah Kode & Demo** | Jelaskan alur baris per baris + demo `GET`, `POST`, dan Refresh | 15–20 menit |

---

## Bagian 1: Materi Papan Tulis (Sebelum Masuk Coding)

Tujuan bagian ini: sebelum praktikan menyentuh keyboard, mereka sudah punya **"peta mental"** tentang apa yang sedang dibuat dan ke mana data bergerak.

### 1.1 Apa Itu API? (Analogi Pelayan Restoran)

Gambar 3 kotak sederhana di papan tulis:

```text
+-------------------+       Request (Pesanan)        +-------------------+
|  APLIKASI FLUTTER |  --------------------------->  |   SERVER / API    |
|    (Pelanggan)    |                                |  (Pelayan+Dapur)  |
|                   |  <---------------------------  |                   |
+-------------------+       Response (Makanan)       +-------------------+
```

**Kalimat penjelasan ke praktikan:**
> "Bayangkan kalian datang ke restoran. Kalian (**Aplikasi Flutter**) tidak boleh langsung masuk ke dapur (**Database/Server**) buat ambil makanan sendiri — bisa berantakan dan tidak aman.
> Jadi ada **Pelayan** yang jadi perantara. Kalian bilang mau pesan apa (**Request**), pelayan ke dapur, lalu pelayan mengantar makanannya ke meja kalian (**Response**).
> Nah, **API (Application Programming Interface)** itu adalah si **Pelayan**-nya. Tugasnya jadi jembatan komunikasi antara aplikasi di HP kita dengan data yang ada di server."

---

### 1.2 Apa Itu JSON? (Bahasa Komunikasi API)

Saat pelayan mengantar data, bentuknya bukan tampilan tombol atau kartu Flutter, melainkan **teks terstruktur** bernama **JSON** (*JavaScript Object Notation*).

Tulis 1 contoh potongan JSON kecil ini di papan tulis:

```json
{
  "id": 1,
  "title": "Belajar API Flutter",
  "body": "Ternyata API itu seperti pelayan restoran!"
}
```

**Poin penting untuk ditekankan:**
- JSON selalu terdiri dari pasangan **`"kunci": nilai`** (`key: value`), persis seperti kamus atau formulir.
- Kalau datanya banyak (daftar postingan), JSON dibungkus kurung siku **`[ { ... }, { ... } ]`** (List / Array).
- Di Flutter/Dart, kita tidak enak kalau terus-terusan pakai teks mentah seperti ini. Makanya ada konsep **Integrasi Data**: kita ubah teks JSON menjadi **Object Dart (`Post`)** biar rapi dan gampang ditampilkan di UI!

---

### 1.3 Empat Method Dasar API (CRUD)

Jelaskan keempatnya di papan tulis, lalu tegaskan mana yang dikoding hari ini:

| HTTP Method | Arti Sederhana | Operasi Database (CRUD) | Contoh Nyata |
| :--- | :--- | :--- | :--- |
| **`GET`** | **Ambil / Baca** data | **R**ead | Buka beranda Instagram, lihat daftar postingan |
| **`POST`** | **Kirim / Tambah** data baru | **C**reate | Upload status baru, isi form registrasi |
| **`PUT`** *(info)* | **Ubah / Perbarui** data lama | **U**pdate | Edit profil atau edit caption |
| **`DELETE`** *(info)* | **Hapus** data | **D**elete | Hapus komentar atau hapus postingan |

> **Catatan untuk diucapkan:** *"Di dunia nyata ada 4 method utama: `GET`, `POST`, `PUT`, dan `DELETE`. Hari ini kita fokus praktikkan **`GET` dan `POST`** dulu supaya kalian langsung paham komunikasi dua arah (ambil data & kirim data) tanpa kodingan kepanjangan. Kalau `GET` dan `POST` sudah paham, `PUT` dan `DELETE` polanya sama persis!"*

---

### 1.4 HTTP Status Code (Kode Jawaban Server)

Setiap kali aplikasi menghubungi server, server selalu membalas dengan **nomor status 3 digit**:

- **`200 OK`** → Berhasil mengambil data (`GET` sukses).
- **`201 Created`** → Berhasil membuat/menyimpan data baru (`POST` sukses).
- **`400 Bad Request`** → Data yang kita kirim formatnya salah.
- **`404 Not Found`** → Alamat URL / datanya tidak ditemukan (sering karena typo URL!).
- **`500 Internal Server Error`** → Server-nya sendiri yang sedang bermasalah.

*(Tips hafalan cepat buat mahasiswa: **2xx = Berhasil**, **4xx = Salah dari kita/client**, **5xx = Salah dari server**).*

---

### 1.5 Sketsa Papan Tulis: Pergerakan Data (Pemetaan ke 3 File Flutter)

Ini bagian paling penting di papan tulis! Gambar **4 kotak** di papan tulis — nanti praktikan akan sadar bahwa **3 kotak di sisi kiri adalah 3 file yang akan mereka ketik**.

#### Alur A — Pergerakan Data saat `GET` (Ambil Daftar Postingan)

```text
 [1] UI (main.dart)         [2] Service (api_service.dart)         [4] Server JSONPlaceholder
 =================          ==============================         ==========================
  Aplikasi dibuka
  (initState)
        |
        |-- (1) Panggil getPosts() -->
        |                              |-- (2) http.get(URL) -------------->  Server siapkan
        |                              |                                      10 data JSON
        |                              |<-- (3) Status 200 + Teks JSON -----
        |                              |
        |                       (4) jsonDecode()
        |                              |
        |                              v
        |                   [3] Model (post_model.dart)
        |                   ===========================
        |                    Post.fromJson() ubah JSON
        |                    jadi List<Post>
        |                              |
        |<-- (5) Kembalikan List<Post> -
        |
  (6) setState() -> Tampil
      di ListView!
```

#### Alur B — Pergerakan Data saat `POST` (Tambah Postingan Baru)

```text
 [1] UI (main.dart)         [2] Service (api_service.dart)         [4] Server JSONPlaceholder
 =================          ==============================         ==========================
  User isi Dialog
  (Judul & Isi)
        |
        |-- (1) createPost(title, body) -->
        |                                  |
        |                       (2) Pakai post_model.dart (toJson)
        |                           + jsonEncode() -> jadi Teks JSON
        |                                  |
        |                                  |-- (3) http.post(URL, body) --->  Server terima
        |                                  |                                  & buat ID baru
        |                                  |<-- (4) Status 201 + JSON baru -  (id: 101)
        |                                  |
        |<-- (5) Post.fromJson() -> Post --
        |
  (6) posts.insert(0, postBaru)
      + muncul SnackBar!
```

> **Poin kunci yang ditekankan ke praktikan:**
> *"Lihat 3 file yang bakal kita buat hari ini:*
> 1. *`post_model.dart` = **Cetakan / Penerjemah** (ubah JSON ↔ Object Dart).*
> 2. *`api_service.dart` = **Kurir** (yang jalan ke internet pakai `http.get` dan `http.post`).*
> 3. *`main.dart` = **Layar HP** (yang cuma terima beres untuk menampilkan ke pengguna)."*

---

## Bagian 2: Persiapan & Setup Project (Anti-Error di Lab)

### Demo Pemanasan 1 Menit (Sangat Disarankan!)
Sebelum coding, minta praktikan buka browser (Chrome) dan kunjungi alamat ini:
> `https://jsonplaceholder.typicode.com/posts?_limit=3`

Tunjukkan ke proyektor: *"Ini lho wujud asli data API yang mau kita ambil ke Flutter!"* — cara ini bikin mahasiswa langsung "ngeh" 10x lebih cepat.

---

### Langkah Setup 1 — WAJIB di Awal: Pasang Package `http`

> **PENTING (Wajib Dilakukan Sebelum Mulai Coding!):**
> Pastikan semua praktikan **berhasil menjalankan `flutter pub add http` terlebih dahulu** sebelum membuat file apa pun. Jika dilewati, file `api_service.dart` akan langsung penuh garis merah karena Flutter secara default belum membawa library HTTP.

**Cara 1 (Wajib / Paling Aman & Cepat — Lewat Terminal VS Code / Android Studio):**
Pastikan terminal berada di dalam folder project Flutter (folder yang ada file `pubspec.yaml`), lalu jalankan:
```bash
flutter pub add http
```
Perintah ini otomatis menambahkan baris `http: ^...` ke `pubspec.yaml` sekaligus mengunduh package-nya.

**Cara 2 (Cadangan Manual lewat `pubspec.yaml` jika Cara 1 bermasalah):**
Buka file `pubspec.yaml`, tambahkan `http` sejajar dengan `flutter:` di bawah `dependencies:` (**perhatikan indentasi 2 spasi!**):

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
```
Setelah disimpan, **wajib** jalankan di terminal (atau klik tombol *Pub get* di pojok kanan atas editor):
```bash
flutter pub get
```

> **Catatan Jika `flutter pub add http` Error di Lab:**
> - **Error `Could not resolve URL` / gagal download / stuck lama**: Pastikan laptop tersambung ke internet dan Wi-Fi kampus tidak memblokir `pub.dev` (solusi cepat: tethering hotspot HP sebentar untuk download package).
> - **Error `Expected to find project root in current working directory` / `No pubspec.yaml file found`**: Terminal belum berada di folder project Flutter. Cek dengan `dir` / `ls`, lalu `cd nama_folder_project` terlebih dahulu.
> - **Error `flutter: command not found` / tidak dikenali**: Flutter SDK belum masuk ke Environment Variable `PATH` — sementara praktikan bisa pakai **Cara 2** lalu klik tombol **"Pub get"** di kanan atas VS Code / Android Studio.

---

### Langkah Setup 2 — Tambah Izin Internet di Android

Buka file `android/app/src/main/AndroidManifest.xml`, lalu tambahkan 1 baris ini tepat di bawah `<manifest ...>` (sebelum `<application>`):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application
        ...
```
*(Catatan: Mode debug biasanya kadang tetap bisa internetan, tetapi menambahkan izin ini adalah kebiasaan wajib agar tidak gagal saat build/run di HP fisik maupun mode release).*

---

### Tabel Troubleshooting Error Umum di Lab

Simpan tabel ini sebagai contekan cepat saat berkeliling membantu praktikan yang error:

| Error / Gejala yang Muncul | Penyebab Paling Sering | Solusi Cepat |
| :--- | :--- | :--- |
| `Target of URI doesn't exist: 'package:http/http.dart'` | Belum install `http` atau lupa `flutter pub get` | Jalankan `flutter pub add http` lalu restart analyzer / editor |
| `Error on line X of pubspec.yaml` | Salah spasi/indentasi di `pubspec.yaml` (biasanya pakai Tab atau tidak sejajar dengan `flutter:`) | Pastikan `http:` punya **2 spasi** di kiri, sejajar persis dengan `flutter:` |
| `SocketException: Failed host lookup` | Laptop/emulator tidak ada koneksi internet, atau Wi-Fi kampus memblokir akses | Cek koneksi internet di browser emulator; coba hotspot HP; pastikan izin `INTERNET` ada di `AndroidManifest.xml` lalu **Stop & Run ulang** (bukan sekadar Hot Reload) |
| Status Code `404` | Salah ketik (typo) pada alamat `baseUrl` | Cek ulang URL: `https://jsonplaceholder.typicode.com/posts` (pastikan ada huruf `s` di `posts`) |
| Layar terus muter (Loading tidak berhenti) | Lupa memanggil `setState(() { isLoading = false; })` atau lupa memanggil `ambilData()` di `initState()` | Cek `initState()` dan pastikan `isLoading = false` ada di blok `try` dan `catch` |
| Error `setState() or markNeedsBuild() called...` / merah setelah tutup dialog | Menggunakan `context` setelah `await` tanpa cek `mounted` | Pastikan ada baris `if (!mounted) return;` sebelum `setState` & `ScaffoldMessenger` |
| Setelah ubah `AndroidManifest.xml` tetap tidak konek | Hanya menekan Hot Reload (`r`) | **Stop** aplikasi sepenuhnya lalu jalankan ulang (`flutter run` / F5) |

---

## Bagian 3: Skenario Urutan Live Coding

Agar praktikan tidak bingung karena error merah saat mengetik, ikuti urutan **dari bawah ke atas (Data → Service → UI)**:

1. **Setup dulu** (`flutter pub add http` + `AndroidManifest.xml`) dan pastikan `flutter run` jalan tanpa error.
2. **Buat folder & file 1**: `lib/models/post_model.dart` (~25 baris)
   - Karena tidak bergantung ke file lain, file ini langsung bersih tanpa garis merah.
3. **Buat folder & file 2**: `lib/services/api_service.dart` (~38 baris)
   - Import `post_model.dart`, tulis fungsi `getPosts()` (GET) dan `createPost()` (POST).
4. **Edit file 3**: `lib/main.dart`
   - Import `post_model.dart` dan `api_service.dart`, bangun `HomePage` dengan state `posts`, `isLoading`, tombol Refresh, dan dialog tambah `+`.
5. **Jalankan & Demo Momen "Aha!"**:
   - **Langkah A**: Saat aplikasi terbuka → langsung muncul 10 postingan bernomor `1` sampai `10` (hasil `GET` status `200`).
   - **Langkah B**: Klik tombol **`+`**, ketik Judul & Isi bebas, klik **Kirim** → muncul `SnackBar: Berhasil kirim data! (Status 201, ID: 101)` dan kartu bernomor **`101`** langsung muncul di urutan paling atas!
   - **Langkah C (Momen Edukatif!)**: Sekarang klik ikon **Refresh** di kanan atas `AppBar` → tanya ke kelas: *"Lho, ke mana postingan nomor 101 yang barusan kita kirim?!"*
     - **Penjelasan**: JSONPlaceholder adalah **Fake/Mock REST API** gratis untuk latihan. Saat kita kirim `POST`, server benar-benar menerima request kita dan membalas respons `201 Created` yang valid, **tetapi** tidak menyimpannya permanen ke database mereka (bayangkan kalau jutaan pelajar di dunia mengirim data dan semuanya disimpan!). Jadi saat kita `GET` ulang (Refresh), server mengembalikan 10 data bawaan lagi.

---

## Bagian 4: Panduan Menjelaskan Source Code (Bahasa Sederhana)

Setelah praktikan selesai mengetik dan aplikasi berhasil berjalan, bedah ketiga file satu per satu:

### 4.1 Bedah `lib/models/post_model.dart`
- **Kenapa bikin class `Post`?** Supaya data dari API punya bentuk yang jelas (`post.title`, `post.body`) — editor bisa kasih *autocomplete* dan mencegah salah ketik nama field.
- **Kenapa `final int? id;` pakai tanda tanya `?`?** Karena saat kita mau mengirim data baru (`POST`), kita belum punya `id` — server yang akan membuatkan `id`-nya. Jadi `id` boleh kosong (`null`) sebelum dikirim.
- **`factory Post.fromJson(Map<String, dynamic> json)`**: Ini "mesin penerjemah" dari JSON server → menjadi object `Post` Dart.
- **`toJson()`**: Kebalikannya! Mengubah object `Post` Dart → menjadi `Map` agar siap dikirim ke server saat `POST`.

### 4.2 Bedah `lib/services/api_service.dart`
- **`import 'dart:convert';`**: Library bawaan Dart (tidak perlu install) yang menyediakan `jsonDecode` dan `jsonEncode`.
- **`import 'package:http/http.dart' as http;`**: Kita beri nama panggilan `as http` supaya jelas kapan kita memanggil `http.get(...)` dan `http.post(...)`.
- **Apa itu `Future`, `async`, dan `await`?**
  - Analogi: Mengambil data dari internet itu **butuh waktu** (bisa 0.5 detik, bisa 3 detik), tidak instan seperti membaca variabel lokal.
  - **`Future<List<Post>>`** artinya: *"Janji di masa depan — nanti kalau sudah selesai, fungsi ini akan mengembalikan daftar `Post`."*
  - **`async`** menandai fungsi ini bekerja secara asinkron (boleh menunggu).
  - **`await`** artinya: *"Tunggu dulu sampai server membalas, baru lanjut ke baris berikutnya (tanpa bikin layar aplikasi macet/freeze)."*
- **Bedanya `jsonDecode` vs `jsonEncode`**:
  - **`jsonDecode(response.body)`** (saat terima balasan): Membongkar teks JSON mentah menjadi struktur data Dart (`List` / `Map`).
  - **`jsonEncode(postBaru.toJson())`** (saat mengirim `POST`): Membungkus `Map` Dart menjadi teks JSON agar bisa dikirim lewat internet.
- **Kenapa `POST` butuh `headers` (`Content-Type: application/json`)?**
  - Seperti menempelkan stiker label di paket: *"Hai server, isi paket `body` yang saya kirim ini formatnya JSON ya!"* Tanpa label ini, banyak server akan menolak atau tidak bisa membaca isi kiriman kita.
- **Kenapa cek `statusCode == 200` (GET) dan `statusCode == 201` (POST)?**
  - Karena internet bisa saja mengembalikan halaman error (`404` / `500`). Kita wajib memastikan statusnya sukses sebelum memproses `response.body`.

### 4.3 Bedah `lib/main.dart`
- **`initState()`**: Fungsi bawaan `StatefulWidget` yang dijalankan **tepat sekali** saat halaman pertama kali muncul. Di sinilah kita memanggil `ambilData()` agar pengguna langsung melihat data tanpa harus menekan tombol dulu.
- **`try { ... } catch (e) { ... }`**: Pengaman wajib saat berurusan dengan internet! Jika Wi-Fi mati atau server error, aplikasi tidak langsung *crash*, melainkan masuk ke blok `catch` dan menampilkan pesan error + tombol "Coba Lagi".
- **`setState(() { ... })`**: Memberi tahu Flutter *"Hei, datanya sudah berubah (loading selesai / list sudah terisi), tolong gambar ulang layarnya!"*
- **`if (!mounted) return;`**: Pengaman setelah `await` — memastikan halaman masih aktif di layar sebelum kita memanggil `setState` atau menampilkan `SnackBar`.
- **`posts.insert(0, postBaru)`**: Memasukkan data balasan `POST` ke indeks `0` (paling atas daftar) agar praktikan langsung melihat hasil kirimannya di layar.

---

## Ide Tantangan Mini (Opsional — 5–10 Menit di Akhir Sesi)

Kalau waktu praktikum masih tersisa, berikan salah satu tantangan kecil ini agar praktikan benar-benar eksplorasi sendiri:
1. **Level Mudah**: Ubah jumlah data yang diambil dari `10` menjadi `5` (cukup ubah `?_limit=10` di `api_service.dart`).
2. **Level Sedang**: Tambahkan validasi di `AlertDialog` supaya jika Judul atau Isi kosong, muncul pesan peringatan (atau `SnackBar`) sebelum dikirim.
3. **Level Menantang**: Ganti endpoint ke `https://jsonplaceholder.typicode.com/users` dan ubah `Post` menjadi model `User` yang menampilkan `name`, `email`, dan `phone`!
