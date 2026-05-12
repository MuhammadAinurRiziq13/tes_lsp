# Panduan Pembangunan Aplikasi Flutter: Agenda Nusantara

> Panduan ini ditujukan untuk AI agent yang akan membangun aplikasi Flutter "Agenda Nusantara" secara lengkap berdasarkan spesifikasi soal SERTIKOM BNSP DIPA 2026.

---

## 1. Ringkasan Proyek

| Atribut | Detail |
|---|---|
| Nama Aplikasi | Agenda Nusantara |
| Tagline | Kelola tugasmu, raih harimu |
| Platform | Flutter (Android / iOS) |
| State Management | `flutter_bloc` |
| Database Lokal | `sqflite` |
| Chart | `fl_chart` |
| Struktur Folder | Feature-first |

---

## 2. Dependensi (`pubspec.yaml`)

Gunakan versi terbaru yang stabil untuk setiap package berikut:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_bloc: ^9.x.x
  equatable: ^2.x.x

  # Database
  sqflite: ^2.x.x
  path: ^1.x.x

  # UI / Chart
  fl_chart: ^0.x.x
  intl: ^0.x.x                  # Format tanggal (dd MMM yyyy)

dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.x.x
  flutter_lints: ^4.x.x
```

> **Catatan:** Jalankan `flutter pub get` setelah menambahkan dependensi. Gunakan versi terbaru yang kompatibel satu sama lain saat build.

---

## 3. Struktur Folder

```
lib/
├── main.dart
├── app.dart                        # MaterialApp & routing root
│
├── core/
│   ├── database/
│   │   └── database_helper.dart    # Singleton SQLite helper
│   ├── theme/
│   │   └── app_theme.dart          # ThemeData, warna, typography
│   └── widgets/
│       └── app_button.dart         # Reusable button widget
│
└── features/
    ├── auth/
    │   ├── bloc/
    │   │   ├── auth_bloc.dart
    │   │   ├── auth_event.dart
    │   │   └── auth_state.dart
    │   ├── repository/
    │   │   └── auth_repository.dart
    │   └── pages/
    │       └── login_page.dart
    │
    ├── home/
    │   ├── bloc/
    │   │   ├── home_bloc.dart
    │   │   ├── home_event.dart
    │   │   └── home_state.dart
    │   └── pages/
    │       └── home_page.dart
    │
    ├── todo/
    │   ├── models/
    │   │   └── todo_model.dart
    │   ├── repository/
    │   │   └── todo_repository.dart
    │   ├── bloc/
    │   │   ├── todo_bloc.dart
    │   │   ├── todo_event.dart
    │   │   └── todo_state.dart
    │   └── pages/
    │       ├── add_todo_page.dart
    │       └── todo_list_page.dart
    │
    └── settings/
        ├── bloc/
        │   ├── settings_bloc.dart
        │   ├── settings_event.dart
        │   └── settings_state.dart
        └── pages/
            └── settings_page.dart
```

---

## 4. Skema Database SQLite

### Tabel: `users`

Digunakan untuk menyimpan kredensial login. Hanya ada **satu baris** (single user).

```sql
CREATE TABLE IF NOT EXISTS users (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT    NOT NULL DEFAULT 'user',
  password TEXT    NOT NULL DEFAULT 'user'
);
```

> Saat aplikasi pertama kali dibuka (inisialisasi DB), insert baris default:
> `INSERT INTO users (username, password) VALUES ('user', 'user')`
> Lakukan hanya jika tabel kosong.

### Tabel: `todos`

```sql
CREATE TABLE IF NOT EXISTS todos (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT    NOT NULL,
  description TEXT    NOT NULL DEFAULT '',
  due_date    TEXT    NOT NULL,          -- format: 'yyyy-MM-dd'
  category    TEXT    NOT NULL,          -- nilai: 'penting' atau 'biasa'
  is_done     INTEGER NOT NULL DEFAULT 0, -- 0 = belum selesai, 1 = selesai
  created_at  TEXT    NOT NULL           -- format: 'yyyy-MM-dd HH:mm:ss'
);
```

---

## 5. Core: `DatabaseHelper`

File: `lib/core/database/database_helper.dart`

- Implementasikan sebagai **singleton** menggunakan factory constructor.
- Nama file DB: `agenda_nusantara.db`
- Versi DB: `1`
- Jalankan `onCreate` untuk membuat kedua tabel dan insert user default.
- Expose instance melalui `DatabaseHelper.instance`.

```dart
// Struktur utama (bukan kode lengkap, hanya panduan)
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async { ... }
  Future<void> _onCreate(Database db, int version) async { ... }
}
```

---

## 6. Model: `TodoModel`

File: `lib/features/todo/models/todo_model.dart`

```dart
class TodoModel extends Equatable {
  final int? id;
  final String title;
  final String description;
  final String dueDate;      // 'yyyy-MM-dd'
  final String category;     // 'penting' | 'biasa'
  final bool isDone;
  final String createdAt;    // 'yyyy-MM-dd HH:mm:ss'

