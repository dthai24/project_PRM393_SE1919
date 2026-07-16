import 'package:flutter/material.dart';
import 'dart:convert';
import 'routes/app_routes.dart';
import 'data/origami_service.dart';
import 'data/user_service.dart';
import 'data/theme_manager.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab = 0; // 0: Tổng quan, 1: Origami, 2: Users
  bool _isLoading = false;

  final OrigamiService _origamiService = OrigamiService();
  final UserService _userService = UserService();

  // Dữ liệu Origami (lưu toàn bộ dữ liệu từ API gồm cả stepImages/stepDescriptions)
  List<dynamic> origamiModels = [];

  // Dữ liệu người dùng
  List<Map<String, String>> users = [
    {"id": "101", "email": "user1@gmail.com", "role": "user", "status": "Hoạt động"},
    {"id": "102", "email": "admin@gmail.com", "role": "admin", "status": "Hoạt động"},
    {"id": "103", "email": "bad_boy99@gmail.com", "role": "user", "status": "Bị khóa"},
  ];

  // Dữ liệu xếp hạng
  List<dynamic> leaderboard = [];
  
  // Dữ liệu tố cáo
  List<dynamic> reports = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });
    
    final apiModels = await _origamiService.getAll();
    final apiUsers = await _userService.getUsers();
    final apiLeaderboard = await _userService.getLeaderboard();
    final apiReports = await _userService.getAdminReports();

    setState(() {
      _isLoading = false;
      leaderboard = apiLeaderboard;
      reports = apiReports;
      if (apiModels.isNotEmpty) {
        origamiModels = apiModels; // lưu nguyên dữ liệu đầy đủ từ API
      }
      if (apiUsers.isNotEmpty) {
        users = apiUsers.map<Map<String, String>>((u) => {
          "id": u['_id'].toString(),
          "email": u['email'].toString(),
          "role": u['role'].toString(),
          "status": u['isLocked'] == true ? "Bị khóa" : "Hoạt động",
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
              // --- APP BAR TRONG SUỐT ĐỒNG BỘ ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1), width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        SizedBox(width: 10),
                        Icon(Icons.admin_panel_settings, color: Colors.white, size: 24),
                        SizedBox(width: 10),
                        Text(
                          'HỆ THỐNG QUẢN TRỊ',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16, letterSpacing: 1.2),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.redAccent),
                      tooltip: 'Đăng xuất',
                      onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                    ),
                  ],
                ),
              ),

              // --- PHẦN THÂN CHÍNH CHỨA SIDEBAR & NOIDUNG ---
              Expanded(
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : Row(
                      children: [
                        // --- 1. THANH MENU DỌC TRONG SUỐT (SIDEBAR) ---
                        NavigationRail(
                          backgroundColor: Colors.transparent,
                          selectedIndex: _selectedTab,
                          onDestinationSelected: (int index) {
                            setState(() {
                              _selectedTab = index;
                            });
                          },
                          labelType: NavigationRailLabelType.all,
                          unselectedLabelTextStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
                          selectedLabelTextStyle: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 12),
                          unselectedIconTheme: IconThemeData(color: Colors.white.withOpacity(0.5), size: 22),
                          selectedIconTheme: const IconThemeData(color: Colors.amberAccent, size: 26),
                          destinations: const [
                            NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: Text('Tổng quan')),
                            NavigationRailDestination(icon: Icon(Icons.layers_outlined), selectedIcon: Icon(Icons.layers), label: Text('Mẫu Origami')),
                            NavigationRailDestination(icon: Icon(Icons.people_outline_rounded), selectedIcon: Icon(Icons.people), label: Text('Người dùng')),
                            NavigationRailDestination(icon: Icon(Icons.report_gmailerrorred_outlined), selectedIcon: Icon(Icons.report_gmailerrorred), label: Text('Tố cáo')),
                          ],
                        ),
                        Container(width: 1, color: Colors.white.withOpacity(0.1)),

                        // --- 2. VÙNG HIỂN THỊ NỘI DUNG CHÍNH ---
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(15),
                            child: _buildMainContent(),
                          ),
                        ),
                      ],
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildOrigamiManagerTab();
      case 2:
        return _buildUserManagerTab();
      case 3:
        return _buildReportManagerTab();
      default:
        return _buildOverviewTab();
    }
  }

  // ==================== TAB 0: TỔNG QUAN ====================
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bảng Điều Khiển Hệ Thống',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _buildStatCard('TỔNG MẪU ORIGAMI', '${origamiModels.length}', Icons.layers, Colors.cyanAccent),
          const SizedBox(height: 16),
          _buildStatCard('TỔNG THÀNH VIÊN', '${users.length}', Icons.people, Colors.greenAccent),
          const SizedBox(height: 24),
          const Text(
            'Bảng Xếp Hạng Cao Thủ (Insights)',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: leaderboard.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text('Chưa có dữ liệu xếp hạng', style: TextStyle(color: Colors.white60)),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(12),
                    itemCount: leaderboard.length,
                    separatorBuilder: (context, index) => Divider(color: Colors.white.withOpacity(0.05)),
                    itemBuilder: (context, index) {
                      final item = leaderboard[index];
                      final rank = item['rank'] ?? (index + 1);
                      final name = item['name'] ?? '';
                      final points = item['points'] ?? 0;
                      final streak = item['streak'] ?? 0;
                      
                      // Rank visual
                      Widget rankWidget;
                      if (rank == 1) {
                        rankWidget = const Icon(Icons.workspace_premium, color: Colors.amber, size: 24);
                      } else if (rank == 2) {
                        rankWidget = const Icon(Icons.workspace_premium, color: Colors.grey, size: 24);
                      } else if (rank == 3) {
                        rankWidget = const Icon(Icons.workspace_premium, color: Colors.brown, size: 24);
                      } else {
                        rankWidget = CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white24,
                          child: Text('$rank', style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                        );
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            SizedBox(width: 32, child: Center(child: rankWidget)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 2),
                                  Text('Chuỗi gấp: $streak ngày', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$points pts',
                                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                const SizedBox(height: 8),
                Text(count, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Icon(icon, size: 40, color: color),
        ],
      ),
    );
  }

  // ==================== TAB 1: QUẢN LÝ CRUD ORIGAMI ====================
  Widget _buildOrigamiManagerTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          direction: Axis.horizontal,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            const Text(
              'Quản Lý Mẫu Origami',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                elevation: 0,
                side: BorderSide(color: Colors.white.withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: () => _showOrigamiDialog(),
              icon: const Icon(Icons.add, size: 18, color: Colors.amberAccent),
              label: const Text('Thêm Mới', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Expanded(
          child: ListView.builder(
            itemCount: origamiModels.length,
            itemBuilder: (context, index) {
              final item = origamiModels[index];
              final id = (item['_id'] ?? '').toString();
              final name = (item['title'] ?? '').toString();
              final difficulty = (item['difficulty'] ?? '').toString();
              final level = (item['level'] ?? '').toString();
              final stepCount = (item['stepImages'] as List?)?.length ?? 0;

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.15),
                    child: const Icon(Icons.star, color: Colors.amber)),
                  title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'Độ khó: $difficulty  •  Cấp: $level\n$stepCount bước hướng dẫn',
                    style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Nút thêm bước (mới)
                      Tooltip(
                        message: 'Thêm bước',
                        child: IconButton(
                          icon: const Icon(Icons.add_photo_alternate_outlined, color: Colors.greenAccent, size: 24),
                          onPressed: () => _showAddStepDialog(id: id, name: name, currentData: item),
                        ),
                      ),
                      // Nút sửa thông tin
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.cyanAccent, size: 24),
                        onPressed: () => _showOrigamiDialog(
                          id: id, name: name, difficulty: difficulty, level: level,
                        ),
                      ),
                      // Nút xóa
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: ThemeManager.getGradientColors().first,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              title: const Text('Xác nhận xóa', style: TextStyle(color: Colors.white)),
                              content: Text('Bạn có chắc muốn xóa mẫu "$name"?', style: const TextStyle(color: Colors.white70)),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy', style: TextStyle(color: Colors.white60))),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Xóa'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            setState(() => _isLoading = true);
                            await _origamiService.delete(id);
                            _loadData();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }

  // Dialog thêm/sửa thông tin cơ bản Origami
  void _showOrigamiDialog({String? id, String? name, String? difficulty, String? level}) {
    final nameController = TextEditingController(text: name ?? '');
    final diffController = TextEditingController(text: difficulty ?? '★☆☆☆☆');
    final levelController = TextEditingController(text: level ?? 'Easy');
    final imgController = TextEditingController(
      text: name != null ? '' : 'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-00.jpg',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ThemeManager.getGradientColors().first,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          id == null ? 'Thêm Mẫu Origami' : 'Cập Nhật Mẫu Origami',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField(nameController, 'Tên mẫu Origami'),
              _buildDialogField(diffController, 'Độ khó (ví dụ: ★☆☆☆☆)'),
              _buildDialogField(levelController, 'Cấp độ (Easy/Medium/Hard/Expert)'),
              if (id == null) _buildDialogField(imgController, 'URL ảnh bìa'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: TextStyle(color: Colors.white.withOpacity(0.6))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeManager.getGradientColors().last,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              final data = {
                "title": nameController.text.trim(),
                "difficulty": diffController.text.trim(),
                "level": levelController.text.trim(),
                "image": imgController.text.isNotEmpty
                    ? imgController.text.trim()
                    : 'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-00.jpg',
                "stepImages": ["https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-01-825x550.jpg"],
                "stepDescriptions": ["Bước khởi đầu"]
              };
              if (id == null) {
                await _origamiService.create(data);
              } else {
                await _origamiService.update(id, data);
              }
              _loadData();
            },
            child: const Text('Lưu lại'),
          ),
        ],
      ),
    );
  }

  // Dialog thêm bước mới vào model đã có
  void _showAddStepDialog({
    required String id,
    required String name,
    required dynamic currentData,
  }) {
    final stepImgController = TextEditingController();
    final stepDescController = TextEditingController();

    // Lấy danh sách bước hiện tại
    final List<String> existingImages = List<String>.from(
        (currentData['stepImages'] as List?)?.map((e) => e.toString()) ?? []);
    final List<String> existingDescs = List<String>.from(
        (currentData['stepDescriptions'] as List?)?.map((e) => e.toString()) ?? []);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: ThemeManager.getGradientColors().first,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.add_photo_alternate, color: Colors.greenAccent, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Thêm bước – $name',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hiện số bước hiện có
                Container(
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.cyanAccent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Hiện có ${existingImages.length} bước',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // Nhập URL ảnh bước mới
                _buildDialogField(stepImgController, 'URL ảnh bước mới (bắt buộc)'),
                const SizedBox(height: 4),
                // Nhập mô tả bước mới
                _buildDialogField(stepDescController, 'Mô tả bước mới (bắt buộc)'),

                const SizedBox(height: 16),
                // Danh sách bước hiện có (readonly)
                if (existingImages.isNotEmpty) ...[  
                  const Text('Các bước hiện có:', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 150),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: existingImages.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.white24,
                              child: Text('${i + 1}', style: const TextStyle(fontSize: 10, color: Colors.white)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                existingDescs.length > i ? existingDescs[i] : '(chưa có mô tả)',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm bước', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () async {
                final imgUrl = stepImgController.text.trim();
                final desc = stepDescController.text.trim();
                if (imgUrl.isEmpty || desc.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Vui lòng điền đầy đủ URL ảnh và mô tả!'), backgroundColor: Colors.redAccent),
                  );
                  return;
                }

                // Thêm bước vào danh sách hiện có
                final newImages = [...existingImages, imgUrl];
                final newDescs = [...existingDescs, desc];

                Navigator.pop(ctx);
                setState(() => _isLoading = true);

                // Gọi API cập nhật model với danh sách bước mới
                final result = await _origamiService.update(id, {
                  "stepImages": newImages,
                  "stepDescriptions": newDescs,
                });

                if (mounted) {
                  final success = result['success'] == true;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? '✅ Đã thêm bước mới cho "$name"!' : '❌ Thêm bước thất bại!'),
                      backgroundColor: success ? Colors.green : Colors.redAccent,
                    ),
                  );
                }
                _loadData();
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget trường nhập liệu dùng chung trong dialog
  Widget _buildDialogField(TextEditingController ctrl, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
        ),
      ),
    );
  }

  // ==================== TAB 2: QUẢN LÝ NGƯỜI DÙNG ====================
  Widget _buildUserManagerTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quản Lý Tài Khoản Thành Viên', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Expanded(
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      child: const Icon(Icons.person, color: Colors.white70, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['email']!,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: user['role'] == 'admin' ? Colors.cyan.withOpacity(0.15) : Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  user['role']!.toUpperCase(),
                                  style: TextStyle(
                                    color: user['role'] == 'admin' ? Colors.cyanAccent : Colors.white70,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: user['status'] == 'Hoạt động' ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  user['status']!,
                                  style: TextStyle(
                                    color: user['status'] == 'Hoạt động' ? Colors.greenAccent : Colors.redAccent,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: user['status'] == 'Hoạt động' ? Colors.red.withOpacity(0.15) : Colors.green.withOpacity(0.15),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () async {
                        final id = user['id']!;
                        if (!id.startsWith('101') && !id.startsWith('102') && !id.startsWith('103')) {
                          setState(() => _isLoading = true);
                          await _userService.toggleLock(id);
                        }
                        _loadData();
                      },
                      child: Text(
                        user['status'] == 'Hoạt động' ? 'Khóa' : 'Mở khóa',
                        style: TextStyle(
                          color: user['status'] == 'Hoạt động' ? Colors.redAccent : Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReportManagerTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Danh Sách Tố Cáo Bài Viết', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Expanded(
          child: reports.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.report_off_outlined, color: Colors.white30, size: 64),
                      SizedBox(height: 16),
                      Text(
                        'Không có yêu cầu tố cáo nào',
                        style: TextStyle(color: Colors.white60, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    final String reportId = report['_id'] ?? '';
                    final reporter = report['reporter'] ?? {};
                    final reportedUser = report['reportedUser'] ?? {};
                    final post = report['post'] ?? {};
                    final List<dynamic> reasons = report['reasons'] ?? [];
                    final String description = report['description'] ?? '';
                    
                    final String reporterEmail = reporter['email'] ?? 'Không rõ';
                    final String reportedEmail = reportedUser['email'] ?? 'Không rõ';
                    final String reportedUserId = reportedUser['_id'] ?? '';
                    final bool isLocked = reportedUser['isLocked'] ?? false;
                    final String postContent = post['content'] ?? '(Bài viết đã bị tác giả xóa)';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                                        children: [
                                          const TextSpan(text: "Người gửi: "),
                                          TextSpan(text: reporterEmail, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                                        children: [
                                          const TextSpan(text: "Bị tố cáo: "),
                                          TextSpan(text: reportedEmail, style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.white54),
                                tooltip: 'Bỏ qua tố cáo',
                                onPressed: () async {
                                  if (reportId.isNotEmpty) {
                                    setState(() => _isLoading = true);
                                    await _userService.deleteReport(reportId);
                                    _loadData();
                                  }
                                },
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white12, height: 20),
                          const Text("Nội dung bài viết:", style: TextStyle(color: Colors.white54, fontSize: 11)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.all(10),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  postContent,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontStyle: FontStyle.italic),
                                ),
                                _renderReportPostImage(post['postImage']),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text("Lý do tố cáo:", style: TextStyle(color: Colors.white54, fontSize: 11)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: reasons.map((reason) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
                                ),
                                child: Text(
                                  reason.toString(),
                                  style: const TextStyle(color: Colors.redAccent, fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              );
                            }).toList(),
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            const Text("Mô tả chi tiết:", style: TextStyle(color: Colors.white54, fontSize: 11)),
                            const SizedBox(height: 4),
                            Text(description, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isLocked ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isLocked ? Colors.greenAccent : Colors.redAccent,
                                    width: 1.2,
                                  ),
                                ),
                              ),
                              onPressed: () async {
                                if (reportedUserId.isNotEmpty) {
                                  setState(() => _isLoading = true);
                                  await _userService.toggleLock(reportedUserId);
                                  _loadData();
                                }
                              },
                              child: Text(
                                isLocked ? 'MỞ KHÓA TÀI KHOẢN BỊ TỐ CÁO' : 'KHÓA TÀI KHOẢN BỊ TỐ CÁO',
                                style: TextStyle(
                                  color: isLocked ? Colors.greenAccent : Colors.redAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _renderReportPostImage(dynamic postImage) {
    if (postImage == null) return const SizedBox();
    final String imageStr = postImage.toString();
    if (imageStr.isEmpty) return const SizedBox();

    if (imageStr.startsWith('http') || imageStr.startsWith('https')) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          image: DecorationImage(image: NetworkImage(imageStr), fit: BoxFit.cover),
        ),
      );
    } else if (imageStr.startsWith('data:image') || (!imageStr.contains('/') && !imageStr.contains('\\') && imageStr.length > 100)) {
      try {
        final cleanBase64 = imageStr.contains(',') ? imageStr.split(',')[1] : imageStr;
        return Container(
          margin: const EdgeInsets.only(top: 8),
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(image: MemoryImage(base64Decode(cleanBase64)), fit: BoxFit.cover),
          ),
        );
      } catch (e) {
        return const SizedBox();
      }
    } else if (imageStr.startsWith('images/')) {
      return Container(
        margin: const EdgeInsets.only(top: 8),
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          image: DecorationImage(image: AssetImage(imageStr), fit: BoxFit.cover),
        ),
      );
    }
    return const SizedBox();
  }
}