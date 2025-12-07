# UMKAS - Usaha Mikro Kas 💰

Aplikasi Flutter untuk manajemen keuangan dan stok produk usaha mikro.

## 🎯 Fitur Utama

✅ **Authentication**
- Login dengan email & password
- Registrasi akun baru
- Session management

✅ **Dashboard Keuangan**
- Statistik pemasukan, pengeluaran, saldo
- Bar chart pemasukan vs pengeluaran
- Pie chart distribusi pengeluaran
- Filter periode (Hari, Minggu, Bulan, Tahun)

✅ **Manajemen Transaksi**
- Tambah transaksi pemasukan & pengeluaran
- Kategori transaksi dinamis
- List transaksi dengan filter
- Delete transaksi (swipe)
- Search & sorting

✅ **Manajemen Produk**
- Tambah produk baru
- Grid view dengan kategori
- Search & filter produk
- Stock monitoring (warning jika stok rendah)
- Edit & delete produk

✅ **Laporan Keuangan**
- Laporan harian, mingguan, bulanan
- Detail tabel transaksi
- Download PDF
- Cetak laporan

✅ **Profil User**
- Edit profil
- View user information
- Pengaturan (password, notifikasi, bantuan)
- Logout

---

## 📦 Project Structure

```
lib/
├── main.dart                    # Entry point & routing setup
├── models/                      # Data models & state management
│   ├── user_model.dart
│   ├── transaction_model.dart
│   ├── product_model.dart
│   ├── auth_provider.dart
│   ├── transaction_provider.dart
│   └── product_provider.dart
├── screens/                     # UI screens
│   ├── auth/
│   ├── home/
│   ├── transactions/
│   ├── products/
│   ├── reports/
│   └── profile/
├── widgets/                     # Reusable UI components
│   └── custom_widgets.dart
└── utils/                       # Utilities & helpers
    ├── constants.dart
    ├── theme.dart
    ├── validators.dart
    └── date_format_utils.dart
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2 atau lebih baru
- Dart SDK 3.9.2 atau lebih baru

### Installation

1. **Clone/Download Project**
   ```bash
   git clone <repository-url>
   cd myapp
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run Application**
   ```bash
   flutter run
   ```

---

## 🎨 Design System

### Color Palette
| Color | Hex | Usage |
|-------|-----|-------|
| Primary | #00897B | Main brand color |
| Secondary | #26C6DA | Accent elements |
| Success | #43A047 | Income, positive |
| Error | #E53935 | Expense, negative |
| Warning | #FDD835 | Low stock alerts |
| Accent | #FF6F00 | Special highlights |

### Typography
- **Heading XLarge**: 32px Bold
- **Heading Large**: 28px Bold
- **Heading Medium**: 24px Bold
- **Heading Small**: 20px Bold
- **Body Large**: 16px Normal
- **Body Medium**: 14px Normal
- **Body Small**: 12px Normal

### Spacing Scale
- XSmall: 4px
- Small: 8px
- Medium: 16px
- Large: 24px
- XLarge: 32px

---

## 📊 State Management

Menggunakan **Provider Pattern** untuk state management yang clean dan efisien.

### Providers

#### AuthProvider
```dart
- Properties: currentUser, isLoggedIn, isLoading
- Methods: login(), register(), logout(), updateProfile()
```

#### TransactionProvider
```dart
- Properties: transactions, totalIncome, totalExpense, balance
- Methods: addTransaction(), updateTransaction(), deleteTransaction(), 
          getTransactionsByCategory(), getTransactionsByType()
```

#### ProductProvider
```dart
- Properties: products, totalProducts, lowStockProducts
- Methods: addProduct(), updateProduct(), deleteProduct(), 
          getProductsByCategory(), searchProducts()
```

---

## 🔐 Authentication Flow

```
Splash Screen
    ↓
Check isLoggedIn
    ↙         ↘
  TRUE      FALSE
    ↓         ↓
 Home     LoginScreen
Screen      ↓
        Registrasi/Login
            ↓
         Success
            ↓
        HomeScreen
```

---

## 💾 Data Models

### User
```dart
User {
  String id,
  String name,
  String email,
  String? phoneNumber,
  String? companyName,
  DateTime createdAt,
}
```