  // Constructor, copyWith, fromMap, toMap, props
}
```

---

## 7. Repository

### `AuthRepository`

File: `lib/features/auth/repository/auth_repository.dart`

Method yang harus ada:
- `Future<bool> login(String username, String password)` — query ke tabel `users`, return `true` jika cocok.
- `Future<bool> changePassword(String currentPassword, String newPassword)` — verifikasi password lama, lalu update ke password baru jika benar. Return `true` jika berhasil.
- `Future<String> getUsername()` — ambil username dari tabel `users`.

### `TodoRepository`

File: `lib/features/todo/repository/todo_repository.dart`

Method yang harus ada:
- `Future<int> insertTodo(TodoModel todo)` — insert ke tabel `todos`.
- `Future<List<TodoModel>> getAllTodos()` — ambil semua data, urutkan berdasarkan `due_date ASC`.
- `Future<int> toggleDone(int id, bool isDone)` — update kolom `is_done`.
- `Future<Map<String, int>> getSummary()` — return `{'done': X, 'notDone': Y}`.
- `Future<Map<String, int>> getDonePerDay()` — return map `{'yyyy-MM-dd': jumlahSelesai}` untuk 7 hari terakhir. Digunakan untuk chart.

---

## 8. Halaman & BLoC

### 8.1 Halaman Login (`login_page.dart`)

**Tampilan:**
- Background putih bersih.
- Di tengah layar (column, centered):
  - Icon aplikasi: gunakan `Icons.check_circle_rounded` dengan warna primary (merah gelap `#C0392B` atau merah berkesan profesional) dalam Container berukuran `100x100` dengan `borderRadius` membulat, background warna primary.
  - Nama aplikasi: **"Agenda Nusantara"** — `TextStyle(fontWeight: FontWeight.bold, fontSize: 22)`.
  - Tagline: **"Kelola tugasmu, raih harimu"** — `TextStyle(fontSize: 13, color: Colors.grey)`.
  - Jarak vertikal.
  - Label **"USERNAME"** (kecil, bold, letter-spacing).
  - `TextFormField` untuk username dengan placeholder `user`.
  - Label **"PASSWORD"**.
  - `TextFormField` untuk password dengan `obscureText: true` dan placeholder `····`.
  - `ElevatedButton` label **"LOGIN"** — lebar penuh, warna primary.

**BLoC (`AuthBloc`):**

Events:
```dart
class AuthLoginRequested extends AuthEvent {
  final String username;
  final String password;
}
```

States:
```dart
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccess extends AuthState {}
class AuthFailure extends AuthState {
  final String message;
}
```

Logika:
- Saat `AuthLoginRequested` diterima, panggil `authRepository.login(...)`.
- Jika berhasil → emit `AuthSuccess` → navigasi ke `HomePage` dengan `Navigator.pushReplacement`.
- Jika gagal → emit `AuthFailure(message: 'Username atau password salah')` → tampilkan `SnackBar` error.

---

### 8.2 Halaman Beranda (`home_page.dart`)

**Tampilan:**
- `AppBar` dengan judul **"Beranda"**.
- `SingleChildScrollView` (agar tidak overflow):
  - Greeting: **"Halo, User! 🌟"** — ambil username dari repository.
  - Tanggal hari ini dalam format Indonesia, misal **"Senin, 10 Mei 2026"** — gunakan package `intl`.
  - **Kartu Statistik** (Row, 2 kolom):
    - Kartu **"TUGAS SELESAI"** dengan angka besar berwarna primary.
    - Kartu **"BELUM SELESAI"** dengan angka besar berwarna oranye/abu.
  - **Grafik [BONUS]** — judul "TUGAS SELESAI / HARI":
    - Gunakan `BarChart` dari `fl_chart`.
    - Sumbu X: label hari (Sen, Sel, Rab, Kam, Jum, Sab, Min) berdasarkan 7 hari terakhir.
    - Sumbu Y: jumlah tugas selesai per hari.
    - Data dari `todoRepository.getDonePerDay()`.
  - **Grid 2x2 Image Button** untuk navigasi:
    - `Tambah Tugas Penting` → icon `Icons.priority_high` / `Icons.star`, warna merah.
    - `Tambah Tugas Biasa` → icon `Icons.add_task`, warna hijau.
    - `Daftar Tugas` → icon `Icons.list_alt`, warna biru.
    - `Pengaturan` → icon `Icons.settings`, warna abu.
  - Setiap tombol adalah `InkWell` / `ElevatedButton` dengan icon + label teks di bawah icon.

