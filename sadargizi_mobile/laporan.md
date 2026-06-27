# Laporan Analisis Refaktor Backend & API Aplikasi Mobile "Sadar Gizi"

Berdasarkan analisis pada dokumentasi API Web (`SadarGiziWeb/backend/api.md`) dan source code aplikasi mobile (`Sadar-Gizi/Sadar-Gizi/lib`), ditemukan beberapa perbedaan mendasar dalam arsitektur backend, database, dan pemrosesan data.

Tujuan utama dari refaktor ini adalah untuk **menyatukan database dan API** (Single Source of Truth) antara platform Website dan Mobile, sehingga mempermudah pengembangan dan pemeliharaan ke depannya.

Berikut adalah hasil analisis perbedaan serta penyesuaian yang perlu dilakukan pada aplikasi Mobile:

---

## 1. Sistem Autentikasi (Authentication)

### Kondisi Saat Ini (Mobile):
Aplikasi mobile saat ini terhubung langsung secara *client-side* ke Firebase Authentication (menggunakan `email_auth_service.dart` dan `google_auth_service.dart`). Sesi pengguna dikelola langsung oleh SDK Firebase di dalam aplikasi.

### Target Penyesuaian (Sesuai Web API):
Sistem autentikasi pada mobile harus diubah menjadi **REST API**. Aplikasi mobile perlu mengirimkan request HTTP ke endpoint backend.
- **Register:** `POST /auth/register` dengan body JSON (name, email, password).
- **Login:** `POST /auth/login` dengan body JSON (email, password).
- **Manajemen Sesi:** Setelah login berhasil, API akan mengembalikan JWT (JSON Web Token). Aplikasi mobile harus menyimpan token ini secara lokal (misal: menggunakan `flutter_secure_storage` atau `shared_preferences`) dan menyertakannya di *header* `Authorization: Bearer <token>` pada setiap request selanjutnya (seperti `GET /auth/me`).

---

## 2. Pemrosesan Scan Gambar (OCR & Machine Learning)

### Kondisi Saat Ini (Mobile):
Pemrosesan gambar informasi nilai gizi (OCR) dan pengenalan model saat ini dijalankan secara lokal di perangkat mobile. Aplikasi mobile memanfaatkan **TensorFlow Lite** (`tflite_service.dart`) untuk menganalisis gambar.

### Target Penyesuaian (Sesuai Web API):
Beban pemrosesan ini akan dipindahkan sepenuhnya ke sisi server (Backend).
- **Proses Scan:** Aplikasi mobile cukup mengirimkan gambar melalui endpoint `POST /scan` menggunakan format `multipart/form-data`.
- Backend (Node.js/Python) akan menjalankan model YOLOv8 dan Tesseract OCR secara otomatis dan langsung menyimpan hasilnya di database server, kemudian mengembalikan JSON berisi data nutrisi (seperti kalori, gula, protein, dll).
- File `tflite_service.dart` dan model TFLite bawaan di aplikasi mobile dapat dihapus untuk mengurangi ukuran aplikasi dan meringankan beban perangkat.

---

## 3. Penyimpanan Gambar (Storage)

### Kondisi Saat Ini (Mobile):
Aplikasi mobile menggunakan **Supabase Storage** (`supabase_service.dart` dengan *bucket* `product-images`) untuk mengunggah gambar langsung dari klien ke cloud storage dan mendapatkan *Public URL*.

### Target Penyesuaian (Sesuai Web API):
- Alur ini tidak lagi diperlukan secara terpisah. Saat mobile memanggil endpoint `POST /scan`, gambar yang dikirim otomatis diolah dan disimpan oleh Backend. Path gambar (`imagePath`) akan dikembalikan bersamaan dengan response data nutrisi. Layanan Supabase Storage di sisi mobile dapat dihilangkan.

---

## 4. Manajemen Database dan Riwayat (History)

### Kondisi Saat Ini (Mobile):
Aplikasi mobile membaca dan menulis data secara langsung ke **Firebase Firestore** menggunakan *library* `cloud_firestore` (terlihat pada `consumed_products_provider.dart` dan `product_provider.dart`). Terdapat koleksi `products` dan `consumedProducts` yang diakses secara *real-time/direct*.

### Target Penyesuaian (Sesuai Web API):
Akses langsung ke database (Firestore) dari sisi klien harus **dihapus**. Seluruh interaksi data wajib melalui endpoint API backend.
- **Mengambil Riwayat:** Menggunakan `GET /history` (mendukung pagination: parameter `page` dan `limit`).
- **Mengambil Detail Riwayat:** Menggunakan `GET /scan/:id`.
- **Menghapus Riwayat:** Menggunakan `DELETE /history/:id` untuk satu data, atau `DELETE /history` untuk menghapus seluruh riwayat user.
- **Provider Migration:** File provider di mobile (`consumed_products_provider.dart`, `product_provider.dart`) harus dimodifikasi dari menggunakan SDK Firebase (`FirebaseFirestore.instance`) menjadi memanggil class *HTTP service* yang melakukan *request* (menggunakan library `http` atau `dio`) ke backend.

---

## Kesimpulan & Langkah Eksekusi (Action Plan)

Untuk mencapai objektif (1 Database, 1 API), berikut adalah urutan *action plan* untuk refaktor aplikasi mobile:

1. **Hapus Dependensi Client-Side BaaS:** Hapus package dan inisialisasi `firebase_core`, `firebase_auth`, `cloud_firestore`, `supabase_flutter`, serta dependensi TFLite di `pubspec.yaml`.
2. **Implementasi HTTP Client:** Buat `api_service.dart` (menggunakan paket `http` atau `dio`) dengan fitur interceptor untuk menyematkan *JWT Token* di *header Authorization*.
3. **Refaktor Auth:** Ubah `user_auth_provider.dart` untuk memanggil `/auth/login` dan `/auth/register`.
4. **Refaktor Scan:** Ganti logika `tflite_service.dart` dan `supabase_service.dart` dengan pemanggilan *multipart request* ke `POST /scan`.
5. **Refaktor History/Products:** Ubah `product_provider.dart` dan `consumed_products_provider.dart` untuk mengambil (fetch), membaca, dan menghapus data melalui HTTP Request ke endpoint `/history` dan `/scan/:id`.
