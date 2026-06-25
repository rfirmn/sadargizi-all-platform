# Rincian Jobdesk & Laporan Pengembangan SadarGiziWeb

Dokumen ini menyajikan pembagian tugas yang mendalam serta laporan teknis mengenai fitur-fitur yang telah berhasil diimplementasikan dalam pengembangan aplikasi SadarGiziWeb.

---

## 1. Frontend Developer (UI/UX & Client Logic)

**Peran:** Bertanggung jawab penuh atas antarmuka pengguna, alur navigasi (state flow), dan interaksi perangkat keras (kamera) di sisi browser.

### Rincian Jobdesk:
- **Arsitektur Frontend:** Membangun fondasi menggunakan **React (Vite)** dengan pola functional components dan hooks.
- **State Management:** Mengelola state kompleks untuk alur scanning (Pilih -> Preview -> Scan -> Hasil).
- **Integrasi Device:** Mengimplementasikan akses kamera melalui browser dan konversi gambar ke format Blob/File untuk pengiriman API.
- **Visualisasi Data:** Mengubah data mentah JSON dari backend menjadi tampilan visual Nutri-Score yang menarik dan informatif.

### Laporan Hasil Kerja (Implemented):
- **Flow Control (`Home.jsx`):** Mengimplementasikan sistem *State Machine* sederhana (Select, Camera, Preview, Scanning, Result, Error) untuk menjamin UX yang mulus.
- **Hardware Integration:**
    - `CameraCapture.jsx`: Akses stream kamera, pengambilan frame, dan penanganan aspek rasio.
    - `ImageUpload.jsx`: Penanganan drag-and-drop dan preview gambar dari sistem file lokal.
- **Visualisasi Skor:** `NutriScoreDisplay.jsx` yang menampilkan Grade (A-E) dengan pewarnaan dinamis dan rincian nutrisi per 100g vs Total.
- **Feedback Real-time:** `ScanProgress.jsx` yang memberikan indikator visual saat backend sedang memproses gambar menggunakan AI.

---

## 2. Backend Developer (API & Data Management)

**Peran:** Membangun infrastruktur server yang aman, skalabel, dan mampu menangani proses pengolahan gambar serta manajemen data pengguna.

### Rincian Jobdesk:
- **API Design:** Merancang endpoint RESTful yang efisien untuk autentikasi, scanning, dan riwayat.
- **Database Engineering:** Merancang skema relasi antara user dan record hasil scan menggunakan PostgreSQL/MySQL.
- **Security:** Implementasi JWT (JSON Web Token) untuk proteksi endpoint dan hashing password untuk keamanan user.
- **File Handling:** Mengelola penyimpanan file gambar menggunakan Multer dan penyajian file statis untuk kebutuhan history.

### Laporan Hasil Kerja (Implemented):
- **Core Server (`app.js`):** Setup Express dengan middleware CORS, Rate Limiting, dan static routing untuk direktori `/uploads`.
- **Database Schema:** Implementasi tabel `users` dan `scan_records` (via Knex Migrations) yang menyimpan hasil analisis nutrisi secara detail.
- **Auth System:** Endpoint `/register` dan `/login` yang sudah terintegrasi dengan middleware `auth.js` untuk verifikasi identitas di setiap request sensitif.
- **History Management:** Controller yang memungkinkan user melihat riwayat scan secara paginasi (`history.controller.js`) dan menghapus data secara permanen.

---

## 3. AI/ML & Vision Engineer (Intelligence Engine)

**Peran:** Mengembangkan "otak" aplikasi yang mampu memahami konten gambar dan menerjemahkannya menjadi informasi nutrisi numerik.

### Rincian Jobdesk:
- **Inference Pipeline:** Mengintegrasikan model deteksi objek YOLOv8 dalam format ONNX ke dalam runtime Node.js.
- **Computer Vision:** Melakukan preprocessing gambar (sharpening, contrast adjustment, scaling) untuk meningkatkan akurasi pembacaan teks.
- **OCR Orchestration:** Mengelola engine Tesseract.js untuk melakukan ekstraksi teks pada area (bounding box) tertentu.
- **Data Science Logic:** Mengembangkan algoritma untuk menghitung Nutri-Score berdasarkan standar internasional yang disederhanakan.

### Laporan Hasil Kerja (Implemented):
- **ONNX Inference Engine (`inference.service.js`):** 
    - Implementasi *Letterbox* preprocessing untuk menjaga aspek rasio gambar.
    - Post-processing menggunakan Non-Maximum Suppression (NMS) untuk mendapatkan koordinat label nutrisi yang akurat.
- **OCR Engine (`ocr.service.js`):**
    - Integrasi `sharp` untuk melakukan *upscaling* 5x dan manipulasi kontras sebelum teks dibaca.
    - Konfigurasi `Tesseract Worker` dengan whitelist karakter untuk mengurangi noise pada hasil pembacaan angka.
- **Nutri-Score Calculator (`nutriscore.js`):** Implementasi logika poin positif/negatif untuk Energi, Gula, Lemak, dan Natrium guna menentukan Grade A hingga E.

---

## 4. Fullstack & Systems Engineer (Integration & Orchestration)

**Peran:** Menghubungkan semua bagian menjadi satu sistem yang utuh (End-to-End) dan memastikan performa serta stabilitas aplikasi.

### Rincian Jobdesk:
- **System Orchestration:** Menghubungkan alur upload gambar dari frontend ke pipeline AI di backend dan akhirnya ke database.
- **Data Transformation:** Merancang fungsi pembersihan data (Cleaning) untuk menangani hasil OCR yang seringkali mengandung noise atau karakter yang tidak diinginkan.
- **Centralized Error Handling:** Menjamin aplikasi tidak crash saat terjadi kegagalan hardware atau error pada model AI.
- **Project Structure:** Menetapkan standar penamaan, folder, dan manajemen environment variables.

### Laporan Hasil Kerja (Implemented):
- **Scan Controller (`scan.controller.js`):** Mengorkestrasi 4 tahap utama:
    1. Penerimaan file gambar via Multer.
    2. Pemanggilan `runInference` (Deteksi Bounding Box).
    3. Pemanggilan `processAndOCR` (Ekstraksi Teks).
    4. Penyimpanan hasil akhir ke Database dalam satu siklus request-response.
- **Data Cleaning (`clean.js`):**
    - Implementasi Regex untuk membersihkan karakter non-numerik dari hasil OCR.
    - Logika *Normalisasi* untuk mengonversi nilai nutrisi ke basis "Per 100g" atau "Per Serving".
- **Global Config:** Manajemen koneksi database dan environment variable (`env.js`, `database.js`) untuk memudahkan perpindahan dari lingkungan development ke produksi.

---

## Tabel Rincian Implementasi Teknis

| Modul | Penanggung Jawab | Status | Teknologi Utama |
| :--- | :--- | :--- | :--- |
| **User Auth** | Backend Developer | 100% | JWT, Bcrypt, Knex |
| **Object Detection** | AI Engineer | 100% | YOLOv8 (ONNX), ORT-Node |
| **OCR Pipeline** | AI Engineer | 100% | Tesseract.js, Sharp |
| **Scan Orchestrator** | Fullstack Engineer | 100% | Express, UUID, Multer |
| **UI State Flow** | Frontend Developer | 100% | React Hooks, Context API |
| **Nutri-Score Logic** | AI & Fullstack | 100% | Pure JS, Health Standards |
| **History Feature** | Backend Developer | 100% | PostgreSQL/MySQL, Knex |

---
*Dokumen ini merupakan laporan komprehensif atas status pengembangan SadarGiziWeb saat ini.*