### Transaction
```dart
Transaction {
  String id,
  String userId,
  String title,
  double amount,
  TransactionType type,      // income | expense
  String category,
  String? description,
  DateTime date,
  DateTime createdAt,
}
```

### Product
```dart
Product {
  String id,
  String userId,
  String name,
  String? description,
  double price,
  int stock,
  String category,
  DateTime createdAt,
  DateTime? updatedAt,
}
```

---

## 📱 Screenshots Preview

### Screens Available
1. **Login Screen** - User authentication
2. **Register Screen** - New account creation
3. **Dashboard** - Financial overview with charts
4. **Transactions** - Transaction management
5. **Products** - Product inventory
6. **Reports** - Financial reports
7. **Profile** - User profile & settings

---

## 🛠️ Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.0              # State management
  fl_chart: ^0.61.0            # Charts & visualization
  intl: ^0.20.2                # Localization & formatting
  device_preview: ^1.2.0       # Device preview
  cupertino_icons: ^1.0.8      # iOS icons
```

---

## 🧪 Testing the App

### Test Scenarios

1. **Authentication**
   - ✅ Login dengan email & password valid
   - ✅ Registrasi akun baru
   - ✅ Validation error handling

2. **Transactions**
   - ✅ Tambah transaksi pemasukan
   - ✅ Tambah transaksi pengeluaran
   - ✅ Filter transaksi
   - ✅ Delete transaksi

3. **Products**
   - ✅ Tambah produk
   - ✅ Search produk
   - ✅ Filter kategori
   - ✅ Stock status

4. **Dashboard**
   - ✅ Display statistik
   - ✅ Charts rendering
   - ✅ Period filter

5. **Navigation**
   - ✅ Bottom nav working
   - ✅ Screen transition smooth
   - ✅ FAB buttons functional

---

## 🔄 Navigation Routes

```
'/' or '/home'           → HomeScreen
'/login'                 → LoginScreen
'/register'              → RegisterScreen
'/add-transaction'       → AddTransactionScreen
'/add-product'           → AddProductScreen
```

---

## 📝 Coding Standards

- Folder structure terorganisir dengan baik
- Consistent naming convention
- Separation of concerns (screens, models, widgets, utils)
- Reusable components
- Input validation
- Error handling
- Responsive design

---

## 🚀 Future Enhancements

### Phase 1: Backend Integration
- [ ] Firebase Authentication
- [ ] Firestore/Realtime Database
- [ ] Cloud backup
- [ ] Real-time sync

### Phase 2: Advanced Features
- [ ] Invoice/Receipt generation
- [ ] Data export (PDF, Excel)
- [ ] Multi-user support
- [ ] Advanced analytics
- [ ] Budget planning

### Phase 3: Polish & Distribution
- [ ] Dark mode
- [ ] Multi-language support
- [ ] Push notifications
- [ ] Offline mode
- [ ] Unit & widget tests
- [ ] App Store deployment

---

## 💡 Tips & Best Practices

1. **State Management**
   - Gunakan Consumer untuk listen perubahan
   - Hindari nested Consumer
   - Use context.read() untuk one-time access

2. **Performance**
   - Gunakan ListView.builder untuk list panjang
   - Optimize images
   - Lazy load data

3. **UI/UX**
   - Consistent spacing menggunakan constants
   - Reuse widgets
   - Provide feedback (SnackBar, Dialog)
   - Handle empty states

4. **Error Handling**
   - Validasi semua input
   - Try-catch untuk async operations
   - User-friendly error messages

---

## 📞 Support & Questions

Untuk informasi lebih lanjut atau bantuan, silakan referensi:
- UI_DOCUMENTATION.md - Dokumentasi lengkap UI
- Code comments - Penjelasan di dalam kode
- Flutter official docs - https://flutter.dev

---

## 📄 License

MIT License - Feel free to use this project

---

## 🎉 Selamat Menggunakan!

Semoga aplikasi ini membantu Anda mengelola keuangan usaha mikro dengan lebih baik!

**Created with ❤️ using Flutter**

---

### Version
- App Version: 1.0.0
- Flutter SDK: 3.9.2+
- Dart SDK: 3.9.2+
- Platform: Android, iOS, Windows, Web (dengan adjustment)
