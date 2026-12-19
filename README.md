# Ứng dụng Tự Học Tiếng Trung Offline (Android / Flutter)

## Cấu trúc dự án
- `assets/chinese_offline.db`: Cơ sở dữ liệu SQLite đã được nạp sẵn 3 bài học mẫu (Từ vựng, Hội thoại, Câu hỏi kiểm tra).
- `lib/main.dart`: Màn hình Lộ trình khóa/mở khóa bài học.
- `lib/screens/lesson_detail_screen.dart`: 4 kỹ năng (Từ vựng, Nghe & Ghi âm nói, Tập viết chữ Hán, Kiểm tra).
- `lib/screens/quiz_screen.dart`: Bài kiểm tra tổng hợp (đạt >= 80% tự động mở bài tiếp theo).
- `lib/widgets/hanzi_canvas.dart`: Khung tập viết chữ Hán ô chữ điền.

## Cách đóng gói ra file APK trên máy tính
1. Giải nén thư mục `chinese_offline_app`.
2. Mở Terminal/CMD tại thư mục đó và chạy:
   ```bash
   flutter create .
   flutter pub get
   flutter build apk --release
   ```
3. File cài đặt nằm tại: `build/app/outputs/flutter-apk/app-release.apk`.