**BLoC (`HomeBloc`):**

Events:
```dart
class HomeLoadRequested extends HomeEvent {}
```

States:
```dart
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final int doneTasks;
  final int notDoneTasks;
  final String username;
  final Map<String, int> donePerDay;
}
class HomeError extends HomeState {}
```

Logika:
- Panggil `getSummary()` dan `getDonePerDay()` dan `getUsername()` saat `HomeLoadRequested`.
- Emit `HomeLoaded` dengan hasilnya.
- Panggil `add(HomeLoadRequested())` di `initState` halaman dan setiap kali halaman diresume (gunakan `RouteObserver` atau panggil ulang saat `Navigator.pop` dari halaman lain menggunakan `.then((_) => ...)` pada push).

---

### 8.3 Halaman Tambah Tugas Penting (`add_todo_page.dart`)

**Parameter konstruktor:** `final String category;` — halaman ini **reusable** untuk kategori `'penting'` dan `'biasa'`.

**Tampilan:**
- `AppBar` dengan judul dinamis: jika `category == 'penting'` → **"Tambah Tugas Penting"**, jika `'biasa'` → **"Tambah Tugas Biasa"**. Ada tombol back di kiri (`leading: BackButton()`).
- Badge kategori di bawah AppBar: chip/label bertuliskan **"PENTING"** (merah) atau **"BIASA"** (hijau).
- Label **"TANGGAL JATUH TEMPO"**.
- `InkWell` / `TextFormField` (readonly) yang membuka `showDatePicker` saat diklik. Tampilkan ikon kalender di prefix. Format tanggal tampil: `dd MMM yyyy` (contoh: `05 Mei 2026`). **Wajib gunakan `showDatePicker`, bukan input manual.**
- Label **"JUDUL TUGAS"**.
- `TextFormField` untuk judul dengan placeholder sesuai kategori:
  - Penting: `Contoh: Submit laporan`
  - Biasa: `Contoh: Beli buah`
- Label **"DESKRIPSI"**.
- `TextFormField` multiline untuk deskripsi dengan placeholder `Jelaskan tugas...`. Min 3 baris.
- `ElevatedButton` label **"SIMPAN"** — warna merah jika penting, hijau jika biasa, lebar penuh.

**Validasi saat SIMPAN diklik:**
- Tanggal harus dipilih (tidak boleh kosong).
- Judul tidak boleh kosong.

**BLoC (`TodoBloc`):**

Events:
```dart
class TodoAddRequested extends TodoEvent {
  final TodoModel todo;
}
class TodoLoadRequested extends TodoEvent {}
class TodoToggleDone extends TodoEvent {
  final int id;
  final bool isDone;
}
```

States:
```dart
class TodoInitial extends TodoState {}
class TodoLoading extends TodoState {}
class TodoLoaded extends TodoState {
  final List<TodoModel> todos;
}
class TodoActionSuccess extends TodoState {}
class TodoActionFailure extends TodoState {
  final String message;
}
```

Logika `TodoAddRequested`:
- Panggil `todoRepository.insertTodo(todo)`.
- Emit `TodoActionSuccess` → tampilkan `SnackBar` sukses → `Navigator.pop()` kembali ke Beranda.

---

### 8.4 Halaman Tambah Tugas Biasa

Tidak perlu file terpisah. Navigasikan ke `AddTodoPage(category: 'biasa')`. Warna tema berubah otomatis berdasarkan parameter `category`.

---

### 8.5 Halaman Daftar Tugas (`todo_list_page.dart`)

