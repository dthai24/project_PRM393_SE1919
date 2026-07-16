import 'dart:convert';
import 'package:flutter/material.dart';
import 'data/user_service.dart';
import 'data/theme_manager.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final UserService _userService = UserService();
  List<dynamic> _leaderboard = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() {
      _isLoading = true;
    });
    final data = await _userService.getLeaderboard();
    setState(() {
      _leaderboard = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topThree = _leaderboard.take(3).toList();
    final remaining = _leaderboard.skip(3).toList();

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
              // Custom Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    const Row(
                      children: [
                        Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                        SizedBox(width: 10),
                        Text(
                          'Bảng Xếp Hạng',
                          style: TextStyle(
                            color: Colors.white, 
                            fontWeight: FontWeight.bold, 
                            fontSize: 22,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Leaderboard content
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.amber),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadLeaderboard,
                        color: Colors.amber,
                        child: _leaderboard.isEmpty
                            ? const Center(
                                child: Text(
                                  'Chưa có dữ liệu xếp hạng',
                                  style: TextStyle(color: Colors.white60, fontSize: 16),
                                ),
                              )
                            : CustomScrollView(
                                slivers: [
                                  // 1. Podium Section (Top 3)
                                  if (topThree.isNotEmpty)
                                    SliverToBoxAdapter(
                                      child: _buildPodium(topThree),
                                    ),

                                  // 2. Remaining List Header
                                  if (remaining.isNotEmpty)
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 8),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Thứ Hạng Khác',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.8),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                            Text(
                                              '${remaining.length} người dùng',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(0.5),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                  // 3. Remaining List Items
                                  SliverPadding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) {
                                          final item = remaining[index];
                                          final rank = index + 4; // since skip(3)
                                          final name = item['name'] ?? '';
                                          final points = item['points'] ?? 0;
                                          final streak = item['streak'] ?? 0;

                                          return Container(
                                            margin: const EdgeInsets.only(bottom: 12),
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.08),
                                              borderRadius: BorderRadius.circular(20),
                                              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
                                            ),
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 36,
                                                  child: Center(
                                                    child: CircleAvatar(
                                                      radius: 13,
                                                      backgroundColor: Colors.white12,
                                                      child: Text(
                                                        '$rank',
                                                        style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Container(
                                                  padding: const EdgeInsets.all(2),
                                                  decoration: _getFrameDecoration(item['activeFrame'], Colors.white.withOpacity(0.12)),
                                                  child: CircleAvatar(
                                                    radius: 16,
                                                    backgroundColor: Colors.white.withOpacity(0.08),
                                                    backgroundImage: item['avatar'] != null && (item['avatar'] as String).isNotEmpty
                                                        ? MemoryImage(base64Decode(item['avatar'] as String))
                                                        : null,
                                                    child: item['avatar'] == null || (item['avatar'] as String).isEmpty
                                                        ? Text(
                                                            name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                                                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                                          )
                                                        : null,
                                                  ),
                                                ),
                                                const SizedBox(width: 16),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        name,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 16,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        children: [
                                                          const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 14),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            'Chuỗi gấp: $streak ngày',
                                                            style: TextStyle(
                                                              color: Colors.white.withOpacity(0.6),
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                  decoration: BoxDecoration(
                                                    color: Colors.amber.withOpacity(0.15),
                                                    borderRadius: BorderRadius.circular(10),
                                                    border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
                                                  ),
                                                  child: Text(
                                                    '$points pts',
                                                    style: const TextStyle(
                                                      color: Colors.amber,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        childCount: remaining.length,
                                      ),
                                    ),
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

  Widget _buildPodium(List<dynamic> topThree) {
    final hasRank1 = topThree.isNotEmpty;
    final hasRank2 = topThree.length > 1;
    final hasRank3 = topThree.length > 2;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.5),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.workspace_premium, color: Colors.amber, size: 22),
                SizedBox(width: 8),
                Text(
                  'Top 3 Vinh Danh',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Rank 2 (Left)
                Expanded(
                  child: hasRank2 
                      ? _buildPodiumColumn(
                          user: topThree[1],
                          rank: 2,
                          avatarSize: 60,
                          podiumHeight: 70,
                          podiumColor: Colors.blueGrey.withOpacity(0.2),
                          borderColor: Colors.blueGrey.shade300,
                          badgeColor: Colors.blueGrey,
                        )
                      : const SizedBox(),
                ),
                // Rank 1 (Center - taller)
                Expanded(
                  child: hasRank1
                      ? _buildPodiumColumn(
                          user: topThree[0],
                          rank: 1,
                          avatarSize: 76,
                          podiumHeight: 100,
                          podiumColor: Colors.amber.withOpacity(0.25),
                          borderColor: Colors.amber,
                          badgeColor: Colors.amber,
                        )
                      : const SizedBox(),
                ),
                // Rank 3 (Right)
                Expanded(
                  child: hasRank3
                      ? _buildPodiumColumn(
                          user: topThree[2],
                          rank: 3,
                          avatarSize: 56,
                          podiumHeight: 50,
                          podiumColor: Colors.brown.withOpacity(0.25),
                          borderColor: Colors.brown.shade300,
                          badgeColor: Colors.brown,
                        )
                      : const SizedBox(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodiumColumn({
    required dynamic user,
    required int rank,
    required double avatarSize,
    required double podiumHeight,
    required Color podiumColor,
    required Color borderColor,
    required Color badgeColor,
  }) {
    final name = user['name'] ?? '';
    final points = user['points'] ?? 0;
    final streak = user['streak'] ?? 0;
    final avatar = user['avatar'] ?? '';

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (rank == 1)
          const Icon(Icons.emoji_events, color: Colors.amber, size: 28)
        else if (rank == 2)
          Icon(Icons.workspace_premium, color: Colors.blueGrey.shade100, size: 24)
        else
          Icon(Icons.workspace_premium, color: Colors.brown.shade300, size: 20),
        const SizedBox(height: 4),

        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: avatarSize + 8,
              height: avatarSize + 8,
              decoration: _getFrameDecoration(user['activeFrame'], borderColor),
              child: CircleAvatar(
                radius: avatarSize / 2,
                backgroundColor: Colors.white.withOpacity(0.08),
                backgroundImage: avatar.isNotEmpty
                    ? MemoryImage(base64Decode(avatar))
                    : null,
                child: avatar.isEmpty
                    ? Text(
                        name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                        style: TextStyle(
                          fontSize: avatarSize * 0.35, 
                          fontWeight: FontWeight.bold, 
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    color: Colors.black, 
                    fontWeight: FontWeight.bold, 
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Text(
          name,
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold, 
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),

        Text(
          '$points pts',
          style: TextStyle(
            color: badgeColor, 
            fontWeight: FontWeight.bold, 
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 12),
            const SizedBox(width: 2),
            Text(
              '$streak ngày',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5), 
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Container(
          width: 60,
          height: podiumHeight,
          decoration: BoxDecoration(
            color: podiumColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            border: Border(
              top: BorderSide(color: borderColor, width: 1.5),
              left: BorderSide(color: borderColor.withOpacity(0.3), width: 1),
              right: BorderSide(color: borderColor.withOpacity(0.3), width: 1),
            ),
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                color: borderColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _getFrameDecoration(String? activeFrame, Color defaultBorderColor) {
    if (activeFrame == 'gold_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.amberAccent, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.amber,
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'sakura_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFF69B4), width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFFF1493),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'neon_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFBD00FF), width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFBD00FF),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'rainbow_fire_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.deepOrangeAccent, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.redAccent,
            blurRadius: 12,
            spreadRadius: 3,
          ),
          BoxShadow(
            color: Colors.amber,
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      );
    } else if (activeFrame == 'galaxy_star_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.cyanAccent, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.deepPurpleAccent,
            blurRadius: 14,
            spreadRadius: 4,
          ),
        ],
      );
    } else if (activeFrame == 'cyberpunk_neon_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.pinkAccent, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.cyanAccent,
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      );
    } else if (activeFrame == 'emerald_royal_frame') {
      return BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.greenAccent, width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.amber,
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      );
    }
    return BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: defaultBorderColor, width: 2),
      boxShadow: [
        BoxShadow(
          color: defaultBorderColor.withOpacity(0.3),
          blurRadius: 10,
          spreadRadius: 2,
        ),
      ],
    );
  }
}
