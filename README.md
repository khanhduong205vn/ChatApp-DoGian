# Ứng dụng Chat Đơn Giản (Simple Chat App)

[![Flutter](https://flutter.dev/images/logo/flutter-logo-sharing.png)](https://flutter.dev)

## Giới thiệu

Ứng dụng Chat Đơn Giản là dự án bài tập lớn môn **Lập Trình Mobile** tại Trường Đại học Đại Nam.  
**Nhóm thực hiện:** Nhóm 15  
- Hà Huy Khánh Dương (11771020207)  
- Nguyễn Hà Phương (11771020555)  
- Nguyễn Thị Hiền (11771020253)  

**Giảng viên hướng dẫn:** Ths. Lê Thái Bảo  

Ứng dụng được xây dựng bằng **Flutter/Dart**, mô phỏng một app chat cơ bản hoạt động **offline** với lưu trữ cục bộ bằng SQLite. Hỗ trợ đăng ký/đăng nhập, chat văn bản/hình ảnh, quản lý hội thoại, và dashboard admin.

## 🎯 Tính năng chính

### Người dùng (User)
- Đăng ký/Đăng nhập tài khoản
- Tạo & quản lý hội thoại (1-1)
- Gửi/nhận tin nhắn văn bản & hình ảnh
- Tìm kiếm hội thoại
- Xóa hội thoại (với xác nhận)

### Quản trị viên (Admin)
- Dashboard thống kê & biểu đồ
- Quản lý danh sách người dùng (CRUD)
- Xem chi tiết & xóa tài khoản

### Kỹ thuật
- **Cơ sở dữ liệu:** SQLite (bảng `users`, `messages`)
- **Lưu trữ phụ:** Hive, SharedPreferences
- **State Management:** `setState()`, Provider
- **Validation:** Email, mật khẩu, dữ liệu rỗng
- **UI/UX:** Hỗ trợ ảnh, biểu đồ (fl_chart)

## 🏗️ Kiến trúc hệ thống

```
UI Layer (Screens)
   ↓
Business Logic (Services)
   ↓
Data Layer (SQLite, Hive)
```

### Thiết kế CSDL SQLite
#### Bảng `users`
| Cột      | Kiểu     | Mô tả                  |
|----------|----------|------------------------|
| id       | INTEGER  | PK, auto-increment     |
| name     | TEXT     | Họ tên                |
| email    | TEXT     | UNIQUE, đăng nhập     |
| password | TEXT     | Mật khẩu              |
| isAdmin  | INTEGER  | 0: User, 1: Admin     |

#### Bảng `messages`
| Cột          | Kiểu     | Mô tả                     |
|--------------|----------|---------------------------|
| id           | INTEGER  | PK                       |
| conversationId | TEXT   | ID hội thoại             |
| sender       | TEXT     | Người gửi                |
| content      | TEXT     | Nội dung văn bản         |
| timestamp    | INTEGER  | Thời gian (Unix)         |
| imagePath    | TEXT     | Đường dẫn ảnh            |

**Conversation ID:** Tạo từ cặp user (đơn giản hóa cho 1-1 chat).

## 📱 Giao diện (Screenshots)

### Đăng nhập & Đăng ký
![Đăng nhập]<img width="108" height="240" alt="dangNhap" src="https://github.com/user-attachments/assets/984432a7-f197-44c0-81f2-8384f19842a9" />

![Đăng ký] <img width="108" height="240" alt="DangKy" src="https://github.com/user-attachments/assets/c3f5ff7e-a7fe-4737-bdba-9f875721b260" />


### Chat & Hội thoại
![Danh sách hội thoại]<img width="108" height="240" alt="MenuChat" src="https://github.com/user-attachments/assets/1a1c21f6-beb4-483d-9dc1-0c01b54e954c" />

![Chi tiết chat]<img width="108" height="240" alt="chat" src="https://github.com/user-attachments/assets/95118b64-721b-4c71-bace-225a55346215" />

![Thêm hội thoại]<img width="108" height="240" alt="themban" src="https://github.com/user-attachments/assets/bdaf4bdb-1419-46f9-952c-93ab5cc02c34" />


### Admin Dashboard
![Admin Menu]<img width="108" height="240" alt="Admin_menu" src="https://github.com/user-attachments/assets/f30b338a-bf79-4f38-b53e-f1df92c34c74" />

![Admin Analytics]<img width="108" height="240" alt="Admin_anly" src="https://github.com/user-attachments/assets/88b2af66-3742-487e-9e48-617979d55ef3" />

![Quản lý người dùng]<img width="108" height="240" alt="Admin_nguoidung" src="https://github.com/user-attachments/assets/5117f994-2271-4186-a323-7170e0eaaf07" />


## 🚀 Cài đặt & Chạy

### Yêu cầu
- Flutter SDK ≥ 3.0
- Dart ≥ 2.18
- Android Studio / VS Code
- Thiết bị Android (hoặc emulator)

### Các bước
```bash
# Clone repo (nếu có code)
git clone <repo-url>
cd tieuthuyet

# Cài dependencies
flutter pub get

# Chạy app
flutter run
```

### Dependencies chính (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  sqflite: ^2.3.0
  hive: ^2.2.3
  image_picker: ^1.0.4
  fl_chart: ^0.68.0
  path_provider: ^2.1.1
```

## 📂 Cấu trúc thư mục (Đề xuất)
```
lib/
├── models/     # User, Message
├── services/   # DB helpers, CRUD
├── screens/    # Login, ChatList, ChatDetail, AdminDashboard
├── providers/  # State management
└── main.dart
```

## 🔒 Bảo mật & Hạn chế
- **Offline-only:** Không realtime sync
- Mật khẩu lưu plain-text (cần hash trong production)
- Không backend/server
- 1-1 chat only (chưa group chat)

## 📈 Kết quả & Đánh giá
- Hoạt động ổn định trên Android
- Đáp ứng đầy đủ yêu cầu bài tập lớn
- Nền tảng mở rộng: Realtime (Firebase), auth nâng cao, push notifications

## Hướng phát triển tương lai
- Tích hợp Firebase (Realtime DB, Auth)
- Group chat & online status
- Encryption end-to-end
- Push notifications
- Multi-platform (iOS, Web)
- Clean Architecture (MVVM/Bloc)

## 📚 Tài liệu tham khảo
- [Flutter Docs](https://docs.flutter.dev/)
- [sqflite](https://pub.dev/packages/sqflite)
- Báo cáo chi tiết: `1771020207_HaHuyKhanhDuong_LapTrinhMobile.pdf`

## 👥 Liên hệ
Nhóm 15 - Khoa CNTT, ĐH Đại Nam  
Hà Nội, 2026

---

**Cảm ơn quý thầy cô và bạn bè đã hỗ trợ!** 🎉