**Tampilan:**
- `AppBar` dengan judul **"Daftar Tugas"** dan tombol back.
- `ListView.builder` yang menampilkan semua tugas dari `todoRepository.getAllTodos()`.
- Setiap item list (`ListTile` atau custom `Card`):
  - **Leading:** `Checkbox` atau `GestureDetector` ikon centang — jika `isDone == true`, tampilkan ikon centang dan teks judul dicoret (`TextDecoration.lineThrough`) dan berwarna abu-abu.
  - **Title:** Judul tugas — bold jika belum selesai.
  - **Subtitle:** Format `dd MMM yyyy · Penting` atau `dd MMM yyyy · Biasa`.
  - **Trailing:** Icon `Icons.arrow_forward_ios` dengan warna:
    - Merah (`Colors.red`) jika `category == 'penting'`.
    - Hijau (`Colors.green`) jika `category == 'biasa'`.
  - Ketika item diklik (atau checkbox di-toggle), panggil event `TodoToggleDone` untuk mengubah status `is_done`.

**Jika list kosong:** Tampilkan pesan tengah layar "Belum ada tugas. Tambahkan tugas baru dari Beranda."

**BLoC:** Gunakan `TodoBloc` yang sama. Dispatch `TodoLoadRequested` di `initState`. Setelah `TodoToggleDone`, dispatch ulang `TodoLoadRequested` agar list refresh.

---

### 8.6 Halaman Pengaturan (`settings_page.dart`)

**Tampilan:**
- `AppBar` dengan judul **"Pengaturan"** dan tombol back.
- `SingleChildScrollView`:
  - Label section **"GANTI PASSWORD"**.
  - Label **"PASSWORD SAAT INI"**.
  - `TextFormField` `obscureText: true`, placeholder `····`.
  - Label **"PASSWORD BARU"**.
  - `TextFormField` `obscureText: true`, placeholder `········`.
  - `ElevatedButton` label **"SIMPAN PASSWORD"** — warna primary, lebar penuh.
  - Divider / jarak vertikal besar.
  - Label section **"DEVELOPER"**.
  - `ListTile` atau `Card` berisi:
    - **Leading:** `CircleAvatar` dengan `Icons.person` (icon default, tidak ada foto asli).
    - **Title:** `[Nama Mahasiswa]` (placeholder — ganti sesuai nama asli developer).
    - **Subtitle:** `NIM: [123456789]` (placeholder — ganti sesuai NIM asli).
    - **Trailing (atau baris ketiga):** teks `DEVELOPER APLIKASI` kecil, berwarna abu.

**BLoC (`SettingsBloc`):**

Events:
```dart
class SettingsChangePasswordRequested extends SettingsEvent {
  final String currentPassword;
  final String newPassword;
}
```

States:
```dart
class SettingsInitial extends SettingsState {}
class SettingsLoading extends SettingsState {}
class SettingsPasswordChanged extends SettingsState {}
class SettingsPasswordError extends SettingsState {
  final String message;
}
```

Logika:
- Panggil `authRepository.changePassword(currentPassword, newPassword)`.
- Jika `true` → emit `SettingsPasswordChanged` → tampilkan `SnackBar` **"Password berhasil diubah"** → kosongkan field.
- Jika `false` → emit `SettingsPasswordError(message: 'Password saat ini salah')` → tampilkan `SnackBar` error.

---

## 9. Tema & Warna (`app_theme.dart`)

```dart
// Warna utama
const Color kPrimaryColor   = Color(0xFFC0392B); // Merah — warna utama & tugas penting
const Color kSecondaryColor = Color(0xFF27AE60); // Hijau — tugas biasa
const Color kOrangeColor    = Color(0xFFE67E22); // Oranye — aksen belum selesai

// ThemeData
ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: kPrimaryColor),
  useMaterial3: true,
  fontFamily: 'Roboto',  // default Flutter
  appBarTheme: AppBarTheme(
    backgroundColor: kPrimaryColor,
    foregroundColor: Colors.white,
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kPrimaryColor,
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  ),
);
```

---

## 10. Navigasi (`app.dart` & Routing)

Gunakan navigasi `Navigator` biasa (push/pop), tidak perlu `go_router` kecuali diinginkan.

```
LoginPage
  └─ (login sukses) ──→ HomePage (pushReplacement)
                          ├─ (Tambah Tugas Penting) ──→ AddTodoPage(category: 'penting')
                          ├─ (Tambah Tugas Biasa)   ──→ AddTodoPage(category: 'biasa')
                          ├─ (Daftar Tugas)          ──→ TodoListPage
                          └─ (Pengaturan)            ──→ SettingsPage
```

Pastikan saat kembali dari `AddTodoPage` ke `HomePage`, statistik di Beranda di-refresh. Gunakan:
```dart
Navigator.push(...).then((_) => context.read<HomeBloc>().add(HomeLoadRequested()));
```

