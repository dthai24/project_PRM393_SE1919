import 'dart:io'; // Để làm việc với File hệ thống
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Thư viện chuẩn để đọc rootBundle và ByteData
import 'routes/app_routes.dart';

class UserProfileScreen extends StatelessWidget {
  UserProfileScreen({super.key}); // Đã bỏ const để sử dụng danh sách ảnh động

  // Giả lập dữ liệu người dùng 
  final String userName = "Nguyễn Văn A";
  final String userEmail = "user@gmail.com";
  final int completedFolds = 14; 

  // 🔥 Danh sách ảnh thực tế nằm trong thư mục origami_app/images/ của bạn
  // Thêm bao nhiêu ảnh vào đây thì GridView sẽ hiển thị bấy nhiêu ô tương ứng
  final List<String> userPhotos = [
    'fox.jpg',
    'fox.jpg',
    'fox.jpg',
  ];

  Map<String, dynamic> _getBadgeInfo(int folds) {
    if (folds >= 25) {
      return {"title": "👑 Huyền Thoại Origami", "color": Colors.amberAccent, "nextMoke": 25};
    } else if (folds >= 20) {
      return {"title": "🐉 Bậc Thầy Ryugami", "color": Colors.redAccent, "nextMoke": 25};
    } else if (folds >= 15) {
      return {"title": "🦅 Nghệ Nhân Khát Vọng", "color": Colors.purpleAccent, "nextMoke": 20};
    } else if (folds >= 10) {
      return {"title": "📐 Thợ Gấp Khéo Léo", "color": Colors.cyanAccent, "nextMoke": 15};
    } else if (folds >= 5) {
      return {"title": "👶 Tập Sự Gấp Giấy", "color": Colors.greenAccent, "nextMoke": 10};
    } else {
      return {"title": "🌱 Tân Thủ Nhập Môn", "color": Colors.white70, "nextMoke": 5};
    }
  }

