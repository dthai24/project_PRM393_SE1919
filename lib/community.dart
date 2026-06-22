import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedFile;

  // Danh sách dữ liệu bài đăng động (State)
  final List<Map<String, dynamic>> _posts = [
    {
      'id': 'post_1',
      'author': 'Origami King',
      'avatarId': '1',
      'content': 'Vừa hoàn thành xong mẫu Rồng Thần mất 4 tiếng đồng hồ! Đẹp không mọi người?',
      'isAsset': true,
      'postImage': 'images/logo.png',
      'likes': 24,
      'isLiked': false,
      'time': '10 mins ago',
      'comments': [
        {'user': 'Giấy & Kéo', 'text': 'Đẹp quá bạn ơi, xin link hướng dẫn với!'},
        {'user': 'Newbie Gấp Giấy', 'text': 'Khéo tay quá, nhìn ngưỡng mộ thật.'},
      ]
    },
    {
      'id': 'post_2',
      'author': 'Giấy & Kéo',
      'avatarId': '2',
      'content': 'Mẫu hoa sen này gấp bằng giấy hiệu ứng phản quang đẹp lắm.',
      'isAsset': true,
      'postImage': null,
      'likes': 12,
      'isLiked': true,
      'time': '1 hour ago',
      'comments': <Map<String, String>>[]
    },
  ];

  // CHỨC NĂNG: Thả tim bài viết
  void _toggleLike(int index) {
    setState(() {
      if (_posts[index]['isLiked']) {
        _posts[index]['isLiked'] = false;
        _posts[index]['likes']--;
      } else {
        _posts[index]['isLiked'] = true;
        _posts[index]['likes']++;
      }
    });
  }

  // CHỨC NĂNG: Chia sẻ bài viết – tạo URL & hiện Bottom Sheet
  void _sharePost(Map<String, dynamic> post) {
    final String postId = post['id'] ?? 'unknown';
    final String author = post['author'] ?? 'anonymous';
    // Tạo URL dạng deep-link giả lập cho bài viết
    final String shareUrl =
        'https://origami-community.app/posts/$postId?author=${Uri.encodeComponent(author)}';

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF3D2658),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Chia sẻ bài viết',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // URL preview box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded, color: Color(0xFFC1498C), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        shareUrl,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Nút sao chép link
              _shareOption(
                icon: Icons.copy_rounded,
                color: const Color(0xFF7B61FF),
                label: 'Sao chép liên kết',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: shareUrl));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
                          SizedBox(width: 10),
                          Text('Đã sao chép liên kết vào clipboard!'),
                        ],
                      ),
                      backgroundColor: const Color(0xFF3D2658),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Chia sẻ lên Facebook
              _shareOption(
                icon: Icons.facebook_rounded,
                color: const Color(0xFF1877F2),
                label: 'Chia sẻ lên Facebook',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: shareUrl));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Link đã copy! Hãy paste vào Facebook để chia sẻ.'),
                      backgroundColor: const Color(0xFF1877F2),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Chia sẻ qua Zalo / Messenger
              _shareOption(
                icon: Icons.chat_rounded,
                color: const Color(0xFF00B4F3),
                label: 'Chia sẻ qua Zalo / Messenger',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: shareUrl));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Link đã copy! Hãy paste vào Zalo hoặc Messenger.'),
                      backgroundColor: const Color(0xFF00B4F3),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),

              // Chia sẻ qua Email
              _shareOption(
                icon: Icons.email_rounded,
                color: const Color(0xFFEA4335),
                label: 'Chia sẻ qua Email',
                onTap: () {
                  Clipboard.setData(ClipboardData(text: shareUrl));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Link đã copy! Hãy paste vào ứng dụng Email.'),
                      backgroundColor: const Color(0xFFEA4335),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget helper cho mỗi dòng lựa chọn chia sẻ
  Widget _shareOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white30, size: 14),
          ],
        ),
      ),
    );
  }

  // CHỨC NĂNG: Xóa bài đăng
  void _deletePost(int index) {
    setState(() {
      _posts.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa bài viết thành công! 🗑️')),
    );
  }

  // CHỨC NĂNG: Hiển thị Bottom Sheet Bình luận
  void _showCommentsBottomSheet(int postIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF3D2658),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            final comments = (_posts[postIndex]['comments'] ?? <dynamic>[]) as List;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20, left: 16, right: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50, height: 5,
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Bình luận (${comments.length})',
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  // Danh sách hiển thị bình luận
                  Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: comments.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text('Chưa có bình luận nào. Hãy là người đầu tiên!', style: TextStyle(color: Colors.white38)),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: comments.length,
                            itemBuilder: (context, cIndex) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      backgroundColor: Colors.white12,
                                      child: Text(comments[cIndex]['user'][0], style: const TextStyle(color: Colors.white, fontSize: 12)),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.06),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(comments[cIndex]['user'], style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
                                            const SizedBox(height: 3),
                                            Text(comments[cIndex]['text'], style: const TextStyle(color: Colors.white, fontSize: 13.5)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 15),

                  // Thanh nhập bình luận mới
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Viết bình luận...',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFFC1498C)),
                        onPressed: () {
                          if (_commentController.text.trim().isNotEmpty) {
                            setState(() {
                              setModalState(() {
                                comments.add({
                                  'user': 'Bạn (Me)',
                                  'text': _commentController.text.trim(),
                                });
                              });
                            });
                            _commentController.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Hàm render hình ảnh linh hoạt tự động nhận diện Web/Mobile
  Widget _renderPostImage(dynamic postImage, bool isAsset) {
    if (postImage == null) return const SizedBox();
    if (isAsset) {
      return Image.asset(postImage, fit: BoxFit.contain);
    } else {
      if (kIsWeb) {
        return Image.network(postImage, fit: BoxFit.contain);
      } else {
        return Image.file(File(postImage), fit: BoxFit.contain);
      }
    }
  }

  // Hộp thoại tạo bài đăng mới kèm chọn ảnh từ thiết bị
  void _showCreatePostDialog() {
    _pickedFile = null;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> _pickImageFromGallery() async {
              final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
              if (image != null) {
                setDialogState(() {
                  _pickedFile = image;
                });
              }
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF3D2658),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Tạo bài viết mới', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _postController,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Bạn đang nghĩ gì về Origami...?',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.1),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 15),
                    if (_pickedFile != null)
                      Stack(
                        children: [
                          Container(
                            height: 140, width: double.infinity,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white24)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: kIsWeb ? Image.network(_pickedFile!.path, fit: BoxFit.cover) : Image.file(File(_pickedFile!.path), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 5, right: 5,
                            child: GestureDetector(
                              onTap: () => setDialogState(() => _pickedFile = null),
                              child: CircleAvatar(radius: 12, backgroundColor: Colors.black.withOpacity(0.6), child: const Icon(Icons.close, color: Colors.white, size: 14)),
                            ),
                          ),
                        ],
                      ),
                    if (_pickedFile == null) const SizedBox(height: 5),
                    if (_pickedFile == null)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Colors.white24),
                        ),
                        icon: const Icon(Icons.photo_library_outlined, color: Colors.amber),
                        label: const Text('Chọn ảnh từ thiết bị'),
                        onPressed: _pickImageFromGallery,
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _postController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Hủy', style: TextStyle(color: Colors.white60)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC1498C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () {
                    if (_postController.text.trim().isNotEmpty || _pickedFile != null) {
                      setState(() {
                        _posts.insert(0, {
                          'id': 'post_${DateTime.now().millisecondsSinceEpoch}',
                          'author': 'Bạn (Me)',
                          'avatarId': 'U',
                          'content': _postController.text.trim(),
                          'isAsset': false,
                          'postImage': _pickedFile?.path,
                          'likes': 0,
                          'isLiked': false,
                          'time': 'Just now',
                          'comments': <Map<String, String>>[]
                        });
                      });
                      _postController.clear();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đăng bài thành công! 🎉')));
                    }
                  },
                  child: const Text('Đăng bài', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _postController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Space', style: TextStyle(color: Colors.white, fontStyle: FontStyle.italic)),
        backgroundColor: const Color(0xFF3D2658),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostDialog,
        backgroundColor: const Color(0xFFC1498C),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3D2658), Color(0xFF6B2F68), Color(0xFF9E3F7C)],
          ),
        ),
        child: _posts.isEmpty
            ? const Center(
                child: Text('Chưa có bài đăng nào trong cộng đồng.', style: TextStyle(color: Colors.white60)),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final item = _posts[index];
                  return Card(
                    color: Colors.white.withOpacity(0.12),
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFC1498C).withOpacity(0.4),
                                    child: Text(item['avatarId'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item['author'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                      const SizedBox(height: 2),
                                      Text(item['time'], style: const TextStyle(color: Colors.white38, fontSize: 11)),
                                    ],
                                  ),
                                ],
                              ),
                              
                              // ĐÃ CẬP NHẬT: Phân quyền menu nút 3 chấm thông minh dựa vào tác giả
                              PopupMenuButton<String>(
                                icon: const Icon(Icons.more_horiz, color: Colors.white70),
                                color: const Color(0xFF6B2F68),
                                onSelected: (value) {
                                  if (value == 'delete') {
                                    _deletePost(index);
                                  }
                                },
                                itemBuilder: (BuildContext context) {
                                  final bool isMyPost = item['author'] == 'Bạn (Me)';

                                  return [
                                    if (isMyPost)
                                      PopupMenuItem<String>(
                                        value: 'delete',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.delete_forever, color: Colors.redAccent, size: 20),
                                            SizedBox(width: 8),
                                            Text('Xóa bài đăng', style: TextStyle(color: Colors.white, fontSize: 14)),
                                          ],
                                        ),
                                      )
                                    else
                                      PopupMenuItem<String>(
                                        enabled: false, // Làm mờ, không cho ấn bài người khác
                                        value: 'report',
                                        child: Row(
                                          children: const [
                                            Icon(Icons.report_problem_outlined, color: Colors.white38, size: 20),
                                            SizedBox(width: 8),
                                            Text('Bài viết của người khác', style: TextStyle(color: Colors.white38, fontSize: 14)),
                                          ],
                                        ),
                                      ),
                                  ];
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          if (item['content'].toString().isNotEmpty) ...[
                            Text(item['content'], style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.4)),
                            const SizedBox(height: 12),
                          ],

                          if (item['postImage'] != null) ...[
                            Container(
                              width: double.infinity, height: 200,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white.withOpacity(0.05)),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _renderPostImage(item['postImage'], item['isAsset']),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          Container(height: 1, color: Colors.white.withOpacity(0.08)),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              // Nút Thả tim
                              InkWell(
                                onTap: () => _toggleLike(index),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                                  child: Row(
                                    children: [
                                      Icon(item['isLiked'] ? Icons.favorite : Icons.favorite_border, color: item['isLiked'] ? Colors.redAccent : Colors.white70, size: 20),
                                      const SizedBox(width: 6),
                                      Text('${item['likes']}', style: TextStyle(color: item['isLiked'] ? Colors.redAccent : Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              
                              // Nút Bình luận
                              InkWell(
                                onTap: () => _showCommentsBottomSheet(index),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white70, size: 19),
                                      const SizedBox(width: 5),
                                      Text(
                                        '(${(item['comments'] ?? []).length})',
                                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(width: 4),

                              // Nút Chia sẻ
                              InkWell(
                                onTap: () => _sharePost(item),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
                                  child: Row(
                                    children: const [
                                      Icon(Icons.share_rounded, color: Color.fromARGB(255, 255, 255, 255), size: 19),
                                      SizedBox(width: 5),
                                      Text(
                                        'Chia sẻ',
                                        style: TextStyle(color: Color.fromARGB(255, 240, 240, 240), fontSize: 13, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}