---

## 11. `main.dart`

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi database (agar tabel & user default terbuat sebelum app jalan)
  await DatabaseHelper.instance.database;
  runApp(const AgendaNusantaraApp());
}
```

Di `app.dart`, wrap `MaterialApp` dengan `MultiBlocProvider` jika diperlukan, atau buat BLoC di level halaman masing-masing menggunakan `BlocProvider`.

---

## 12. Urutan Implementasi yang Disarankan

Kerjakan dalam urutan berikut agar bisa ditest bertahap:

1. **Setup project** — buat project Flutter baru, tambahkan dependensi, buat struktur folder.
2. **DatabaseHelper** — buat singleton, buat tabel, insert user default.
3. **Model & Repository** — `TodoModel`, `AuthRepository`, `TodoRepository`.
4. **Tema** — `app_theme.dart`.
5. **Fitur Auth** — `AuthBloc` + `LoginPage`. Test login dengan user/user.
6. **Fitur Home** — `HomeBloc` + `HomePage` (data statistik dulu, chart belakangan).
7. **Fitur Todo: Add** — `TodoBloc` + `AddTodoPage`. Test simpan penting & biasa.
8. **Fitur Todo: List** — `TodoListPage`. Test toggle done.
9. **Fitur Settings** — `SettingsBloc` + `SettingsPage`. Test ganti password.
10. **Bonus: Chart** — Implementasi `fl_chart` di `HomePage` menggunakan data `getDonePerDay()`.
11. **Polish** — Periksa semua validasi, tampilan error, empty state, dan navigasi back.

---

## 13. Catatan Penting & Edge Cases

- **Hanya satu user** — tidak ada registrasi. Login hanya memverifikasi terhadap satu baris di tabel `users`.
- **DatePicker** — gunakan `showDatePicker(context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030))`. Simpan ke DB dalam format `yyyy-MM-dd`. Tampilkan ke UI dalam format `dd MMM yyyy` menggunakan `DateFormat('dd MMM yyyy', 'id_ID')` dari package `intl`.
- **Locale Bahasa Indonesia** — tambahkan `intl` dan inisialisasi locale jika diperlukan untuk nama hari/bulan dalam bahasa Indonesia.
- **Refresh Beranda** — setiap kali kembali dari `AddTodoPage` atau `TodoListPage`, Beranda harus me-refresh statistik dan chart.
- **Warna tombol AddTodoPage** — `ElevatedButton` di halaman Tambah Tugas Penting berwarna merah, di halaman Tambah Tugas Biasa berwarna hijau. Overrides tema default berdasarkan parameter `category`.
- **Placeholder Developer** — di `SettingsPage`, nama dan NIM adalah placeholder. Ganti dengan data nyata sebelum demonstrasi.
- **Tidak ada fitur hapus tugas** — sesuai spesifikasi soal, tidak ada kebutuhan delete. Jangan tambahkan fitur yang tidak diminta.

---

## 14. Checklist Fungsional (untuk Verifikasi Akhir)

- [ ] Halaman Login tampil dengan logo, nama app, field username & password, tombol LOGIN.
- [ ] Login berhasil dengan `user` / `user`.
- [ ] Login gagal menampilkan pesan error.
- [ ] Halaman Beranda menampilkan hitungan Tugas Selesai dan Belum Selesai.
- [ ] Halaman Beranda menampilkan tanggal hari ini dalam format Indonesia.
- [ ] Beranda memiliki 4 tombol navigasi dengan icon yang representatif.
- [ ] Chart bar menampilkan data tugas selesai per hari (7 hari).
- [ ] Tambah Tugas Penting: date picker berfungsi, data tersimpan dengan kategori `penting`.
- [ ] Tambah Tugas Biasa: date picker berfungsi, data tersimpan dengan kategori `biasa`.
- [ ] Daftar Tugas menampilkan semua tugas (penting & biasa).
- [ ] Arrow icon merah untuk penting, hijau untuk biasa.
- [ ] Toggle selesai berfungsi (checkbox / klik item).
- [ ] Tugas selesai ditampilkan dengan strikethrough.
- [ ] Statistik Beranda terupdate setelah aksi di halaman lain.
- [ ] Ganti password berhasil jika password lama benar.
- [ ] Ganti password gagal jika password lama salah.
- [ ] Informasi developer (placeholder) tampil di halaman Pengaturan.
- [ ] Semua halaman memiliki tombol back yang berfungsi.
- [ ] Tidak ada crash saat list tugas kosong.
