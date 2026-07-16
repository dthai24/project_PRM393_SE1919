import 'package:flutter/material.dart';
import 'data/user_service.dart';
import 'data/theme_manager.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  late TabController _tabController;

  List<dynamic> _items = [];
  int _userPoints = 0;
  List<dynamic> _purchasedFrames = ["none"];
  String _activeFrame = "none";
  List<dynamic> _purchasedThemes = ["default"];
  String _activeTheme = "default";
  List<dynamic> _purchasedPaperSkins = ["default"];
  String _activePaperSkin = "default";
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadShopData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadShopData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _userService.getShopData();
      if (data.isNotEmpty) {
        setState(() {
          _items = data['items'] ?? [];
          _userPoints = data['userPoints'] ?? 0;
          _purchasedFrames = data['purchasedFrames'] ?? ["none"];
          _activeFrame = data['activeFrame'] ?? "none";
          _purchasedThemes = data['purchasedThemes'] ?? ["default"];
          _activeTheme = data['activeTheme'] ?? "default";
          _purchasedPaperSkins = data['purchasedPaperSkins'] ?? ["default"];
          _activePaperSkin = data['activePaperSkin'] ?? "default";
          ThemeManager.activeTheme = _activeTheme;
          ThemeManager.activePaperSkin = _activePaperSkin;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _buyItem(String itemId, int cost) async {
    if (_userPoints < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn không đủ điểm thưởng để đổi vật phẩm này! 😢')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await _userService.buyShopItem(itemId);
    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Mua vật phẩm thành công! 🎉')),
      );
      _loadShopData();
    } else {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Giao dịch thất bại!')),
      );
    }
  }

  void _activateItem(String category, String itemId) async {
    setState(() {
      _isLoading = true;
    });

    final result = await _userService.activateShopItem(category, itemId);
    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Kích hoạt thành công! ✨')),
      );
      _loadShopData();
    } else {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Kích hoạt thất bại!')),
      );
    }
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
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Cửa Hàng Quà Tặng',
                      style: TextStyle(
                        color: Colors.white, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 22,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    // Points badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber.withOpacity(0.4), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.stars, color: Colors.amber, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            '$_userPoints pts',
                            style: const TextStyle(
                              color: Colors.amberAccent, 
                              fontWeight: FontWeight.bold, 
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Tab bar
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.amber,
                labelColor: Colors.amberAccent,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                tabs: const [
                  Tab(icon: Icon(Icons.portrait, size: 20), text: "Khung Avatar"),
                  Tab(icon: Icon(Icons.palette, size: 20), text: "Giao Diện App"),
                ],
              ),
              const SizedBox(height: 10),

              // Tab contents
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.amber),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildCategoryList('frame'),
                          _buildCategoryList('theme'),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryList(String category) {
    final categoryItems = _items.where((i) => i['category'] == category).toList();
    
    if (categoryItems.isEmpty) {
      return const Center(
        child: Text(
          'Không có vật phẩm nào trong mục này!',
          style: TextStyle(color: Colors.white60),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: categoryItems.length,
      itemBuilder: (context, index) {
        final item = categoryItems[index];
        final String id = item['id'] ?? '';
        final String name = item['name'] ?? '';
        final String description = item['description'] ?? '';
        final int cost = item['cost'] ?? 0;

        bool isOwned = false;
        bool isActive = false;

        if (category == 'frame') {
          isOwned = _purchasedFrames.contains(id);
          isActive = _activeFrame == id;
        } else if (category == 'theme') {
          isOwned = _purchasedThemes.contains(id);
          isActive = _activeTheme == id;
        } else if (category == 'paperskin') {
          isOwned = _purchasedPaperSkins.contains(id);
          isActive = _activePaperSkin == id;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive ? Colors.amber.withOpacity(0.4) : Colors.white.withOpacity(0.08),
              width: isActive ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              // Icon representation
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    category == 'frame' 
                        ? Icons.crop_square
                        : category == 'theme' 
                            ? Icons.color_lens_outlined 
                            : Icons.insert_drive_file_outlined,
                    color: isActive ? Colors.amberAccent : Colors.white70,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white, 
                        fontWeight: FontWeight.bold, 
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6), 
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Button / Price tag
              Column(
                children: [
                  if (!isOwned) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$cost pts',
                        style: const TextStyle(
                          color: Colors.amberAccent, 
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _buyItem(id, cost),
                      child: const Text('Đổi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ] else ...[
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isActive ? Colors.green.withOpacity(0.2) : Colors.white.withOpacity(0.1),
                        foregroundColor: isActive ? Colors.greenAccent : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isActive ? Colors.greenAccent : Colors.white24,
                            width: 1.0,
                          ),
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: isActive ? null : () => _activateItem(category, id),
                      child: Text(
                        isActive ? 'Đang dùng' : 'Dùng',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
