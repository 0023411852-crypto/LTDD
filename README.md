# 📱 Daily News & Weather Portal

[![Version](https://img.shields.io/badge/Version-1.5.8-blue.svg)](https://github.com/0023411852-crypto/LTDD)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.3+-0175C2.svg?logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-green.svg?logo=android)](https://www.android.com)
[![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28.svg?logo=firebase)](https://firebase.google.com)

> **Đề tài 5:** Ứng dụng đọc tin tức tổng hợp kết hợp dự báo thời tiết, có bảng điều khiển quản trị và đồng bộ dữ liệu qua Firebase.

---

## 🌟 Tính năng chính

### Dành cho người dùng
- 📰 **Tin tức đa nguồn:** gom tin từ các báo điện tử Việt Nam qua RSS, phân theo chuyên mục, tìm kiếm và lưu bài yêu thích.
- 🔥 **Tin tiêu điểm tự động:** trang chủ tự chọn **5 tin nóng** từ nhiều lĩnh vực khác nhau (ưu tiên tin khẩn cấp, sau đó tin mới nhất).
- ✍️ **Bài do Ban Biên Tập đăng:** bài tự viết của admin hiển thị trong ứng dụng, đọc ngay trong app.
- 🌤️ **Thời tiết thời gian thực:** dùng Open-Meteo và định vị GPS, dự báo theo giờ và 7 ngày cho các tỉnh/thành Việt Nam, kèm hiệu ứng thời tiết động.
- 🔔 **Thông báo thông minh:** tự nhận diện **tin nóng/khẩn cấp** (bão lũ, hỏa hoạn, động đất...), cảnh báo thời tiết nguy hiểm và bản tin thời tiết 07:00 sáng. Có chống lặp thông báo và công tắc bật/tắt trong Cài đặt.
- 🎨 **Giao diện Material 3:** chế độ Sáng / Tối / Theo hệ thống, chỉnh cỡ chữ đọc báo, tự tải ảnh, xóa bộ nhớ đệm.
- 🔐 **Tài khoản:** đăng ký, đăng nhập bằng **Email và mật khẩu** (Firebase Authentication), có thể dùng app ở chế độ khách.

### Dành cho quản trị viên
Bảng quản trị gồm 5 tab:

| Tab | Chức năng |
| :--- | :--- |
| **Dashboard** | Số liệu tổng quan, lối tắt thao tác nhanh |
| **Tin tức** | Đăng bài mới, **sửa**, xóa bài; duyệt / ẩn bài; bộ lọc *Tin nóng tự động*, *Tin tự đăng*, *Đã duyệt*, *Chờ duyệt* |
| **Danh mục** | Thêm / xóa / bật-tắt nguồn RSS; chỉnh số bài tối đa và thời gian lưu cho từng nguồn |
| **Tài khoản** | Xem danh sách người dùng đã đăng ký, xóa tài khoản, **cấp / thu hồi quyền admin** |
| **Báo cáo** | Thống kê nguồn tin và bài viết |

- Bài tự đăng có thể **giữ vĩnh viễn** hoặc **tự hết hạn** sau 1, 3, 7, 30 ngày.
- Chỉ **admin gốc** (`llinh0be@gmail.com`, đăng nhập bằng tài khoản Firebase thật và đã xác minh email) mới cấp được quyền admin cho người khác.

---

## 🔄 Dữ liệu đồng bộ qua Firebase

| Dữ liệu | Nơi lưu | Ai ghi được |
| :--- | :--- | :--- |
| Bài viết của admin | `articles` | Admin |
| Danh sách nguồn RSS | `config/categories` | Admin |
| Danh bạ tài khoản (email, tên) | `userDirectory/<uid>` | Chủ tài khoản; admin đọc |
| Quyền admin phụ | `admins/<uid>` | Chỉ admin gốc |
| Hồ sơ, yêu thích, thông báo | `users/<uid>/...` | Chủ tài khoản |
| Thông báo phát cho mọi người | `broadcasts` | Admin |

Nhờ vậy, nguồn RSS và bài viết do admin thêm sẽ hiện **trên mọi thiết bị**. Một số cài đặt cá nhân (giao diện, cỡ chữ, nguồn đang chọn, lịch sử tìm kiếm) vẫn lưu cục bộ trên từng máy bằng `SharedPreferences`.

> ⚠️ Mọi quy tắc bảo mật nằm trong [`database.rules.json`](database.rules.json). Sau khi sửa file này **phải publish lên Firebase** thì mới có hiệu lực (xem mục *Triển khai Firebase Rules*).

---

## 🏗️ Kiến trúc dự án

Mô hình **Feature-First + Provider**: tách Giao diện (presentation), Quản lý trạng thái (providers / controllers) và Dịch vụ (services).

```text
lib/
├── core/                  # Theme, widget dùng chung
├── features/
│   ├── admin/             # Quản trị: dashboard, news, categories, users, statistics
│   ├── auth/              # Đăng nhập / đăng ký, phân quyền
│   ├── favorites/         # Bài viết & địa điểm yêu thích
│   ├── home/              # Trang chủ: thời tiết, 5 tin nóng, dòng tin
│   ├── navigation/        # Splash và thanh điều hướng chính
│   ├── news/              # Danh sách tin, chi tiết bài viết
│   ├── notifications/     # Hộp thư thông báo
│   ├── profile/           # Thông tin tài khoản
│   ├── search/            # Tìm kiếm tin tức / thời tiết
│   ├── settings/          # Giao diện, thông báo, bộ nhớ tạm
│   └── weather/           # Dự báo chi tiết, chọn thành phố
├── models/                # Article, Weather, AppNotification
├── services/              # News, Content (Firebase), Weather, thông báo, nhận diện tin nóng
├── firebase_options.dart
└── main.dart              # Khởi tạo Firebase và MultiProvider
```

Các tệp khác: `database.rules.json` (Security Rules), `firebase.json` + `.firebaserc` (triển khai rules), `contracts/` (OpenAPI cho Open-Meteo và Firebase), `docs/DANH_SACH_NGUON_RSS.md` (danh sách RSS gợi ý), `test/` (kiểm thử và k6 load test).

---

## 🚀 Cài đặt & chạy

### Yêu cầu
- Flutter 3.x (Dart ≥ 3.3), Android SDK.
- Một project Firebase có bật **Authentication (Email/Password)** và **Realtime Database**. Cấu hình hiện tại trỏ tới project `linh-4782e`; nếu dùng project riêng, thay `lib/firebase_options.dart` và `android/app/google-services.json`, đồng thời đổi `rootAdminEmail` trong `lib/features/auth/providers/auth_provider.dart` và email trong `database.rules.json`.

### Chạy từ mã nguồn
```bash
git clone https://github.com/0023411852-crypto/LTDD.git
cd LTDD
flutter pub get
flutter run
```

Để xem nhanh trên trình duyệt (cần có thư mục `web/`, tạo bằng `flutter create --platforms=web .`):
```bash
flutter run -d web-server --web-port 8082
```
> Bản web chỉ để xem trước: không mở được bài gốc bằng WebView, và RSS có thể bị chặn bởi CORS.

### Đóng gói APK
```bash
flutter build apk --release
```
> ⚠️ **Gradle không đọc được đường dẫn chứa ký tự có dấu** (ví dụ `D:\mã nguồn mở`). Hãy build từ một thư mục không dấu, ví dụ `C:\ltdd_build`.
>
> APK hiện ký bằng khóa debug, đủ để cài thử. Trước khi đưa lên Google Play cần tạo keystore riêng. Muốn cài đè lên bản cũ mà không mất dữ liệu, hãy giữ nguyên `applicationId`, cùng khóa ký và **tăng số build** trong `pubspec.yaml`.

### Triển khai Firebase Rules
Cách 1 (thủ công): mở Firebase Console, **Realtime Database**, tab **Rules**, dán nội dung `database.rules.json`, bấm **Publish**.

Cách 2 (dòng lệnh):
```bash
npx firebase-tools login
npx firebase-tools deploy --only database
```

### Thiết lập lần đầu
1. Tạo tài khoản Firebase cho email admin gốc (Authentication, Users) và đảm bảo email đã xác minh.
2. Đăng nhập app bằng tài khoản đó, vào **Quản trị, Danh mục** để thêm các nguồn RSS (xem `docs/DANH_SACH_NGUON_RSS.md`). Ứng dụng không cài sẵn nguồn tin.

---

## 📈 Lịch sử phiên bản (tóm tắt)

| Phiên bản | Thay đổi chính |
| :--- | :--- |
| **1.5.8** | Admin gốc cấp / thu hồi quyền admin; bỏ đăng nhập Google và Facebook |
| **1.5.7** | Đồng bộ nguồn RSS và danh bạ tài khoản qua Firebase; 5 tin nóng tự động; sửa bài viết; bỏ ô link gốc; sửa lỗi WebView trên web |
| 1.5.x | Tách provider theo feature, bật/tắt nguồn RSS, bài tự viết nội bộ |
| 1.1.0 | Splash, tìm kiếm có bộ lọc, 63 tỉnh/thành, thông báo phân luồng |

---

## 👥 Nhóm phát triển & Giấy phép
- **Repository:** https://github.com/0023411852-crypto/LTDD
- **Mục đích:** dự án học tập và nghiên cứu môn Lập trình thiết bị di động. Repo hiện chưa kèm tệp giấy phép (`LICENSE`).
