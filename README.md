# Course Explorer v2

Putu Indah Susanti - 2415051079

Aplikasi Flutter untuk menampilkan daftar course dengan layout responsif,
navigasi, favorites, dan state management menggunakan Provider.

## Arah Dependency

```
Screen / Widget  ->  Provider  ->  Repository  ->  Service (data source)
                                                        |
                                                  assets/data/*.json
```

Aturan yang dipakai:

- Screen dan widget hanya berbicara dengan Provider.
- Provider hanya memanggil Repository.
- Repository hanya memanggil Service.
- Service satu-satunya yang membaca sumber data (`rootBundle`, `jsonDecode`).
- Layer bawah tidak pernah mengimpor layer di atasnya.

## Tanggung Jawab Setiap Folder

| Folder / File | Tanggung jawab |
|---|---|
| `lib/main.dart` | Titik masuk aplikasi. Merangkai Service, Repository, dan Provider, lalu menjalankan `MyApp`. |
| `lib/constants.dart` | Nilai tetap aplikasi (nama, NIM, daftar skill). |
| `lib/models/` | Bentuk data (`Course`) dan parsing JSON lewat `fromJson()`. Tidak mengenal UI. |
| `lib/services/` | Membaca sumber data (JSON asset). Tidak mengenal widget, Provider, atau `BuildContext`. |
| `lib/repositories/` | Menyediakan API data sederhana (`getCourses()`) bagi Provider dan menyembunyikan asal data. |
| `lib/providers/` | State aplikasi: daftar course, loading, error, dan favorites. Memanggil `notifyListeners()` saat state berubah. |
| `lib/screens/` | Halaman penuh (Home, Courses, Favorites, Profile, Detail, Form Feedback) dan `MainShell` untuk navigasi responsif. |
| `lib/screens/experiments/` | Halaman latihan praktikum (debugging, ValueNotifier, ChangeNotifier, Provider). Bukan bagian alur utama aplikasi. |
| `lib/widgets/` | Bagian UI yang dipakai ulang (`CourseCard`, kartu ringkasan, layout breakpoint). |
| `lib/utils/` | Fungsi bantu kecil, misalnya jumlah kolom berdasarkan lebar layar. |

## Hasil Audit

| Pemeriksaan | Hasil |
|---|---|
| Screen atau widget memanggil `rootBundle` / `jsonDecode` | Tidak ada. Hanya ada di `services/course_service.dart`. |
| `CourseService` mengandung widget atau UI | Tidak ada. Hanya mengimpor `dart:convert`, `flutter/services.dart`, dan model. |
| Provider menyimpan `BuildContext` sebagai state | Tidak ada. `CourseProvider` tidak memakai `BuildContext`. |
| Layer bawah mengimpor layer atas | Tidak ada. Model, service, repository, dan provider tidak mengimpor screens atau widgets. |
| Halaman utama (Home, Courses, Favorites, Detail) memakai Service atau Repository langsung | Tidak ada. Semuanya hanya memakai `CourseProvider`. |

Catatan temuan: tiga halaman latihan di `screens/experiments/`
(`async_state_page`, `change_notifier_page`, `state_debug_page`) mengimpor
repository atau service langsung karena membuat Provider sendiri untuk
simulasi. Ini hanya untuk latihan dan tidak dipakai oleh alur utama aplikasi.

## Menjalankan

```
flutter pub get
flutter run
```
## Endpoint REST

| Item | Isi |
|---|---|
| Base URL | https://course-api-pearl.vercel.app |
| Endpoint | GET /courses |
| Status code | 200 OK |
| Resource | courses |

Field JSON: `id`, `code`, `title`, `credits`, `status`
(status: planned, active, done)

## Database (Supabase)

Tabel `courses`: id, code, title, credits, status, created_at.
Skema lengkap ada di `docs/supabase_schema.sql`.

Catatan keamanan: policy RLS bersifat permisif dan hanya untuk
laboratorium. Bukan pola produksi.

## Course Data Manager (Pertemuan 7)

Pengembangan Course Explorer v2: data dari Supabase (PostgreSQL) dengan
operasi CRUD lengkap (SELECT, INSERT, UPDATE, DELETE).

Alur: Screen -> CourseProvider -> CourseRepository -> CourseDataSource
(CourseSupabaseService atau CourseApiService).

Data source aktif dipilih satu baris di `lib/main.dart`.

## Tahap 17: Debugging, Network Failure, dan Security Check

Error handling dipusatkan di `lib/utils/error_handler.dart` dan diterapkan
pada `CourseApiService`, `CourseSupabaseService`, `HttpGetPage`, serta
halaman uji `lib/screens/experiments/error_security_lab_page.dart`
(dapat dibuka dari menu Profile > **Uji Error Handling (Tahap 17)**).

| Kasus | Penanganan |
|---|---|
| A - HTTP 404 | Pesan informatif `Endpoint tidak ditemukan (HTTP 404)...` + tombol `Retry` lewat `ErrorView`. |
| B - Tidak Ada Internet | `ClientException`, `SocketException` (deteksi lintas platform termasuk web), dan `TimeoutException` (10 detik) ditangani tanpa crash. |
| C - JSON Mapping Error | `FormatException` dan `TypeError` (misal nama key JSON berubah) ditangkap dan ditampilkan secara informatif. |
| D - Supabase RLS / Permission | Kode PostgREST `42501` (`PGRST301`/`PGRST302`) dan `rows.isEmpty` pada update/delete diterjemahkan sebagai penolakan akses/RLS. |
| E - Duplicate / Invalid Data | Kode `23505` (duplikat), `23514` (check constraint), `23502` (not null), dan `22P02` (tipe data) dipetakan ke pesan jelas. |

### Security Checklist
- Tidak ada `service_role` key di source code maupun riwayat commit (hanya publishable/anon key untuk project latihan).
- Tidak ada password atau token pribadi di repository.
- File `.env` dan `.env.*` di-ignore oleh `.gitignore` (`!.env.example`) dan tidak di-commit.
- Data sensitif/credential tidak ditampilkan pada UI maupun log error.
- RLS/policy di Supabase dipahami sebagai lapisan keamanan backend.
- Validasi UI (`CourseFormPage`) tidak menggantikan validasi dan authorization backend.

## Pertemuan 7: Informasi Tambahan

Putu Indah Susanti - 2415051079 - PTI 5C

Catatan: bagian "Arah Dependency", "Tanggung Jawab Setiap Folder", dan
"Hasil Audit" di atas menggambarkan struktur Pertemuan 6. Sejak Pertemuan 7,
`assets/data` dan `course_service.dart` tidak lagi menjadi sumber data.

Struktur sekarang:
Screen -> CourseProvider -> CourseRepository -> CourseDataSource
(CourseSupabaseService aktif, atau CourseApiService untuk REST)

Konfigurasi Supabase ada di `lib/config/supabase_config.dart`
(hanya publishable/anon key).