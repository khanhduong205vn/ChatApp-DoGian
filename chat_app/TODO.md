# MVVM Reorganization TODO

## Mục tiêu: Tổ chức lại cấu trúc dự án theo mô hình MVVM

### Cấu trúc mới:
```
lib/
├── main.dart
├── models/           # Data models (giữ nguyên)
├── services/         # Data services (giữ nguyên)
├── viewmodels/       # ✅ ViewModels
│   ├── auth_viewmodel.dart
│   ├── chat_viewmodel.dart
│   ├── dashboard_viewmodel.dart
│   └── user_viewmodel.dart
└── views/           # ✅ Screens (từ screens/)
    ├── login_screen.dart
    ├── register_screen.dart
    ├── dashboard_screen.dart
    ├── admin_screen.dart
    ├── chat_screen.dart
    ├── chat_detail_screen.dart
    ├── new_chat_screen.dart
    ├── user_list_screen.dart
    └── user_detail_screen.dart
```

## Tiến độ:

- [x] 1. Tạo thư mục `viewmodels/` với 4 ViewModels
- [x] 2. Tạo thư mục `views/` với tất cả screens
- [x] 3. Tạo `auth_viewmodel.dart` (đăng nhập, đăng ký)
- [x] 4. Tạo `chat_viewmodel.dart` (chat logic)
- [x] 5. Tạo `dashboard_viewmodel.dart` (dashboard logic)
- [x] 6. Tạo `user_viewmodel.dart` (quản lý users)
- [x] 7. Cập nhật `main.dart` với ViewModels providers
- [x] 8. Cập nhật imports trong các screen files
- [x] 9. Xóa thư mục `screens/` cũ
- [ ] 10. Test và kiểm tra hoạt động

## Hoàn thành: 9/10

