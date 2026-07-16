import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'data/session_manager.dart';
import 'data/user_service.dart';
import 'data/theme_manager.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final UserService _userService = UserService();

  String userName = "Đang tải...";
  String userEmail = "Đang tải...";
  int completedFolds = 0;
  int points = 0;
  int streak = 0;
  String userAvatar = "";
  String activeFrame = "none";
  bool _isLoading = false;

  List<String> userPhotos = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final cachedName = await SessionManager.getUsername();
    final cachedEmail = await SessionManager.getEmail();
    
    setState(() {
      if (cachedName != null) userName = cachedName;
      if (cachedEmail != null) userEmail = cachedEmail;
    });

    setState(() {
      _isLoading = true;
    });
    final profile = await _userService.getProfile();
    setState(() {
      _isLoading = false;
      if (profile != null) {
        userName = profile['username'] ?? '';
        userEmail = profile['email'] ?? '';
        completedFolds = (profile['completedOrigami'] as List?)?.length ?? 0;
        points = profile['points'] ?? 0;
        streak = profile['streak'] ?? 0;
        userAvatar = profile['avatar'] ?? '';
        activeFrame = profile['activeFrame'] ?? 'none';
        userPhotos = List<String>.from(profile['galleryPhotos'] ?? []);
      }
    });
  }

  Future<void> _selectAndUploadAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      final base64Image = base64Encode(bytes);

      setState(() {
        _isLoading = true;
      });

      final result = await _userService.updateAvatar(base64Image);

      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          userAvatar = result['avatar'] ?? '';
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã cập nhật ảnh đại diện thành công!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Lỗi cập nhật ảnh đại diện!')),
          );
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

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

  void _showBadgeDetailDialog(BuildContext context, String currentBadge, Color badgeColor) {
    final List<Map<String, dynamic>> allBadges = [
      {
        "title": "👑 Huyền Thoại Origami",
        "milestone": "25+ mẫu đã gấp",
        "description": "Cấp độ cao nhất dành cho các nghệ nhân gấp giấy huyền thoại.",
        "folds": 25,
        "color": Colors.amberAccent,
      },
      {
        "title": "🐉 Bậc Thầy Ryugami",
        "milestone": "20-24 mẫu đã gấp",
        "description": "Danh hiệu cao quý dành cho người có thể biến giấy thành rồng phượng.",
        "folds": 20,
        "color": Colors.redAccent,
      },
      {
        "title": "🦅 Nghệ Nhân Khát Vọng",
        "milestone": "15-19 mẫu đã gấp",
        "description": "Đạt đến độ chín chắn với đôi tay tài hoa, tự do sáng tạo.",
        "folds": 15,
        "color": Colors.purpleAccent,
      },
      {
        "title": "📐 Thợ Gấp Khéo Léo",
        "milestone": "10-14 mẫu đã gấp",
        "description": "Các đường gấp của bạn đã sắc sảo, chính xác và có độ khó cao.",
        "folds": 10,
        "color": Colors.cyanAccent,
      },
      {
        "title": "👶 Tập Sự Gấp Giấy",
        "milestone": "5-9 mẫu đã gấp",
        "description": "Bước đầu vững vàng trong nghệ thuật gấp giấy truyền thống.",
        "folds": 5,
        "color": Colors.greenAccent,
      },
      {
        "title": "🌱 Tân Thủ Nhập Môn",
        "milestone": "0-4 mẫu đã gấp",
        "description": "Dành cho người mới bắt đầu làm quen với các nếp gấp cơ bản.",
        "folds": 0,
        "color": Colors.white70,
      },
    ];

    final currentBadgeInfo = allBadges.firstWhere(
      (b) => currentBadge.contains(b["title"].substring(2)),
      orElse: () => allBadges.last,
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: ThemeManager.getGradientColors().first,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Hệ Thống Danh Hiệu',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'DANH HIỆU SỞ HỮU',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white60, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: currentBadgeInfo["color"].withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: currentBadgeInfo["color"].withOpacity(0.3), width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              currentBadgeInfo["title"],
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: currentBadgeInfo["color"]),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: currentBadgeInfo["color"].withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${completedFolds} mẫu',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: currentBadgeInfo["color"]),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentBadgeInfo["description"],
                          style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Yêu cầu: ${currentBadgeInfo["milestone"]}',
                          style: const TextStyle(fontSize: 11, color: Colors.white38, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'DANH SÁCH DANH HIỆU & MỐC ĐẠT ĐƯỢC',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white60, letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 10),
                  ...allBadges.map((badge) {
                    final bool isCurrent = currentBadgeInfo["title"] == badge["title"];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.02),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent ? badge["color"].withOpacity(0.4) : Colors.white.withOpacity(0.05),
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  badge["title"],
                                  style: TextStyle(
                                    fontSize: 14, 
                                    fontWeight: FontWeight.bold, 
                                    color: isCurrent ? badge["color"] : Colors.white
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  badge["description"],
                                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isCurrent ? badge["color"].withOpacity(0.15) : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badge["milestone"],
                              style: TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: isCurrent ? badge["color"] : Colors.white60
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đóng'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showImageOptions(BuildContext context, String imageName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ThemeManager.getGradientColors().first,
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
                  _downloadImage(context, imageName);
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
      barrierColor: Colors.black87,
      builder: (context) {
        return Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: _buildGalleryImageWidget(
                  imageName,
                  fit: BoxFit.contain,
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

  Widget _buildGalleryImageWidget(String imageName, {BoxFit fit = BoxFit.cover}) {
    if (imageName.startsWith('data:image') || (!imageName.contains('/') && !imageName.contains('\\') && imageName.length > 100)) {
      try {
        final cleanBase64 = imageName.contains(',') ? imageName.split(',')[1] : imageName;
        return Image.memory(
          base64Decode(cleanBase64),
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return const Center(child: Icon(Icons.broken_image, color: Colors.white30, size: 28));
          },
        );
      } catch (e) {
        return const Center(child: Icon(Icons.broken_image, color: Colors.white30, size: 28));
      }
    } else {
      return Image.asset(
        'images/$imageName',
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return const Center(child: Icon(Icons.broken_image, color: Colors.white30, size: 28));
        },
      );
    }
  }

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
      List<int> bytes;
      String filename;

      if (imageName.startsWith('data:image') || (!imageName.contains('/') && !imageName.contains('\\') && imageName.length > 100)) {
        final cleanBase64 = imageName.contains(',') ? imageName.split(',')[1] : imageName;
        bytes = base64Decode(cleanBase64);
        filename = 'origami_user_${DateTime.now().millisecondsSinceEpoch}.png';
      } else {
        ByteData data = await rootBundle.load('images/$imageName');
        bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        filename = 'origami_${DateTime.now().millisecondsSinceEpoch}_$imageName';
      }

      const String finalDownloadPath = '/storage/emulated/0/Download';
      final Directory downloadDir = Directory(finalDownloadPath);
      if (!downloadDir.existsSync()) {
        downloadDir.createSync(recursive: true);
      }

      String fileFullPath = '$finalDownloadPath/$filename';
      File file = File(fileFullPath);
      await file.writeAsBytes(bytes);

      if (!context.mounted) return;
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

  void _showEditProfileDialog() {
    final TextEditingController nameEditController = TextEditingController(text: userName);
    final TextEditingController emailEditController = TextEditingController(text: userEmail);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeManager.getGradientColors().first,
        title: const Text('Chỉnh sửa hồ sơ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameEditController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Tên người dùng',
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailEditController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Email',
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeManager.getGradientColors().last,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final newName = nameEditController.text.trim();
              final newEmail = emailEditController.text.trim();
              if (newName.isEmpty || newEmail.isEmpty) return;
              
              Navigator.pop(context);
              setState(() => _isLoading = true);

              final res = await _userService.updateProfile(newName, newEmail);
              setState(() => _isLoading = false);

              if (res['success']) {
                _loadProfile();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cập nhật hồ sơ thành công! 🎉')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res['message'] ?? 'Cập nhật thất bại!')),
                );
              }
            },
            child: const Text('Lưu lại', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ThemeManager.getGradientColors(),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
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
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),

                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              GestureDetector(
                                onTap: _selectAndUploadAvatar,
                                child: Container(
                                  decoration: _getFrameDecoration(activeFrame, badgeColor),
                                  child: CircleAvatar(
                                    radius: 55,
                                    backgroundColor: Colors.white24,
                                    backgroundImage: userAvatar.isNotEmpty
                                        ? MemoryImage(base64Decode(userAvatar))
                                        : null,
                                    child: userAvatar.isEmpty
                                        ? const Icon(Icons.person, size: 65, color: Colors.white)
                                        : null,
                                  ),
                                ),
                              ),
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: badgeColor,
                                child: Icon(Icons.workspace_premium, size: 18, color: ThemeManager.getGradientColors().first),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          Text(userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(userEmail, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.6))),
                          const SizedBox(height: 12),

                          GestureDetector(
                            onTap: () => _showBadgeDetailDialog(context, currentBadge, badgeColor),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: badgeColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: badgeColor.withOpacity(0.4), width: 1.5),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    currentBadge,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: badgeColor, letterSpacing: 0.5),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(Icons.info_outline, size: 14, color: badgeColor),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: _showEditProfileDialog,
                            icon: const Icon(Icons.edit, color: Colors.amberAccent, size: 16),
                            label: const Text('Sửa hồ sơ', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 20),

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
                                const SizedBox(height: 16),
                                Divider(color: Colors.white.withOpacity(0.08)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        const Text("Điểm tích lũy", style: TextStyle(color: Colors.white54, fontSize: 12)),
                                        const SizedBox(height: 4),
                                        Text("$points pts", style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    Container(width: 1, height: 30, color: Colors.white.withOpacity(0.08)),
                                    Column(
                                      children: [
                                        const Text("Chuỗi ngày gấp", style: TextStyle(color: Colors.white54, fontSize: 12)),
                                        const SizedBox(height: 4),
                                        Text("$streak ngày", style: const TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(bottom: 16.0),
                                child: Text(
                                  "Thư viện gấp của tôi",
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
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                        childAspectRatio: 1.0,
                                      ),
                                      itemCount: userPhotos.length,
                                      itemBuilder: (context, index) {
                                        final imageName = userPhotos[index];

                                        return GestureDetector(
                                          onTap: () => _showImageOptions(context, imageName),
                                          child: Stack(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(12),
                                                  border: Border.all(color: Colors.white24),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                                                  child: _buildGalleryImageWidget(
                                                    imageName,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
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
                          
                          ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            tileColor: Colors.white.withOpacity(0.05),
                            leading: const Icon(Icons.logout, color: Colors.redAccent),
                            title: const Text("Đăng xuất tài khoản", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                            trailing: const Icon(Icons.chevron_right, color: Colors.white30),
                            onTap: () async {
                              await SessionManager.clearSession();
                              if (!context.mounted) return;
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

  BoxDecoration _getFrameDecoration(String? activeFrame, Color defaultBorderColor) {
    if (activeFrame == 'gold_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amberAccent, width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.amber,
            blurRadius: 16,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'sakura_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFF69B4), width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFFF1493),
            blurRadius: 16,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'neon_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFBD00FF), width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFBD00FF),
            blurRadius: 16,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'rainbow_fire_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.deepOrangeAccent, width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.redAccent,
            blurRadius: 16,
            spreadRadius: 3,
          ),
          BoxShadow(
            color: Colors.amber,
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      );
    } else if (activeFrame == 'galaxy_star_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.cyanAccent, width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.deepPurpleAccent,
            blurRadius: 18,
            spreadRadius: 4,
          ),
        ],
      );
    } else if (activeFrame == 'cyberpunk_neon_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.pinkAccent, width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.cyanAccent,
            blurRadius: 16,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'emerald_royal_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.greenAccent, width: 4.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.amber,
            blurRadius: 16,
            spreadRadius: 3,
          ),
        ],
      );
    }
    return BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: defaultBorderColor, width: 3),
      boxShadow: [
        BoxShadow(
          color: defaultBorderColor.withOpacity(0.3),
          blurRadius: 15,
          spreadRadius: 2,
        ),
      ],
    );
  }
}