  void _showImageOptions(BuildContext context, String imageName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF3D2658),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Tùy chọn hình ảnh",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: const Icon(Icons.zoom_in, color: Colors.amberAccent),
                title: const Text("Phóng to ảnh", style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _showZoomedImage(context, imageName);
                },
              ),
              ListTile(
                leading: const Icon(Icons.download, color: Colors.greenAccent),
                title: const Text("Tải về điện thoại", style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _downloadImage(context, imageName); // Gọi hàm xử lý tải thật trực tiếp
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _showZoomedImage(BuildContext context, String imageName) {
    showDialog(
      context: context,
      barrierColor: Colors.black87, // Đã sửa lỗi Colors.black90 thành Colors.black87 chuẩn
      builder: (context) {
        return Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.asset(
                  'images/$imageName',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.broken_image, color: Colors.white30, size: 80);
                  },
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: Material(
                color: Colors.transparent,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 🔥 ĐÃ CẬP NHẬT BIẾN THỂ AN TOÀN: Ghi file trực tiếp vào /storage/emulated/0/Download bypass lỗi JNI
  Future<void> _downloadImage(BuildContext context, String imageName) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.greenAccent),
            ),
            SizedBox(width: 15),
            Text("Đang trích xuất và tải ảnh xuống..."),
          ],
        ),
        duration: Duration(seconds: 1),
      ),
    );

    try {
      // 1. Đọc dữ liệu ảnh từ Assets dưới dạng bytes
      ByteData data = await rootBundle.load('images/$imageName');
      List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      // 2. Chỉ định thẳng thư mục Download gốc của máy Android (Bypass hoàn toàn path_provider)
      const String finalDownloadPath = '/storage/emulated/0/Download';
      
      // Tự động tạo thư mục nếu chưa tồn tại
      final Directory downloadDir = Directory(finalDownloadPath);
      if (!downloadDir.existsSync()) {
        downloadDir.createSync(recursive: true);
      }

      // 3. Khởi tạo đường dẫn file kèm mốc thời gian để tránh trùng tên file cũ
      String fileFullPath = '$finalDownloadPath/origami_${DateTime.now().millisecondsSinceEpoch}_$imageName';
      File file = File(fileFullPath);
      await file.writeAsBytes(bytes);

      if (!context.mounted) return;
      // 4. Báo thành công rực rỡ khi hoàn thành
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text("Thành công! Ảnh đã lưu vào thư mục Download của thiết bị."),
              ),
            ],
          ),
          duration: Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("Lỗi khi tải ảnh: ${e.toString()}"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeInfo = _getBadgeInfo(completedFolds);
    final String currentBadge = badgeInfo["title"];
    final Color badgeColor = badgeInfo["color"];
    final int nextMilestone = badgeInfo["nextMoke"];

    double progress = completedFolds / nextMilestone;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3D2658),
              Color(0xFF6B2F68),
              Color(0xFF9E3F7C),
              Color(0xFFC1498C),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- HÀNG TIÊU ĐỀ (BACK BUTTON) ---
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // --- AVATAR NGƯỜI DÙNG ---
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: badgeColor, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: badgeColor.withOpacity(0.3),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const CircleAvatar(
                              radius: 55,
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.person, size: 65, color: Colors.white),
                            ),
                          ),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: badgeColor,
                            child: const Icon(Icons.workspace_premium, size: 18, color: Color(0xFF3D2658)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // --- TÊN & EMAIL ---
                      Text(userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(userEmail, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.6))),
                      const SizedBox(height: 12),

                      // --- HIỂN THỊ DANH HIỆU ĐƯỢC ĐỀ XUẤT ---
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: badgeColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: badgeColor.withOpacity(0.4), width: 1.5),
                        ),
                        child: Text(
                          currentBadge,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: badgeColor, letterSpacing: 0.5),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // --- KHỐI KÍNH MỜ THỐNG KÊ TIẾN TRÌNH DANH HIỆU ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withOpacity(0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Thành tích gấp", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                                Text("$completedFolds / $nextMilestone Mẫu", style: TextStyle(color: badgeColor, fontSize: 15, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 10,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              completedFolds >= 25
                                  ? "🎉 Chúc mừng! Bạn đã đạt danh hiệu tối cao cao nhất!"
                                  : "Gấp thêm ${nextMilestone - completedFolds} mẫu để mở khóa cấp bậc tiếp theo.",
                              style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // --- 📸 GALLERY CỦA NGƯỜI DÙNG (Hiển thị lưới 3 cột) ---
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16.0),
                            child: Text(
                              "📸 Thư viện gấp của tôi",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          userPhotos.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: Text(
                                      "Chưa có bức ảnh nào được thêm vào thư viện.",
                                      style: TextStyle(color: Colors.white60, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,       // Chia lưới đều thành 3 cột vuông vắn
                                    crossAxisSpacing: 10,    // Khoảng cách hàng ngang giữa các ảnh
                                    mainAxisSpacing: 10,     // Khoảng cách hàng dọc giữa các ảnh
                                    childAspectRatio: 1.0,   // Tỉ lệ hình vuông 1:1 ngăn lỗi kéo dọc thành danh sách
                                  ),
                                  itemCount: userPhotos.length, // Đọc chính xác độ dài danh sách, thêm từng cái một
                                  itemBuilder: (context, index) {
                                    final imageName = userPhotos[index];

                                    return GestureDetector(
                                      onTap: () => _showImageOptions(context, imageName),
                                      child: Stack(
                                        children: [
                                          // Ảnh chính
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.12),
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(color: Colors.white24),
                                            ),
                                            child: ClipRRect(
                                              borderRadius: const BorderRadius.all(Radius.circular(12)),
                                              child: Image.asset(
                                                'images/$imageName',
                                                fit: BoxFit.cover,
                                                width: double.infinity,
                                                height: double.infinity,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return const Center(
                                                    child: Icon(Icons.broken_image, color: Colors.white30, size: 28),
                                                  );
                                                },
                                              ),
                                            ),
                                          ),
                                          // Icon tải xuống góc trên bên phải
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: GestureDetector(
                                              onTap: () => _downloadImage(context, imageName),
                                              child: Container(
                                                width: 30,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  color: Colors.black.withOpacity(0.55),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.download_rounded,
                                                  color: Colors.white,
                                                  size: 17,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      
                      // --- HÀNG CHỨC NĂNG (LOGOUT) ---
                      ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        tileColor: Colors.white.withOpacity(0.05),
                        leading: const Icon(Icons.logout, color: Colors.redAccent),
                        title: const Text("Đăng xuất tài khoản", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                        trailing: const Icon(Icons.chevron_right, color: Colors.white30),
                        onTap: () {
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}