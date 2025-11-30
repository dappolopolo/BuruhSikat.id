# Buruh Sikat - Aplikasi Cuci Sepatu

Aplikasi mobile untuk layanan cuci dan perawatan sepatu berbasis online yang beroperasi khusus di wilayah Sleman, Yogyakarta.

## 📱 Informasi Aplikasi

- **Nama Aplikasi**: Buruh Sikat
- **Platform**: Android (Flutter)
- **Backend**: Node.js + Express
- **Database**: Hive (Local Database)
- **Wilayah Operasional**: Sleman, Yogyakarta (Radius 5km dari toko)

## 🎯 Fitur Utama

### 1. Autentikasi & Keamanan

- ✅ Login dengan enkripsi password (SHA-256)
- ✅ Register akun baru
- ✅ Session management menggunakan Hive (tanpa Firebase)
- ✅ Auto-logout saat session expired

### 2. Location Based Service (LBS)

- ✅ Integrasi GPS dengan Geolocator
- ✅ Validasi radius 5km dari lokasi toko
- ✅ Permission handling untuk lokasi
- ✅ Perhitungan jarak real-time

### 3. Notifikasi Native Android

- ✅ Notifikasi status pesanan (menunggu, dijemput, diproses, selesai, dikirim)
- ✅ Flutter Local Notifications
- ✅ Real-time notification updates

### 4. Layanan Cuci Sepatu

- Deep Clean - Rp 25.000
- Fast Clean - Rp 15.000
- Repair - Rp 35.000
- Whitening - Rp 30.000
- Repaint - Rp 50.000
- Unyellowing - Rp 40.000

### 5. Konversi Mata Uang & Waktu

- ✅ Currency Converter (IDR ke USD, EUR, dll)
- ✅ Time Zone Converter (WIB ke UTC, dll)
- ✅ Integrasi dengan API External

### 6. Fitur Tambahan

- ✅ Sistem koin/poin loyalitas
- ✅ Kode referral
- ✅ Riwayat pesanan
- ✅ Saran & kesan untuk mata kuliah
- ✅ Profile management

## 🛠️ Tech Stack

### Frontend (Flutter)

- **State Management**: Provider
- **Local Database**: Hive
- **Encryption**: crypto package
- **Location Services**: geolocator, permission_handler, google_maps_flutter
- **Notifications**: flutter_local_notifications
- **HTTP Client**: http, dio
- **UI Components**: carousel_slider, cached_network_image, qr_flutter
- **Formatting**: intl

### Backend (Node.js)

- **Framework**: Express.js
- **Middleware**: CORS, Body-Parser
- **Environment**: dotenv

## 📦 Instalasi

### Prerequisites

- Flutter SDK (≥3.0.0)
- Node.js (≥16.0.0)
- Android Studio / VS Code
- Postman (untuk testing API)

### Setup Flutter App

```bash
# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build --delete-conflicting-outputs

# Run aplikasi
flutter run
```

### Setup Backend API

```bash
# Masuk ke folder backend
cd backend

# Install dependencies
npm install

# Run server (development)
npm run dev

# Atau run production
npm start
```

Server akan berjalan di `http://localhost:3000`

## 🔧 Konfigurasi

### Update API Base URL

Edit file `lib/utils/constants.dart`:

```dart
static const String apiBaseUrl = 'http://YOUR_IP_ADDRESS:3000/api';
```

Ganti `YOUR_IP_ADDRESS` dengan IP lokal komputer Anda (bisa dicek dengan `ipconfig` di Windows atau `ifconfig` di Mac/Linux).

### Update Koordinat Toko

Jika koordinat toko berbeda, edit di `lib/utils/constants.dart`:

```dart
static const double tokoLatitude = -7.7524;  // Latitude toko
static const double tokoLongitude = 110.4151; // Longitude toko
static const double maxRadiusKm = 5.0;       // Radius maksimal
```

## 📱 Permissions (Android)

Tambahkan permissions di `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

## 🧪 Testing

### Test Backend API dengan Postman

1. Import collection: `backend/buruh_sikat_api.postman_collection.json`
2. Start backend server
3. Test semua endpoints

### Test Flutter App

```bash
flutter test
```

## 📊 Struktur Project

```
buruh_sikat/
├── lib/
│   ├── models/          # Data models (User, Order, Service, Session)
│   ├── screens/         # UI screens
│   │   ├── auth/        # Login, Register
│   │   └── main/        # Home, Orders, Profile, Feedback
│   ├── services/        # Business logic
│   └── utils/           # Constants, helpers
├── backend/
│   ├── server.js
│   └── package.json
└── README.md
```

## 🎓 Requirement Tugas Akhir

### ✅ Checklist Requirement

- [x] Login dengan enkripsi (tidak pakai Firebase)
- [x] Session management dengan Hive
- [x] Database Hive untuk local storage
- [x] LBS (Location Based Service) dengan koordinat
- [x] GPS permission & validasi radius
- [x] Notifikasi native Android
- [x] API lokal (dapat dijalankan di Postman)
- [x] Konversi mata uang
- [x] Konversi waktu/timezone
- [x] UI/UX menarik (referensi Shooe.id)
- [x] Fitur saran & kesan

## 🚀 Deployment

### Build APK

```bash
flutter build apk --release
```

APK akan tersimpan di `build/app/outputs/flutter-apk/app-release.apk`

---

**Catatan**: Aplikasi ini dibuat untuk keperluan tugas akhir mata kuliah Pemrograman Aplikasi Mobile.
