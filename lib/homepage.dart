import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'user_profile_screen.dart'; 

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  // Biến trạng thái dùng để lọc theo Sao: có thể chọn nhiều filter cùng lúc
  Set<String> _selectedStarFilters = {'Tất cả'};

  // Danh sách gốc đã cập nhật: Thêm trường 'steps' chứa danh sách ảnh các bước gấp phân tách bằng dấu phẩy
  final List<Map<String, String>> _allModels = [
    {
      'title': 'Bunny Rabbit',
      'difficulty': '★☆☆☆☆',
      'image': 'images/HoppingBunnyRabbit.jpg',
      'level': 'Easy',
      'steps': 'images/steps/crane_1.png,images/steps/crane_2.png,images/steps/crane_3.png,images/steps/crane_4.png,images/steps/crane_5.png,images/steps/crane_6.png'
    },
    {
      'title': 'Chicken',
      'difficulty': '★★★☆☆',
      'image': 'images/chicken.png',
      'level': 'Medium',
      'steps': 'images/steps/chicken_1.png,images/steps/chicken_2.png,images/steps/chicken_3.png,images/steps/chicken_4.png,images/steps/chicken_5.png,images/steps/chicken_6.png'
    },
    {
      'title': 'Whales',
      'difficulty': '★★★★★',
      'image': 'images/whales.jpg',
      'level': 'Hard',
      'steps': 'images/steps/whales_1.png,images/steps/whales_2.png,images/steps/whales_3.png,images/steps/whales_4.png,images/steps/whales_5.png,images/steps/whales_6.png'
    },
    {
      'title': 'Frog',
      'difficulty': '★★★★★',
      'image': 'images/frog.jpg',
      'level': 'Expert',
      'steps': 'images/steps/frog_1.png,images/steps/frog_2.png,images/steps/frog_3.png,images/steps/frog_4.png,images/steps/frog_5.png,images/steps/frog_6.png'
    },
    {
      'title': 'Fox',
      'difficulty': '★☆☆☆☆',
      'image': 'images/fox.jpg',
      'level': 'Easy',
      'steps': 'images/steps/fox_1.png,images/steps/fox_2.png,images/steps/fox_3.png,images/steps/fox_4.png,images/steps/fox_5.png,images/steps/fox_6.png'
    },
    {
      'title': 'Turtle',
      'difficulty': '★☆☆☆☆',
      'image': 'images/turtle.jpg',
      'level': 'Easy',
      'steps': 'images/steps/turtle_1.png,images/steps/turtle_2.png,images/steps/turtle_3.png,images/steps/turtle_4.png,images/steps/turtle_5.png,images/steps/turtle_6.png'
    },
  ];

  // Danh sách kết quả sau khi đã lọc (sẽ hiển thị lên GridView)
  List<Map<String, String>> _filteredModels = [];

  @override
  void initState() {
    super.initState();
    _filteredModels = _allModels;
  }

  // Hàm xử lý kết hợp cả Tìm kiếm từ khóa + Lọc theo Sao cùng lúc
  void _applyFilter({String? searchQuery, Set<String>? starFilters}) {
    final query = searchQuery ?? _searchController.text;
    final currentStars = starFilters ?? _selectedStarFilters;

    setState(() {
      _filteredModels = _allModels.where((model) {
        // 1. Kiểm tra từ khóa tìm kiếm
        final matchesSearch = model['title']!
            .toLowerCase()
            .contains(query.toLowerCase());

        // 2. Kiểm tra bộ lọc số sao
        final matchesStar = currentStars.contains('Tất cả') || 
                            currentStars.contains(model['difficulty']);

        return matchesSearch && matchesStar;
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,

      drawer: Drawer(
        backgroundColor: const Color(0xFF3D2658).withOpacity(0.95),
        child: Container(
          decoration: BoxDecoration(
            border: Border(right: BorderSide(color: Colors.white.withOpacity(0.1), width: 1)),
          ),
          child: Column(
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white12)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'images/logo.png', 
                        width: 60, 
                        height: 60, 
                        errorBuilder: (c, e, s) => const SizedBox(),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'I N S I G H T',
                        style: TextStyle(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.people_outline_rounded, color: Colors.white70),
                title: const Text('Community', style: TextStyle(color: Colors.white, fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/community');
                },
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Version 1.0.0', 
                  style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                child: _isSearching ? _buildSearchAppBar() : _buildNormalAppBar(),
              ),

              // 2. THANH BỘ LỌC TỰ CUSTOM
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCustomFilterButton('Tất cả', '🌍 Tất cả'),
                      const SizedBox(width: 10),
                      _buildCustomFilterButton('★☆☆☆☆', '⭐ 1 Sao'),
                      const SizedBox(width: 10),
                      _buildCustomFilterButton('★★★☆☆', '⭐⭐ 3 Sao'),
                      const SizedBox(width: 10),
                      _buildCustomFilterButton('★★★★★', '⭐⭐⭐ 5 Sao'),
                    ],
                  ),
                ),
              ),

              if (!_isSearching)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
                  child: Text(
                    'Origami Models',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

              // 3. GRID VIEW ĐỔ DỮ LIỆU
              Expanded(
                child: _filteredModels.isEmpty
                    ? const Center(
                        child: Text(
                          'No models found!',
                          style: TextStyle(color: Colors.white60, fontSize: 16),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: _filteredModels.length,
                        itemBuilder: (context, index) {
                          final item = _filteredModels[index];
                          return _buildOrigamiCard(
                            title: item['title']!,
                            difficulty: item['difficulty']!,
                            imagePath: item['image']!,
                            level: item['level']!,
                            steps: item['steps'] ?? '',
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // HÀM TỰ CUSTOM NÚT BẤM LỌC
  Widget _buildCustomFilterButton(String filterValue, String labelText) {
    final bool isSelected = _selectedStarFilters.contains(filterValue);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (filterValue == 'Tất cả') {
            _selectedStarFilters = {'Tất cả'};
          } else {
            _selectedStarFilters.remove('Tất cả');
            if (_selectedStarFilters.contains(filterValue)) {
              _selectedStarFilters.remove(filterValue);
            } else {
              _selectedStarFilters.add(filterValue);
            }
            if (_selectedStarFilters.isEmpty) {
              _selectedStarFilters = {'Tất cả'};
            }
          }
        });
        _applyFilter(starFilters: _selectedStarFilters);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? Colors.white.withOpacity(0.7) : Colors.white.withOpacity(0.25),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          labelText,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.65),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNormalAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white, size: 28),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 26),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
          ],
        ),
        Row(
          children: [
            const Text(
              'Ryugami',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w300,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(width: 12),
            
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'profile') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>  UserProfileScreen()),
                  );
                } else if (value == 'logout') {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: const Icon(Icons.person, color: Colors.white, size: 20),
              ),
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.account_box_outlined, color: Color(0xFF6B2F68), size: 20),
                      Spacer(),
                      Text('User Profile', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.redAccent, size: 20),
                      Spacer(),
                      Text('Log Out', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchAppBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
            ),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) => _applyFilter(searchQuery: value),
              decoration: InputDecoration(
                hintText: 'Search origami...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 15),
                prefixIcon: const Icon(Icons.search, color: Colors.white70, size: 22),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilter(searchQuery: '');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
              _applyFilter(searchQuery: '');
            });
          },
          child: const Text('Cancel', style: TextStyle(color: Colors.white, fontSize: 15)),
        ),
      ],
    );
  }

  Widget _buildOrigamiCard({
    required String title,
    required String difficulty,
    required String imagePath,
    required String level,
    required String steps, 
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrigamiStepsScreen(
              title: title,
              stepsData: steps,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.zero, 
                  color: Colors.white.withOpacity(0.05),
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.cover, 
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.insert_photo,
                      size: 50,
                      color: Colors.white30,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title, 
                      maxLines: 1, 
                      overflow: TextOverflow.ellipsis, 
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(difficulty, style: const TextStyle(color: Colors.amber, fontSize: 12)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2), 
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            level, 
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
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
}

// MÀN HÌNH CHI TIẾT TỪNG BƯỚC GẤP ORIGAMI
class OrigamiStepsScreen extends StatefulWidget {
  final String title;
  final String stepsData;

  const OrigamiStepsScreen({
    super.key,
    required this.title,
    required this.stepsData,
  });

  @override
  State<OrigamiStepsScreen> createState() => _OrigamiStepsScreenState();
}

class _OrigamiStepsScreenState extends State<OrigamiStepsScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  late PageController _pageController;
  bool _isFullScreenMode = false;
  int _selectedStepIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  void _enterFullScreenMode(int stepIndex) {
    setState(() {
      _isFullScreenMode = true;
      _selectedStepIndex = stepIndex;
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_pageController.hasClients) {
        _pageController.jumpToPage(stepIndex);
      }
    });
  }

  void _exitFullScreenMode() {
    setState(() {
      _isFullScreenMode = false;
    });
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> stepImages = widget.stepsData.isNotEmpty 
        ? widget.stepsData.split(',') 
        : [];

    return _isFullScreenMode 
        ? _buildFullScreenMode(stepImages) 
        : _buildStepsList(stepImages);
  }

  Widget _buildStepsList(List<String> stepImages) {
    final stepTitles = ['Bước 1', 'Bước 2', 'Bước 3', 'Bước 4', 'Bước 5', 'Bước 6'];
    
    return Scaffold(
      backgroundColor: const Color(0xFF3D2658),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: stepImages.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => _enterFullScreenMode(index),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  children: [
                    Image.asset(
                      stepImages[index].trim(),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.white.withOpacity(0.02),
                        height: 200,
                        child: const Center(
                          child: Icon(Icons.broken_image_outlined, color: Colors.white24, size: 40),
                        ),
                      ),
                    ),
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.6),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            index < stepTitles.length ? stepTitles[index] : "Bước ${index + 1}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            color: Colors.amber,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFullScreenMode(List<String> stepImages) {
    return Scaffold(
      backgroundColor: const Color(0xFF3D2658),
      body: stepImages.isEmpty
          ? const Center(
              child: Text(
                'Hướng dẫn cho mẫu này đang được cập nhật!',
                style: TextStyle(color: Colors.white60, fontSize: 16),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape = constraints.maxWidth > constraints.maxHeight;

                return SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: stepImages.length,
                              itemBuilder: (context, index) {
                                return _buildStepContent(index, stepImages[index]);
                              },
                            ),
                            Positioned(
                              top: 16,
                              left: 16,
                              child: GestureDetector(
                                onTap: _exitFullScreenMode,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20, 
                          vertical: isLandscape ? 6 : 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3D2658),
                          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
                        ),
                        child: SizedBox(
                          height: isLandscape ? 40 : 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => _captureAndShare(context),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    '✨ Tôi đã hoàn thành',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStepContent(int index, String stepImage) {
    final stepDescriptions = [
      "This is the front of our origami paper, this colour will be the only visible colour on the finished model.",
      "This is the back of the origami paper, which is sometimes white if using origami paper.",
      "Fold the paper in half from left to right and then from top to bottom.",
      "Next, fold the top and bottom edges to meet the central crease.",
      "Fold the left and right edges of the paper to meet in the middle.",
      "Unfold the previous step.",
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Kiểm tra xem thiết bị hiện tại có đang ở chế độ xoay ngang (Landscape) không
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        if (isLandscape) {
          return Row(
            children: [
              // Nửa bên trái: Ảnh và Tiêu đề số bước
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    // Tiêu đề số bước
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(width: 40), 
                          Text(
                            "Bước ${index + 1}",
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          Text(
                            "${index + 1}/${stepDescriptions.length}",
                            style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    // Ảnh hướng dẫn
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            stepImage.trim(),
                            width: double.infinity,
                            fit: BoxFit.contain, 
                            errorBuilder: (c, e, s) => Container(
                              color: Colors.white.withOpacity(0.02),
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image_outlined, color: Colors.white24, size: 40),
                                    SizedBox(height: 8),
                                    Text("Chưa có ảnh mô tả", style: TextStyle(color: Colors.white24, fontSize: 13)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Nửa bên phải: Văn bản mô tả
              Expanded(
                flex: 1,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(8, 12, 20, 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.description_outlined, color: Colors.amber.withOpacity(0.8), size: 16),
                            const SizedBox(width: 8),
                            const Text(
                              "MÔ TẢ CHI TIẾT",
                              style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          index < stepDescriptions.length ? stepDescriptions[index] : "Đang cập nhật nội dung...",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9), 
                            fontSize: 14, 
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Bố cục nguyên bản cho màn hình dọc (Portrait)
          return Column(
            children: [
              // 1. Tiêu đề số bước
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 40), 
                    Text(
                      "Bước ${index + 1}",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Text(
                      "${index + 1}/${stepDescriptions.length}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              
              // 2. Ảnh hướng dẫn
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      stepImage.trim(),
                      width: double.infinity,
                      fit: BoxFit.contain, 
                      errorBuilder: (c, e, s) => Container(
                        color: Colors.white.withOpacity(0.02),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image_outlined, color: Colors.white24, size: 40),
                              SizedBox(height: 8),
                              Text("Chưa có ảnh mô tả", style: TextStyle(color: Colors.white24, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // 3. Vùng chứa văn bản mô tả
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.description_outlined, color: Colors.amber.withOpacity(0.8), size: 16),
                            const SizedBox(width: 8),
                            const Text(
                              "MÔ TẢ CHI TIẾT",
                              style: TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          index < stepDescriptions.length ? stepDescriptions[index] : "Đang cập nhật nội dung...",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9), 
                            fontSize: 14, 
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Future<void> _captureAndShare(BuildContext context) async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (photo != null) {
        if (!context.mounted) return;
        _showShareDialog(context, photo.path);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  void _showShareDialog(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF3D2658),
        title: const Text(
          '🎉 Chúc mừng!',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Bạn đã hoàn thành ${widget.title}!',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Bạn có muốn chia sẻ lên Community không?',
              style: TextStyle(color: Colors.white60, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Đóng dialog
              // Đưa định hướng màn hình về lại Portrait (dọc) đề phòng đang xoay ngang
              SystemChrome.setPreferredOrientations([
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]);
              Navigator.pop(context); // Quay về homepage
            },
            child: const Text('Không', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Đóng dialog
              // Đưa định hướng màn hình về dọc
              SystemChrome.setPreferredOrientations([
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]);
              Navigator.pushNamed(context, '/community');
            },
            child: const Text('Có', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }
}