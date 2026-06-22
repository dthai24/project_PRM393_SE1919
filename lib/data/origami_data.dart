// lib/data/origami_data.dart
import '../models/origami_model.dart';

// 1. Khai báo danh sách dữ liệu động toàn cục để Thêm/Sửa/Xóa
List<OrigamiGuide> globalOrigamiGuides = [
  OrigamiGuide(
    id: '1',
    name: 'Easy Paper Crane',
    difficulty: 'Dễ',
    imagePath: 'images/logo.png',
    steps: [
      'Bước 1: Gấp đôi tờ giấy hình vuông theo đường chéo.',
      'Bước 2: Gấp các góc vào tâm để tạo hình kim cương.',
      'Bước 3: Kéo phần cánh và đầu lên tạo hình chim hạc.'
    ],
  ),
  OrigamiGuide(
    id: '2',
    name: 'Medium Lotus',
    difficulty: 'Trung bình',
    imagePath: 'images/logo.png',
    steps: [
      'Bước 1: Gấp 4 góc của tờ giấy vào tâm vuông.',
      'Bước 2: Lật mặt sau và tiếp tục gấp các góc vào tâm.',
      'Bước 3: Lật ngược các cánh hoa từ dưới lên tạo hình hoa sen.'
    ],
  ),
  OrigamiGuide(
    id: '3',
    name: 'Hard Dragon',
    difficulty: 'Khó',
    imagePath: 'images/logo.png',
    steps: [
      'Bước 1: Tạo lưới nếp gấp kích thước 32x32.',
      'Bước 2: Gom nếp xếp phần vảy dọc theo sống lưng.',
      'Bước 3: Tạo hình chi tiết râu rồng, chân và đuôi.'
    ],
  ),
];

// 2. Khai báo phiên đăng nhập giả lập để kiểm tra phân quyền (Admin / User)
// Nếu muốn thử tài khoản User thường: Đổi 'role' thành 'USER' và 'isAdmin' thành false
Map<String, dynamic> currentUserSession = {
  'username': 'Admin Ryugami',
  'role': 'ADMIN', 
  'isAdmin': true, 
};