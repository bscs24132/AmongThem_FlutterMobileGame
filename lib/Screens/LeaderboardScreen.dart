import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:project/Screens/music_manager.dart';

import 'UserManager.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final UserManager _userManager = UserManager();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _leaderboardStream;
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _leaderboardStream = FirebaseFirestore.instance
        .collection('users')
        .orderBy('wins', descending: true)
        .snapshots();
    _loadUser();
  }

  Future<void> _loadUser() async {
    await _userManager.loadUserData();
    if (mounted) {
      setState(() {
        _isLoadingUser = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverToBoxAdapter(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _leaderboardStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _buildMessage(
                      title: 'Unable to load leaderboard',
                      subtitle: snapshot.error.toString(),
                      icon: Icons.error_outline,
                    );
                  }

                  if (!snapshot.hasData) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: _buildLoading(),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return Column(
                    children: [
                      _buildUserPanel(docs),
                      const SizedBox(height: 16),
                      if (docs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: _buildMessage(
                            title: 'No games yet',
                            subtitle: 'Be the first to win a match and claim the top spot.',
                            icon: Icons.emoji_events_outlined,
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                          itemCount: docs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final doc = docs[index];
                            final data = doc.data();
                            final username = _resolveUsername(data);
                            final wins = _parseCount(data['wins']);
                            final losses = _parseCount(data['losses']);
                            final isCurrentUser =
                                !_userManager.isGuest && doc.id == _userManager.currentUser?.uid;

                            return _buildLeaderboardRow(
                              index: index,
                              username: username,
                              wins: wins,
                              losses: losses,
                              isCurrentUser: isCurrentUser,
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'LEADERBOARD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              fontFamily: '1942report',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserPanel(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    if (_isLoadingUser) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: _buildLoadingCard(),
      );
    }

    if (_userManager.isGuest || _userManager.currentUser == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white24),
            color: Colors.white.withOpacity(0.05),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sign in to compete',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: '1942report',
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Create an account to track your wins and appear on the global leaderboard.',
                style: TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    final uid = _userManager.currentUser!.uid;
    final userIndex = docs.indexWhere((doc) => doc.id == uid);
    final userData = userIndex != -1 ? docs[userIndex].data() : null;
    final wins = userData != null ? _parseCount(userData['wins']) : _userManager.wins;
    final losses = userData != null ? _parseCount(userData['losses']) : _userManager.losses;
    final rankLabel = userIndex != -1 ? '#${userIndex + 1}' : 'Unranked';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [
              Colors.greenAccent.withOpacity(0.25),
              Colors.greenAccent.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.greenAccent.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Standing',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: '1942report',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatTile(label: 'Rank', value: rankLabel),
                const SizedBox(width: 12),
                _buildStatTile(label: 'Wins', value: '$wins'),
                const SizedBox(width: 12),
                _buildStatTile(label: 'Losses', value: '$losses'),
              ],
            ),
            if (userIndex == -1)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Win a match to enter the leaderboard.',
                  style: TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({required String label, required String value}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                fontFamily: '1942report',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardRow({
    required int index,
    required String username,
    required int wins,
    required int losses,
    required bool isCurrentUser,
  }) {
    final Widget? medal = _placementMedal(index);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentUser ? Colors.green.withOpacity(0.2) : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: isCurrentUser ? Border.all(color: Colors.greenAccent, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Text(
            '#${index + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: '1942report',
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: '1942report',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Wins: $wins   Losses: $losses',
                  style: const TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 12),
                ),
              ],
            ),
          ),
          if (medal != null) medal,
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.greenAccent)),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: const [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(Colors.white70)),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Loading your profile...',
              style: TextStyle(color: Colors.white70, fontFamily: '1942report', fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({required String title, required String subtitle, required IconData icon}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white54, size: 40),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontFamily: '1942report'),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 260,
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontFamily: '1942report'),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _placementMedal(int index) {
    switch (index) {
      case 0:
        return const Icon(Icons.emoji_events, color: Colors.amber, size: 22);
      case 1:
        return const Icon(Icons.emoji_events, color: Colors.white70, size: 20);
      case 2:
        return const Icon(Icons.emoji_events, color: Colors.deepOrangeAccent, size: 18);
      default:
        return null;
    }
  }

  String _resolveUsername(Map<String, dynamic>? data) {
    final rawName = (data?['username'] as String?)?.trim();
    if (rawName != null && rawName.isNotEmpty) {
      return rawName;
    }
    final email = data?['email'] as String?;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Unknown';
  }

  int _parseCount(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }
}