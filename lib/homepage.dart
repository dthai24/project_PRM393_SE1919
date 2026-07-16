import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'user_profile_screen.dart';
import 'data/origami_service.dart';
import 'data/user_service.dart';
import 'data/post_service.dart';
import 'data/session_manager.dart';
import 'data/theme_manager.dart';

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});

  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final OrigamiService _origamiService = OrigamiService();
  final UserService _userService = UserService();
  bool _isLoadingModels = false;
  String _userAvatar = "";
  List<String> _completedOrigamiIds = [];
  int _unreadNotificationsCount = 0;

  // Biến trạng thái dùng để lọc theo Sao: có thể chọn nhiều filter cùng lúc
  Set<String> _selectedStarFilters = {'Tất cả'};

  // Danh sách gốc đã cập nhật: Lấy dữ liệu từ origami.guide và dịch sang tiếng Việt
  final List<Map<String, dynamic>> _allModels = [
    {
      'title': 'Cáo Origami',
      'difficulty': '★☆☆☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-00-1320x1320.jpg',
      'level': 'Easy',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-01.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-02.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-03.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-04.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-05.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-06.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-07.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-08.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-09.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-10.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-11.jpg',
        'https://origami.guide/wp-content/uploads/2022/01/easy-origami-fox-tutorial-12.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp, chú cáo của chúng ta sẽ có màu này.',
        'Đây là mặt sau của giấy, mặt này sẽ không lộ ra ngoài.',
        'Gấp đôi tờ giấy theo đường chéo từ góc dưới lên góc trên. Miết nếp gấp thật phẳng.',
        'Gấp góc dưới bên phải lên trùng với góc trên cùng.',
        'Gấp góc dưới bên trái lên trùng với góc trên cùng.',
        'Lật ngược tờ giấy từ phải sang trái.',
        'Gấp đôi tờ giấy bằng cách gập góc bên phải đè lên góc bên trái.',
        'Xoay tờ giấy ngược chiều kim đồng hồ một chút sao cho các góc mở hướng lên trên.',
        'Gấp mép bên trái chéo nhẹ sang bên phải (gập tất cả các lớp giấy).',
        'Mở các lớp giấy ở giữa hướng ngược lại sang bên trái. Bạn sẽ thấy hình chú cáo dần hiện ra.',
        'Gấp phần mũi/mặt của chú cáo đi xuống.',
        'Nhấc chú cáo lên và điều chỉnh hai chân trước để chú cáo có thể tự đứng vững. Bạn có thể vẽ thêm mắt mũi nếu thích!',
      ],
    },
    {
      'title': 'Rùa Origami',
      'difficulty': '★★★☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-00-1320x1320.jpg',
      'level': 'Medium',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-01.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-02.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-03.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-04.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-05.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-06.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-07.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-turtle-tutorial-08.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp, chú rùa sẽ có màu này.',
        'Đây là mặt sau của giấy (thường là màu trắng). Bắt đầu với mặt này hướng lên trên.',
        'Gấp đôi tờ giấy theo đường chéo để tạo thành hình tam giác.',
        'Gấp góc dưới bên phải lên trùng với góc trên cùng.',
        'Gấp góc dưới bên trái lên trùng với góc trên cùng.',
        'Gấp cả hai góc vừa gấp đi ngược xuống góc dưới cùng.',
        'Gấp hai góc dưới chéo hướng ra ngoài để tạo thành chân rùa như hình.',
        'Lật ngược tờ giấy lại và chú rùa của bạn đã hoàn thành!',
      ],
    },
    {
      'title': 'Cá Voi Origami',
      'difficulty': '★☆☆☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-00-1320x1320.jpg',
      'level': 'Easy',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-01.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-02.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-03.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-04.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-05.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-06.jpg',
        'https://origami.guide/wp-content/uploads/2020/08/origami-whale-tutorial-07.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp, thân cá voi sẽ có màu này.',
        'Đây là mặt sau của giấy, mặt này sẽ không lộ ra ngoài. Bắt đầu với mặt này hướng lên trên.',
        'Đặt tờ giấy theo hướng hình kim cương, gấp đôi từ góc bên phải sang góc bên trái.',
        'Mở tờ giấy ra. Bây giờ bạn có một đường nếp gấp dọc ở giữa.',
        'Gấp mép dưới bên trái và mép dưới bên phải trùng vào đường nếp gấp dọc ở giữa.',
        'Lật ngược tờ giấy ra mặt sau và xoay ngược chiều kim đồng hồ một chút.',
        'Gấp đôi tờ giấy từ dưới lên trên sao cho mép dưới trùng với mép trên, sau đó gập nhẹ phần đuôi lên để hoàn thành cá voi.',
      ],
    },
    {
      'title': 'Thỏ Origami',
      'difficulty': '★☆☆☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-00-1320x1320.jpg',
      'level': 'Easy',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-01.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-02.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-03.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-04.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-05.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-06.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-07.jpg',
        'https://origami.guide/wp-content/uploads/2024/02/origami-rabbit-mask-face-tutorial-08.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp.',
        'Đây là mặt sau của giấy gấp, tai và mắt chú thỏ sẽ có màu này.',
        'Gấp đôi tờ giấy từ góc dưới lên góc trên để tạo hình tam giác.',
        'Tiếp theo, gấp góc bên phải chéo lên góc trên cùng.',
        'Gấp góc bên trái chéo lên góc trên cùng.',
        'Lật ngược tờ giấy sang mặt bên kia, giữ cho phần đầu mở hướng ở phía trên.',
        'Gấp một lớp giấy từ phía trên đi xuống dưới.',
        'Gấp góc dưới cùng của lớp giấy phía trước lên để tạo hình mũi và khuôn mặt chú thỏ.',
      ],
    },
    {
      'title': 'Hoa Sen Origami',
      'difficulty': '★★☆☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-00.jpg',
      'level': 'Easy',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-01-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-02-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-03-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-04-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-05-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-06-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-07-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/04/easy-origami-lotus-tutorial-08-825x550.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt sau của giấy gấp (thường là màu trắng).',
        'Gấp đôi tờ giấy từ dưới lên trên.',
        'Mở tờ giấy ra để tạo nếp gấp nằm ngang ở giữa.',
        'Gấp đôi tờ giấy từ phải sang trái.',
        'Mở tờ giấy ra để tạo nếp gấp dọc ở giữa.',
        'Gấp góc dưới bên phải vào đúng tâm điểm của tờ giấy.',
        'Tiếp tục gấp ba góc còn lại vào tâm điểm của tờ giấy.',
        'Xoay nhẹ tờ giấy và chuẩn bị cho các bước tiếp theo để tạo cánh hoa sen.',
      ],
    },
    {
      'title': 'Hoa Ly Origami',
      'difficulty': '★★★☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-00-1320x1320.jpg',
      'level': 'Medium',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-33-768x512.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-01-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-02-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-03-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-04-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-05-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-06-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-07-1.jpg',
        'https://origami.guide/wp-content/uploads/2021/04/origami-lily-flower-tutorial-08-1.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp, hoa ly của bạn sẽ có màu này.',
        'Đây là mặt sau của giấy, bạn sẽ thấy màu này ở phía trong bông hoa.',
        'Bắt đầu bằng cách gấp đôi tờ giấy từ góc dưới lên góc trên.',
        'Mở nếp gấp vừa thực hiện.',
        'Gấp đôi tờ giấy từ góc bên phải sang góc bên trái.',
        'Mở nếp gấp dọc vừa thực hiện.',
        'Lật ngược tờ giấy sang mặt bên kia và xoay thẳng lại.',
        'Gấp mép dưới lên mép trên cùng.',
        'Tạo nếp gấp chéo và ấn nhẹ để tạo thành hình bông hoa ly cơ bản.',
      ],
    },
    {
      'title': 'Bướm Origami',
      'difficulty': '★★★☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-00-1320x1320.jpg',
      'level': 'Medium',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-01-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-02-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-03-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-04-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-05-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-06-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-07-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-08-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2019/05/origami-butterfly-tutorial-09-825x550.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt trước của giấy gấp, chú bướm sẽ có màu này.',
        'Đây là mặt sau của giấy gấp.',
        'Gấp chéo tờ giấy từ góc trên bên trái xuống góc dưới bên phải.',
        'Mở nếp gấp chéo vừa thực hiện.',
        'Gấp chéo tờ giấy từ góc trên bên phải xuống góc dưới bên trái.',
        'Mở nếp gấp chéo vừa thực hiện.',
        'Lật ngược tờ giấy sang mặt bên kia.',
        'Gấp đôi tờ giấy từ dưới lên trên.',
        'Mở tờ giấy ra để hoàn thành các nếp gấp cơ bản chuẩn bị tạo hình cánh bướm.',
      ],
    },
    {
      'title': 'Hoa Đơn Giản',
      'difficulty': '★☆☆☆☆',
      'image': 'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-00.jpg',
      'level': 'Easy',
      'stepImages': [
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-01-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-02-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-03-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-04-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-05-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-06-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-07-825x550.jpg',
        'https://origami.guide/wp-content/uploads/2018/03/easy-origami-flower-tutorial-08-825x550.jpg',
      ],
      'stepDescriptions': [
        'Đây là mặt sau của tờ giấy gấp (thường là màu trắng).',
        'Gấp góc dưới lên góc trên và miết chặt nếp gấp.',
        'Gấp góc bên phải sang bên trái, ấn nhẹ ở mép dưới để đánh dấu điểm chính giữa.',
        'Mở nếp gấp vừa thực hiện.',
        'Gấp góc bên phải hướng lên trên xiên một góc bắt đầu từ điểm chính giữa vừa đánh dấu.',
        'Làm tương tự với góc bên trái hướng lên trên để tạo thành cánh hoa đơn giản.',
        'Tiếp theo chúng ta sẽ làm cành hoa. Chuẩn bị tờ giấy xanh, mặt sau hướng lên trên.',
        'Gấp góc dưới lên góc trên để tạo cành nâng đỡ bông hoa.',
      ],
    },
  ];

  // Danh sách kết quả sau khi đã lọc (sẽ hiển thị lên GridView)
  List<Map<String, dynamic>> _filteredModels = [];

  @override
  void initState() {
    super.initState();
    _filteredModels = _allModels;
    _loadModels();
    _loadUserProfile();
    _loadUnreadCount();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _userService.getProfile();
      if (profile != null && mounted) {
        setState(() {
          _userAvatar = profile['avatar'] ?? '';
          ThemeManager.activeTheme = profile['activeTheme'] ?? 'default';
          ThemeManager.activePaperSkin = profile['activePaperSkin'] ?? 'default';
          // completedOrigami server trả về [{origamiId, stepCount}]
          final rawCompleted = profile['completedOrigami'] ?? [];
          _completedOrigamiIds = (rawCompleted as List)
              .map((c) => c is Map ? (c['origamiId'] ?? '').toString() : c.toString())
              .where((id) => id.isNotEmpty)
              .toList();
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final count = await _userService.getUnreadNotificationsCount();
      if (mounted) {
        setState(() {
          _unreadNotificationsCount = count;
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  void _showNotificationsDialog() async {
    // Mark notifications as read and refresh unread count
    await _userService.markNotificationsRead();
    _loadUnreadCount();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        List<dynamic> localNotifications = [];
        bool isLoadingLocal = true;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (isLoadingLocal) {
              _userService.getNotifications().then((data) {
                if (context.mounted) {
                  setDialogState(() {
                    localNotifications = data;
                    isLoadingLocal = false;
                  });
                }
              });
            }

            return AlertDialog(
              backgroundColor: ThemeManager.getGradientColors().first,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.notifications, color: Colors.amber, size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Thông Báo',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: isLoadingLocal
                    ? const SizedBox(
                        height: 150,
                        child: Center(child: CircularProgressIndicator(color: Colors.amber)),
                      )
                    : localNotifications.isEmpty
                        ? const SizedBox(
                            height: 150,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.notifications_off_outlined, color: Colors.white30, size: 48),
                                  SizedBox(height: 12),
                                  Text(
                                    'Không có thông báo mới',
                                    style: TextStyle(color: Colors.white60, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            itemCount: localNotifications.length,
                            separatorBuilder: (context, index) => Divider(color: Colors.white.withOpacity(0.05)),
                            itemBuilder: (context, index) {
                              final item = localNotifications[index];
                              final type = item['type'] ?? 'like';
                              final senderName = item['senderName'] ?? 'Ai đó';
                              final createdAtStr = item['createdAt'];
                              final createdAt = createdAtStr != null 
                                  ? DateTime.parse(createdAtStr).toLocal() 
                                  : DateTime.now();

                              String message = "";
                              IconData icon;
                              Color iconColor;

                              if (type == 'like') {
                                message = "đã thích bài viết của bạn.";
                                icon = Icons.favorite;
                                iconColor = Colors.redAccent;
                              } else {
                                message = "đã bình luận bài viết của bạn.";
                                icon = Icons.comment;
                                iconColor = Colors.blueAccent;
                              }

                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 16,
                                      backgroundColor: iconColor.withOpacity(0.15),
                                      child: Icon(icon, color: iconColor, size: 16),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          RichText(
                                            text: TextSpan(
                                              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.3),
                                              children: [
                                                TextSpan(
                                                  text: senderName,
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                const TextSpan(text: " "),
                                                TextSpan(text: message),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatTimeAgo(createdAt),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.4),
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Đóng', style: TextStyle(color: Colors.white70)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 7) {
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    } else if (diff.inDays >= 1) {
      return "${diff.inDays} ngày trước";
    } else if (diff.inHours >= 1) {
      return "${diff.inHours} giờ trước";
    } else if (diff.inMinutes >= 1) {
      return "${diff.inMinutes} phút trước";
    } else {
      return "Vừa xong";
    }
  }

  Future<void> _loadModels() async {
    setState(() {
      _isLoadingModels = true;
    });
    final apiModels = await _origamiService.getAll();
    setState(() {
      _isLoadingModels = false;
      if (apiModels.isNotEmpty) {
        _allModels.clear();
        for (var model in apiModels) {
          _allModels.add({
            'id': model['_id'],
            'title': model['title'],
            'difficulty': model['difficulty'],
            'image': model['image'],
            'level': model['level'],
            'stepImages': List<String>.from(model['stepImages'] ?? []),
            'stepDescriptions': List<String>.from(model['stepDescriptions'] ?? []),
          });
        }
        _filteredModels = _allModels;
      }
    });
    _checkSavedProgress();
  }

  Future<void> _checkSavedProgress() async {
    final progress = await SessionManager.getProgress();
    if (progress != null) {
      final String progressId = progress['id'];
      final String progressTitle = progress['title'];
      final int progressStep = progress['step'];

      final model = _allModels.firstWhere(
        (m) => m['id'] == progressId || m['title'] == progressTitle,
        orElse: () => {},
      );

      if (model.isNotEmpty) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              backgroundColor: ThemeManager.getGradientColors().first,
              title: const Text(
                'Tiếp tục gấp giấy',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              content: Text(
                'Bạn đang ở bước $progressStep của $progressTitle, bạn có muốn tiếp tục?',
                style: const TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context); // Close dialog
                    await SessionManager.clearProgress();
                  },
                  child: const Text('Không', style: TextStyle(color: Colors.white60)),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrigamiStepsScreen(
                          id: model['id'],
                          title: model['title'],
                          stepImages: model['stepImages'],
                          stepDescriptions: model['stepDescriptions'],
                          initialPage: progressStep - 1,
                        ),
                      ),
                    );
                  },
                  child: const Text('Tiếp tục', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        });
      }
    }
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
        backgroundColor: ThemeManager.getGradientColors().first.withOpacity(0.95),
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
              ListTile(
                leading: const Icon(Icons.emoji_events_outlined, color: Colors.amber),
                title: const Text('Bảng Xếp Hạng', style: TextStyle(color: Colors.white, fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/leaderboard');
                },
              ),
              ListTile(
                leading: const Icon(Icons.storefront_outlined, color: Colors.pinkAccent),
                title: const Text('Cửa Hàng Quà Tặng', style: TextStyle(color: Colors.white, fontSize: 16)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/shop').then((_) {
                    _loadUnreadCount();
                    _loadUserProfile();
                  });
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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ThemeManager.getGradientColors(),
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
                child: _isLoadingModels
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : _filteredModels.isEmpty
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
                            id: item['id'] ?? '',
                            title: item['title']!,
                            difficulty: item['difficulty']!,
                            imagePath: item['image']!,
                            level: item['level']!,
                            stepImages: List<String>.from(item['stepImages'] ?? []),
                            stepDescriptions: List<String>.from(item['stepDescriptions'] ?? []),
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
            const SizedBox(width: 4),

            // Notification Bell with Red Dot
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_none, color: Colors.white, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    _showNotificationsDialog();
                  },
                ),
                if (_unreadNotificationsCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: ThemeManager.getGradientColors().first, width: 1.5),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 10,
                        minHeight: 10,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UserProfileScreen()),
                ).then((_) {
                  _loadUserProfile();
                });
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white.withOpacity(0.2),
                backgroundImage: _userAvatar.isNotEmpty
                    ? MemoryImage(base64Decode(_userAvatar))
                    : null,
                child: _userAvatar.isEmpty
                    ? const Icon(Icons.person, color: Colors.white, size: 20)
                    : null,
              ),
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
    required String id,
    required String title,
    required String difficulty,
    required String imagePath,
    required String level,
    required List<String> stepImages,
    required List<String> stepDescriptions,
  }) {
    return GestureDetector(
      onTap: () async {
        final isCompleted = _completedOrigamiIds.contains(id);

        // Nếu đã hoàn thành, kiểm tra xem có bước mới không
        if (isCompleted) {
          final result = await _userService.checkNewSteps(id);
          final hasNewStep = result['hasNewStep'] == true;

          if (hasNewStep && mounted) {
            // Hiện dialog thông báo
            final wantRefold = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: ThemeManager.getGradientColors().first,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: const Row(
                  children: [
                    Icon(Icons.new_releases, color: Colors.amber, size: 26),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Có bước mới!',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                content: Text(
                  'Mẫu "$title" đã được cập nhật thêm bước mới! \n\nBạn có muốn xem lại và gấp lại từ đầu không?',
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Để sau', style: TextStyle(color: Colors.white60)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeManager.getGradientColors().last,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Gấp lại!', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );

            if (wantRefold != true) return; // user chọn "Để sau"
          }
        }

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrigamiStepsScreen(
              id: id,
              title: title,
              stepImages: stepImages,
              stepDescriptions: stepDescriptions,
              isCompleted: _completedOrigamiIds.contains(id),
            ),
          ),
        ).then((_) {
          _loadUserProfile();
        });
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
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.zero, 
                      color: Colors.white.withOpacity(0.05),
                      child: imagePath.startsWith('http')
                          ? Image.network(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.insert_photo,
                                size: 50,
                                color: Colors.white30,
                              ),
                            )
                          : Image.asset(
                              imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.insert_photo,
                                size: 50,
                                color: Colors.white30,
                              ),
                            ),
                    ),
                    if (_completedOrigamiIds.contains(id))
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                  ],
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
  final String id;
  final String title;
  final List<String> stepImages;
  final List<String> stepDescriptions;
  final int initialPage;
  final bool isCompleted;

  const OrigamiStepsScreen({
    super.key,
    required this.id,
    required this.title,
    required this.stepImages,
    required this.stepDescriptions,
    this.initialPage = 0,
    this.isCompleted = false,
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
    _selectedStepIndex = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);
    if (widget.initialPage > 0) {
      _isFullScreenMode = true;
    }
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
    
    // Save progress locally
    SessionManager.saveProgress(
      widget.id,
      widget.title,
      stepIndex + 1,
    );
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
    return _isFullScreenMode 
        ? _buildFullScreenMode(widget.stepImages) 
        : _buildStepsList(widget.stepImages);
  }

  Widget _buildStepsList(List<String> stepImages) {
    final stepTitles = List.generate(stepImages.length, (i) => 'Bước ${i + 1}');
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ThemeManager.getGradientColors(),
          ),
        ),
        child: SafeArea(
          child: ListView.builder(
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
                        stepImages[index].trim().startsWith('http')
                            ? Image.network(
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
                              )
                            : Image.asset(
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
        ),
      ),
    );
  }

  Widget _buildFullScreenMode(List<String> stepImages) {
    return Scaffold(
      backgroundColor: ThemeManager.getGradientColors().first,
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
                              onPageChanged: (index) {
                                setState(() {
                                  _selectedStepIndex = index;
                                });
                                SessionManager.saveProgress(
                                  widget.id,
                                  widget.title,
                                  index + 1,
                                );
                              },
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
                      
                      if (_selectedStepIndex == stepImages.length - 1)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20, 
                            vertical: isLandscape ? 6 : 12,
                          ),
                          decoration: BoxDecoration(
                            color: ThemeManager.getGradientColors().first,
                            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
                          ),
                          child: SizedBox(
                            height: isLandscape ? 40 : 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: widget.isCompleted ? Colors.white24 : Colors.greenAccent,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: widget.isCompleted
                                  ? () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Bạn đã tích lũy điểm từ mẫu này rồi. Hãy thử các mẫu mới nhé! 😊'),
                                        ),
                                      );
                                    }
                                  : () => _captureAndShare(context),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      widget.isCompleted
                                          ? 'Bạn đã hoàn thành mẫu này rồi'
                                          : '✨ Tôi đã hoàn thành',
                                      style: TextStyle(
                                        color: widget.isCompleted ? Colors.white70 : Colors.black,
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
                            "${index + 1}/${widget.stepDescriptions.length}",
                            style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    // Ảnh hướng dẫn
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                        child: Container(
                          decoration: _getPaperSkinDecoration(),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: stepImage.trim().startsWith('http')
                              ? Image.network(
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
                                )
                              : Image.asset(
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
                          index < widget.stepDescriptions.length ? widget.stepDescriptions[index] : "Đang cập nhật nội dung...",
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
                      "${index + 1}/${widget.stepDescriptions.length}",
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
                  child: Container(
                    decoration: _getPaperSkinDecoration(),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                    child: stepImage.trim().startsWith('http')
                        ? Image.network(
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
                          )
                        : Image.asset(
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
                          index < widget.stepDescriptions.length ? widget.stepDescriptions[index] : "Đang cập nhật nội dung...",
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
        final String id = widget.id;
        
        // Mark as completed in DB
        if (id.isNotEmpty && !id.startsWith('1') && !id.startsWith('2') && !id.startsWith('3')) {
          final res = await UserService().completeOrigami(id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(res['message'] ?? 'Chúc mừng bạn đã hoàn thành!'),
                duration: const Duration(seconds: 4),
              ),
            );
          }
        }

        // Get base64 string of the photo
        String? base64Image;
        try {
          final bytes = await File(photo.path).readAsBytes();
          base64Image = 'data:image/png;base64,${base64Encode(bytes)}';
        } catch (e) {
          // ignore
        }

        _showShareDialog(context, photo.path, base64Image);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  void _showShareDialog(BuildContext context, String imagePath, String? base64Image) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeManager.getGradientColors().first,
        title: const Text(
          'Chúc mừng!',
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
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog
              
              if (base64Image != null) {
                // Save to user gallery when selecting 'No'
                await UserService().uploadToGallery(base64Image);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã lưu ảnh vào thư viện cá nhân của bạn!')),
                  );
                }
              }
              
              await SessionManager.clearProgress();

              // Đưa định hướng màn hình về lại Portrait
              SystemChrome.setPreferredOrientations([
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]);
              Navigator.pop(context); // Quay về homepage
            },
            child: const Text('Không', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog
              
              if (base64Image != null) {
                // Share to community when selecting 'Yes'
                await PostService().create(
                  'Tôi đã hoàn thành gấp ${widget.title}!',
                  base64Image,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã chia sẻ thành quả lên Community!')),
                  );
                }
              }
              
              await SessionManager.clearProgress();

              // Đưa định hướng màn hình về dọc
              SystemChrome.setPreferredOrientations([
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]);
              Navigator.pushReplacementNamed(context, '/community');
            },
            child: const Text('Có', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  BoxDecoration _getPaperSkinDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.0),
    );
  }
}