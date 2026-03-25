---
title: Sơ đồ ERD Hệ thống Chat App
description: Sơ đồ quan hệ thực thể cho ứng dụng chat sử dụng SQLite
---

# Sơ đồ ERD của Hệ thống Chat App

## Mô tả cơ sở dữ liệu
Hệ thống sử dụng **SQLite** (`chat_app.db`) với 2 bảng chính:

### 1. Bảng `users`
| Trường     | Kiểu     | Mô tả                  | Ràng buộc     |
|------------|----------|------------------------|---------------|
| `id`       | INTEGER  | ID người dùng          | PRIMARY KEY AUTOINCREMENT |
| `name`     | TEXT     | Tên hiển thị           |               |
| `email`    | TEXT     | Email (đăng nhập)      | UNIQUE        |
| `password` | TEXT     | Mật khẩu (plain text)  |               |
| `isAdmin`  | INTEGER  | Quyền admin (0/1)      |               |

### 2. Bảng `messages`
| Trường        | Kiểu     | Mô tả                          | Ràng buộc |
|---------------|----------|--------------------------------|-----------|
| `id`          | INTEGER  | ID tin nhắn                    | PRIMARY KEY AUTOINCREMENT |
| `conversationId` | TEXT  | ID cuộc trò chuyện (e.g. \"user1_user2\") |           |
| `sender`      | TEXT     | Tên người gửi (ref User.name)  |           |
| `content`     | TEXT     | Nội dung tin nhắn              |           |
| `timestamp`   | INTEGER  | Thời gian (milliseconds)       |           |
| `imagePath`   | TEXT     | Đường dẫn ảnh (nullable)       |           |

## Sơ đồ ERD (Mermaid)

```mermaid
erDiagram
    USER {
        int id PK
        string name
        string email UK
        string password
        int isAdmin
    }
    
    MESSAGE {
        int id PK
        string conversationId
        string sender FK
        string content
        int timestamp
        string imagePath
    }
    
    USER ||--o{ MESSAGE : \"gửi (sender)\"
    %% Ghi chú: conversationId đại diện cho quan hệ many-to-many giữa 2 users
    %% Parse conversationId = \"userA_userB\" để lấy participants
```

## Giải thích quan hệ
- **User 1:N Message**: Một user gửi nhiều tin nhắn (`sender` tham chiếu `User.name`).
- **ConversationId**: 
  - Định dạng: `\"tên_user1_tên_user2\"` (luôn sắp xếp alphabet?).
  - Đại diện cuộc trò chuyện 1:1 giữa 2 users (không có bảng riêng).
  - Để lấy người nhận: parse và loại trừ `sender`.
- **Không có FK cứng**: Do thiết kế đơn giản (SQLite mobile), chỉ ràng buộc logic.
- **Hive bổ sung**: Cache users trong Hive, nhưng SQLite là nguồn chính.

## Ví dụ dữ liệu
- Users: admin@example.com (admin=true), user1@example.com.
- Messages: conversationId=\"admin_user1\", sender=\"admin\", content=\"Hello!\".

ERD này bao quát toàn bộ hệ thống quản lý user và chat tin nhắn.

