import 'package:flutter/material.dart';
import 'routes/app_routes.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab = 0; // 0: Tổng quan, 1: Origami, 2: Users

  // Dữ liệu giả lập (Mock Data) để quản lý CRUD Origami
  List<Map<String, String>> origamiModels = [
    {"id": "1", "name": "Rồng châu Á", "difficulty": "Khó", "paper": "Giấy Kami 30x30cm"},
    {"id": "2", "name": "Chim hạc truyền thống", "difficulty": "Dễ", "paper": "Giấy màu 15x15cm"},
    {"id": "3", "name": "Hoa hồng Kawasaki", "difficulty": "Trung bình", "paper": "Giấy Tant"},
  ];

  // Dữ liệu giả lập (Mock Data) để quản lý Tài khoản Người dùng
  List<Map<String, String>> users = [
    {"id": "101", "email": "user1@gmail.com", "role": "user", "status": "Hoạt động"},
    {"id": "102", "email": "admin@gmail.com", "role": "admin", "status": "Hoạt động"},
    {"id": "103", "email": "bad_boy99@gmail.com", "role": "user", "status": "Bị khóa"},
  ];

  @override
  Widget build(BuildContext context) {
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
            stops: [0.1, 0.4, 0.7, 1.0],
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
                child: Row(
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
                  title: Text(item['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('Độ khó: ${item['difficulty']}\n${item['paper']}', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note, color: Colors.cyanAccent, size: 24),
                        onPressed: () => _showOrigamiDialog(index: index, model: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                        onPressed: () {
                          setState(() {
                            origamiModels.removeAt(index);
                          });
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

  // Dialog nhập liệu kính mờ phong cách tối giản
  void _showOrigamiDialog({int? index, Map<String, String>? model}) {
    final nameController = TextEditingController(text: model != null ? model['name'] : '');
    final diffController = TextEditingController(text: model != null ? model['difficulty'] : 'Dễ');
    final paperController = TextEditingController(text: model != null ? model['paper'] : '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF4A2F6A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(model == null ? 'Thêm Mẫu Origami' : 'Cập Nhật Mẫu Origami', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Tên mẫu Origami', labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)))),
            TextField(controller: diffController, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Độ khó (Dễ/Trung bình/Khó)', labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)))),
            TextField(controller: paperController, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Loại giấy khuyên dùng', labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)))),
          ],
        ),
        actions: [
          // ĐÃ FIX LỖI: Đưa TextStyle vào đúng trong widget Text
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text('Hủy', style: TextStyle(color: Colors.white.withOpacity(0.6))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.2), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              setState(() {
                if (model == null) {
                  origamiModels.add({
                    "id": DateTime.now().millisecondsSinceEpoch.toString(),
                    "name": nameController.text,
                    "difficulty": diffController.text,
                    "paper": paperController.text,
                  });
                } else {
                  origamiModels[index!] = {
                    "id": model['id']!,
                    "name": nameController.text,
                    "difficulty": diffController.text,
                    "paper": paperController.text,
                  };
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Lưu lại'),
          )
        ],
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
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.white10,
                    cardColor: Colors.transparent,
                  ),
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(Colors.white.withOpacity(0.06)),
                    columns: const [
                      DataColumn(label: Text('Email', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Vai trò', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Trạng thái', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Hành động', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold))),
                    ],
                    rows: users.map((user) {
                      return DataRow(cells: [
                        DataCell(Text(user['email']!, style: const TextStyle(color: Colors.white))),
                        DataCell(Text(user['role']!.toUpperCase(), style: TextStyle(color: user['role'] == 'admin' ? Colors.cyanAccent : Colors.white70, fontWeight: user['role'] == 'admin' ? FontWeight.bold : FontWeight.normal))),
                        DataCell(Text(user['status']!, style: TextStyle(color: user['status'] == 'Hoạt động' ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.w500))),
                        DataCell(Row(
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  user['status'] = user['status'] == 'Hoạt động' ? 'Bị khóa' : 'Hoạt động';
                                });
                              },
                              child: Text(
                                user['status'] == 'Hoạt động' ? 'Khóa' : 'Mở khóa',
                                style: TextStyle(color: user['status'] == 'Hoạt động' ? Colors.redAccent : Colors.greenAccent, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}