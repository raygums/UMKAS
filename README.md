# UMKAS - Sistem Manajemen Bisnis

Aplikasi manajemen bisnis berbasis Flutter dan Firebase untuk mengelola produk, transaksi, dan laporan keuangan dengan tampilan modern dan profesional.

## 🚀 Quick Start

### Prasyarat
- Flutter SDK (v3.35.5+)
- Android Studio / VS Code
- Firebase Account
- Java JDK 11+

### Install & Run

1. **Clone repository:**
   ```bash
   git clone <repository-url>
   cd UMKAS
   ```

2. **Setup Flutter App:**
   ```bash
   cd myapp
   flutter pub get
   flutter run
   ```

3. **Setup Firebase:**
   - Buat project di [Firebase Console](https://console.firebase.google.com)
   - Enable Authentication (Email/Password)
   - Enable Cloud Firestore
   - Enable Storage
   - Download `google-services.json` ke `android/app/`

📖 **Dokumentasi Lengkap:** Lihat [SETUP_GUIDE.md](SETUP_GUIDE.md)

## 📱 Fitur Utama

### ✅ Authentication & Profile
- Register & Login dengan validasi
- Edit Profile (nama, telepon, nama bisnis)
- Change Password dengan reauthentication
- Logout & Session Management

### ✅ Dashboard Interaktif
- Card statistik real-time (Total Pemasukan, Pengeluaran, Produk, Stok Rendah)
- **Grafik Bar Pemasukan vs Pengeluaran** dengan:
  - Summary cards dengan color coding
  - Y-axis smart formatting (K, M, B)
  - Gradient bars dengan rounded corners
  - Interactive tooltips
  - Grid lines dan borders yang rapi
- Pie Chart Distribusi Pemasukan (by category)
- Pie Chart Distribusi Pengeluaran (by category)
- Filter periode: Hari Ini, Minggu Ini, Bulan Ini, Tahun Ini

### ✅ Manajemen Produk
- Grid view dengan layout optimal (aspect ratio 0.85)
- Compact card design dengan spacing efisien
- Filter by kategori (Elektronik, Fashion, Makanan, dll)
- Search by nama produk
- Add, Edit, Delete produk
- Status stok dengan badge (Low Stock / Available)
- Upload gambar produk (Firebase Storage)
- Icon gradient background

### ✅ Manajemen Transaksi
- Tambah transaksi Pemasukan & Pengeluaran
- Kategori otomatis berdasarkan tipe
- Input dengan date picker dan currency formatter
- Deskripsi opsional
- History transaksi dengan filter

### ✅ Laporan Keuangan
- Filter periode transaksi
- **Filter tipe transaksi** (Semua, Pemasukan, Pengeluaran)
- Summary cards: Total Pemasukan, Pengeluaran, Saldo
- List transaksi terfilter dengan sort by date
- Transaction count badge
- Tanpa tombol PDF/Print (focused on digital experience)

## 🛠 Tech Stack

**Frontend:**
- Flutter 3.35.5 & Dart
- Provider 6.0.0 (State Management)
- Firebase Auth (Authentication)
- Cloud Firestore (Database)
- Firebase Storage (File Upload)
- FL Chart 0.68.0 (Grafik & Visualisasi)
- Material Design 3 (UI/UX)

**Backend:**
- Firebase Authentication
- Cloud Firestore (NoSQL Database)
- Firebase Storage (Image Storage)
- Firebase Security Rules

**Development:**
- Gradle 8.12
- JVM: 2048MB Heap, 512MB Metaspace
- Hot Reload untuk development cepat

## 📁 Struktur Project

```
UMKAS/
├── myapp/                          # Flutter Application
│   ├── lib/
│   │   ├── main.dart              # Entry point
│   │   ├── models/                # Data Models & Providers
│   │   │   ├── auth_provider.dart
│   │   │   ├── product_model.dart
│   │   │   ├── product_provider.dart
│   │   │   ├── transaction_model.dart
│   │   │   ├── transaction_provider.dart
│   │   │   └── user_model.dart
│   │   ├── screens/               # UI Screens
│   │   │   ├── auth/              # Login & Register
│   │   │   ├── home/              # Dashboard
│   │   │   ├── products/          # Product Management
│   │   │   ├── transactions/      # Transaction Management
│   │   │   ├── reports/           # Financial Reports
│   │   │   └── profile/           # Profile & Settings
│   │   │       ├── profile_screen.dart
│   │   │       └── change_password_screen.dart
│   │   ├── services/              # Firebase Services
│   │   │   └── firebase_auth_service.dart
│   │   ├── utils/                 # Utilities & Helpers
│   │   │   ├── constants.dart
│   │   │   ├── theme.dart
│   │   │   └── date_format_utils.dart
│   │   └── widgets/               # Reusable Widgets
│   │       └── custom_widgets.dart
│   ├── android/                   # Android Config
│   │   ├── app/
│   │   │   ├── build.gradle.kts
│   │   │   └── google-services.json
│   │   └── gradle.properties      # JVM Settings
│   └── pubspec.yaml               # Dependencies
│
├── backend/                        # Node.js Backend (Legacy/Optional)
│   ├── routes/
│   ├── config/
│   └── middleware/
│
├── README.md                       # This file
├── SETUP_GUIDE.md                 # Setup instructions
├── BACKEND_INTEGRATION.md         # API documentation
├── DATABASE_QUERIES.md            # Database info
├── CHECKLIST.md                   # Development checklist
└── setup.bat                      # Windows setup script
```

## 🎨 UI/UX Features

### Design System
- **Material Design 3** dengan color scheme konsisten
- **Professional Cards** dengan elevation dan shadows
- **Gradient Backgrounds** untuk visual appeal
- **Rounded Corners** (8-12px) untuk modern look
- **Color Coding:** 
  - Success (Green): Pemasukan, Available Stock
  - Error (Red): Pengeluaran, Low Stock
  - Warning (Yellow): Alerts
  - Primary (Teal): CTAs, Icons

### Responsive Layout
- Grid view dengan aspect ratio optimal
- Compact spacing untuk efficient screen usage
- ScrollView untuk content panjang
- Adaptive sizing untuk berbagai screen sizes

### Interactive Elements
- **Touch Feedback** dengan InkWell ripple
- **Loading States** dengan CircularProgressIndicator
- **Success Dialogs** dengan icons dan animations
- **Error Handling** dengan SnackBars
- **Form Validation** real-time
- **Search & Filter** instant

## 🔐 Keamanan

- Password hashing via Firebase Auth
- Email/Password authentication
- Reauthentication untuk password change
- Session management dengan auto-logout
- Input validation di client dan server
- Firebase Security Rules untuk data access control
- Secure token storage

## 🚀 Performance Optimizations

- **Gradle:** JVM heap 2048MB, Metaspace 512MB
- **Provider State Management** untuk efficient rebuilds
- **Image Caching** via Firebase Storage
- **Lazy Loading** untuk list panjang
- **Hot Reload** untuk development speed
- **Optimized Build:** Release mode dengan minification

## 📊 Key Metrics

- **Charts:** Bar Chart, 2x Pie Charts
- **Real-time Updates:** Via Firestore listeners
- **Filters:** 4 periode + 3 transaction types
- **Categories:** 4 product categories + custom
- **Validation:** Comprehensive form validation
- **Error Handling:** User-friendly messages

## 🐛 Known Issues & Solutions

### Gradle Issues
- **Metaspace Error:** Fixed dengan `XX:MaxMetaspaceSize=512m`
- **Heap Space:** Fixed dengan `Xmx2048m`

### UI Issues
- **Product Card Overflow:** Fixed dengan aspect ratio 0.85
- **Chart Label Overlap:** Fixed dengan reservedSize dan proper formatting
- **Space Management:** Fixed dengan fixed spacing instead of Spacer

## 📝 Development Notes

### Recent Updates
- ✅ Profile edit functionality implemented
- ✅ Password change with reauthentication
- ✅ Improved bar chart dengan smart Y-axis
- ✅ Optimized product card layout
- ✅ Fixed async callback errors
- ✅ Removed unnecessary menu items

### Future Enhancements
- [ ] Profile photo upload
- [ ] Email verification
- [ ] Forgot password flow
- [ ] Two-factor authentication
- [ ] Export reports to PDF
- [ ] Multi-currency support
- [ ] Dark mode
- [ ] Notifications

## 📚 Documentation

- [SETUP_GUIDE.md](SETUP_GUIDE.md) - Setup lengkap step-by-step
- [BACKEND_INTEGRATION.md](BACKEND_INTEGRATION.md) - API documentation
- [DATABASE_QUERIES.md](DATABASE_QUERIES.md) - Database schema
- [CHECKLIST.md](CHECKLIST.md) - Development checklist
- [UI_DOCUMENTATION.md](myapp/UI_DOCUMENTATION.md) - UI components guide

## 🤝 Contributing

1. Fork repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📄 License

ISC License - See LICENSE file for details

## 👨‍💻 Developer

**Expert Developer Team**
- UI/UX Design Expert
- Flutter/Dart Expert
- Firebase Integration Expert
- Quality Assurance Expert

## 📞 Support

Untuk pertanyaan, bug reports, atau feature requests:
- Open issue di GitHub repository
- Email: [your-email@example.com]

---

**Version:** 1.0.0  
**Last Updated:** December 7, 2025  
**Status:** ✅ Production Ready
