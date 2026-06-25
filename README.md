# Sadar Gizi (Web & Mobile)

Repositori ini memuat *source code* untuk proyek **Sadar Gizi**, yang terdiri dari dua bagian utama:
1. **Sadar-Gizi mobile**: Aplikasi berbasis perangkat bergerak (mobile) yang dibangun menggunakan Flutter.
2. **SadarGiziWeb**: Aplikasi berbasis web yang memiliki *frontend* dan *backend*.

## Struktur Folder
- `Sadar-Gizi mobile/`: Berisi *source code* aplikasi Flutter untuk Android/iOS.
- `SadarGiziWeb/`: Berisi *source code* untuk aplikasi web. Di dalamnya terdapat:
  - `frontend/`: Vue/React.js frontend
  - `backend/`: Node.js/Express API server
  - `database/`: Konfigurasi dan migrasi database

## Menjalankan Proyek

### 1. Menjalankan Backend (Web)
1. Masuk ke folder backend: `cd SadarGiziWeb/backend`
2. Salin file `.env.example` menjadi `.env` dan sesuaikan kredensial databasenya.
3. Install dependensi: `npm install`
4. Jalankan server: `npm run dev` atau `npm start`

### 2. Menjalankan Frontend (Web)
1. Masuk ke folder frontend: `cd SadarGiziWeb/frontend`
2. Install dependensi: `npm install`
3. Jalankan frontend: `npm run dev`

### 3. Menjalankan Aplikasi Mobile
1. Masuk ke folder mobile: `cd "Sadar-Gizi mobile/Sadar-Gizi"`
2. Install dependensi Flutter: `flutter pub get`
3. Jalankan aplikasi: `flutter run`
