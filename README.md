# Agenda Nusantara

Agenda Nusantara adalah aplikasi Flutter untuk manajemen tugas (Todo List) yang dibangun dengan standar arsitektur yang rapi dan skalabel. Aplikasi ini menggunakan pola **Feature-First** dan state management **BLoC (Business Logic Component)**, serta penyimpanan lokal berbasis **SQLite**.

Berikut adalah penjelasan rincian cara kerja kode yang terdapat di dalam direktori `lib/`.

---

## 🏗️ Arsitektur Aplikasi

Aplikasi ini menggunakan pola **Feature-First Architecture** yang dikombinasikan dengan pola **BLoC**.
Artinya, struktur proyek dibagi berdasarkan **Fitur** (seperti autentikasi, todo list, pengaturan), bukan berdasarkan **Tipe File** (seperti models, views, controllers). 

Setiap fitur memiliki siklus:
1. **Event**: Aksi dari UI (seperti tombol ditekan).
2. **BLoC**: Komponen yang menerima event, mengeksekusi logika bisnis (berkomunikasi dengan *Repository*), lalu menghasilkan *State*.
3. **Repository**: Jembatan antara BLoC dan sumber data (dalam aplikasi ini, SQLite `DatabaseHelper`).
4. **State**: Data/kondisi terbaru yang dikirimkan kembali ke UI untuk di-*render*.

---

## 📂 Struktur Direktori (`lib/`)

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── database/     # Pengaturan SQLite
│   ├── theme/        # Pengaturan warna & UI
│   └── widgets/      # Komponen UI yang bisa dipakai ulang (reusable)
└── features/
    ├── auth/         # Fitur Login
    ├── home/         # Fitur Beranda & Statistik
    ├── settings/     # Fitur Pengaturan
    └── todo/         # Fitur Tambah & Daftar Tugas
```

---

## 🔍 Penjelasan Komponen Kunci

### 1. Titik Awal (`main.dart` & `app.dart`)
- **`main.dart`**: Menjadi *entry point* (titik awal) aplikasi dijalankan.
  - Menginisialisasi `WidgetsFlutterBinding`.
  - Menginisialisasi format tanggal ke `'id_ID'` agar tanggal tampil dalam format Indonesia.
  - Menjalankan koneksi pertama SQLite (`DatabaseHelper.instance.database`) agar tabel terbuat sebelum UI tampil.
  - Menginstansiasi `AuthRepository` dan `TodoRepository`, lalu memberikannya ke `AgendaNusantaraApp`.
- **`app.dart`**: Membungkus aplikasi dengan `MultiBlocProvider`. Ini memastikan semua BLoC (`AuthBloc`, `HomeBloc`, `TodoBloc`, `SettingsBloc`) tersedia (injectable) di seluruh siklus hidup halaman-halaman Flutter.

### 2. Penyimpanan Lokal (`core/database/database_helper.dart`)
- Ini adalah kelas **Singleton** (`DatabaseHelper.instance`). Singleton memastikan aplikasi hanya memiliki satu koneksi database yang terbuka.
- Method `_onCreate` akan membuat 2 tabel utama:
  1. `users` (untuk login).
  2. `todos` (untuk menyimpan daftar tugas).
- Ia juga otomatis meng-*insert* satu *default user* dengan username `'user'` dan password `'user'` agar bisa digunakan untuk login pertama kali tanpa proses registrasi.

### 3. Fitur Autentikasi (`features/auth/`)
- **`AuthBloc`**: Menerima event `AuthLoginRequested(username, password)`. BLoC kemudian memeriksa kecocokan data ke `AuthRepository`. Jika sukses, ia meng-emit state `AuthSuccess()`. Jika gagal, ia meng-emit state `AuthFailure()`.
- **`AuthRepository`**: Melakukan validasi langsung dengan melakukan query ke tabel `users` di dalam SQLite.
- UI `LoginPage` hanya bertugas menggambar form dan memberikan notifikasi error apabila menangkap state `AuthFailure()`.

### 4. Fitur Tugas/Todo (`features/todo/`)
- **`TodoRepository`**: Mengandung kueri SQL inti untuk operasi tugas, di antaranya:
  - `insertTodo()`: Menambahkan tugas baru.
  - `getAllTodos()`: Menarik daftar tugas dan diurutkan berdasarkan tanggal jatuh tempo terdekat (`due_date ASC`).
  - `toggleDone()`: Mengubah nilai kolom `is_done` (0 menjadi 1 atau sebaliknya).
  - `getSummary()` & `getDonePerDay()`: Melakukan kueri perhitungan (agregat SQL seperti `COUNT` dan `SUM`) untuk menampilkan data ringkasan di widget Chart pada halaman Beranda.
- **`TodoBloc`**: Mengelola daftar tugas ini. Setiap kali UI melempar event simpan atau centang, BLoC akan meneruskannya ke Repository, dan jika berhasil akan meng-emit state terbaru (misal: memanggil ulang data agar daftar yang tampil diperbarui).

### 5. Fitur Beranda (`features/home/`)
- **`HomeBloc`**: Menggabungkan data dari `AuthRepository` (mengambil username untuk disapa di beranda) dan `TodoRepository` (mengambil rekap tugas). Hal ini mencontohkan bagaimana satu fitur bisa mengambil data dari lebih dari satu repository untuk merangkum dashboard yang informatif.

---

## 🔄 Alur Siklus Hidup Standar (Contoh: Menambah Tugas)
1. **User** membuka `AddTodoPage`, mengisi tanggal, judul tugas, kategori (penting/biasa), dan deskripsi.
2. User menekan "Simpan". UI memanggil `context.read<TodoBloc>().add(TodoAddRequested(todo))`.
3. Di dalam `TodoBloc`, event ditangkap. BLoC menyuruh `todoRepository.insertTodo(todo)`.
4. `TodoRepository` membuka SQLite dan melakukan SQL `INSERT INTO todos ...`.
5. SQLite melaporkan sukses. `TodoBloc` menerbitkan *State* `TodoActionSuccess()`.
6. UI `AddTodoPage` mendeteksi *state* tersebut melalui `BlocListener`, menampilkan pesan (*Toast/SnackBar*), lalu mengarahkan navigasi kembali ke Beranda (`Navigator.pop()`).
7. Saat halaman Beranda aktif kembali, ia akan melempar event `HomeLoadRequested` untuk memuat ulang ringkasan data yang baru.
