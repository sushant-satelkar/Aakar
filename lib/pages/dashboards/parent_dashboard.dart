import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../providers/emotion_history_provider.dart';
import '../../providers/auth_provider.dart';

/// 👨‍👩‍👧 Parent Dashboard — Home-focused emotional support for parents
class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _selectedTab = 0;

  static const _tabs = ['Overview', 'Reports', 'Practice', 'Messages'];

  @override
  Widget build(BuildContext context) {
    final emotionHistory = context.watch<EmotionHistoryProvider>();
    final auth = context.watch<AuthProvider>();
    final distribution = emotionHistory.getEmotionDistribution();
    final userName = auth.currentUser?.fullName ?? 'Parent';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: _buildAppBar(context, userName),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildOverviewTab(emotionHistory, distribution),
                _buildReportsTab(distribution),
                _buildPracticeTab(context),
                _buildMessagesTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, String userName) {
    return AppBar(
      backgroundColor: const Color(0xFF26C6DA),
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${userName.split(' ').first}! 👋',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const Text(
            'Parent Dashboard',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          onPressed: () => Navigator.pushNamed(context, '/settings'),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: const Color(0xFF26C6DA),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final selected = _selectedTab == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color:
                          selected ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  _tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white60,
                    fontWeight: selected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ─── OVERVIEW TAB ──────────────────────────────────────────────────────────

  Widget _buildOverviewTab(
      EmotionHistoryProvider emotionHistory, Map<String, int> distribution) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat Cards
          FadeInDown(
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: '📊',
                    title: 'Total Scans',
                    value: '${emotionHistory.history.length}',
                    color: const Color(0xFF26C6DA),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    icon: '😊',
                    title: 'Most Common',
                    value: _getMostCommonEmotion(distribution),
                    color: const Color(0xFF7C4DFF),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Emotional Progress
          FadeInLeft(
            delay: const Duration(milliseconds: 100),
            child: _sectionHeader('📈 Child\'s Emotional Progress'),
          ),
          const SizedBox(height: 12),
          FadeInLeft(
            delay: const Duration(milliseconds: 150),
            child: _buildEmotionProgressCard(distribution),
          ),
          const SizedBox(height: 24),

          // Therapist Notes Viewer
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('📋 Therapist Notes'),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: _buildTherapistNotesCard(),
          ),
          const SizedBox(height: 24),

          // Quick Actions
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _sectionHeader('⚡ Quick Actions'),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: _buildActionButton(
              context,
              icon: Icons.analytics,
              title: 'View Full Analytics',
              subtitle: 'Detailed emotion trends and insights',
              color: const Color(0xFF26C6DA),
              route: '/analytics',
            ),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _buildActionButton(
              context,
              icon: Icons.book,
              title: 'Behavior Guide',
              subtitle: 'Understanding autism behaviors',
              color: const Color(0xFF7C4DFF),
              route: '/behavior-guide',
            ),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 450),
            child: _buildActionButton(
              context,
              icon: Icons.chat,
              title: 'Chat Support',
              subtitle: 'Get help and advice',
              color: const Color(0xFF26C6DA),
              route: '/chatbot',
            ),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: _buildActionButton(
              context,
              icon: Icons.air,
              title: 'Calm Mode',
              subtitle: 'Breathing & relaxation exercises',
              color: const Color(0xFF43A047),
              route: '/calm-mode',
            ),
          ),
        ],
      ),
    );
  }

  // ─── REPORTS TAB ───────────────────────────────────────────────────────────

  Widget _buildReportsTab(Map<String, int> distribution) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📅 Weekly Report')),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: _buildWeeklyReportCard(distribution),
          ),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('🔄 Emotion Trends'),
          ),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 250),
            child: _buildEmotionTrendsCard(distribution),
          ),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 300),
            child: _sectionHeader('🚨 Emergency Calming Tips'),
          ),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 350),
            child: _buildCalmingTipsCard(),
          ),
        ],
      ),
    );
  }

  // ─── PRACTICE TAB ──────────────────────────────────────────────────────────

  Widget _buildPracticeTab(BuildContext context) {
    final homeExercises = [
      _Exercise(
          emoji: '🎯',
          title: 'Emotion Match',
          desc: 'Match emotions to facial expressions',
          duration: '10 min'),
      _Exercise(
          emoji: '🌬️',
          title: 'Breathing Together',
          desc: 'Guided breathing for calmness',
          duration: '5 min'),
      _Exercise(
          emoji: '🎨',
          title: 'Draw My Feelings',
          desc: 'Express emotions through drawing',
          duration: '15 min'),
      _Exercise(
          emoji: '🪞',
          title: 'Mirror Game',
          desc: 'Copy facial expressions in the mirror',
          duration: '8 min'),
      _Exercise(
          emoji: '📖',
          title: 'Emotion Story',
          desc: 'Read and discuss an emotion story',
          duration: '20 min'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('🏠 Home Practice Exercises')),
          const SizedBox(height: 4),
          const Text(
            'Assigned activities to do with your child at home',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ...homeExercises.asMap().entries.map((e) {
            return FadeInLeft(
              delay: Duration(milliseconds: e.key * 80),
              child: _buildExerciseCard(context, e.value),
            );
          }),
        ],
      ),
    );
  }

  // ─── MESSAGES TAB ──────────────────────────────────────────────────────────

  Widget _buildMessagesTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('💬 Messaging with Therapist')),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: _buildMessagingCard(context),
          ),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('📞 Schedule Session'),
          ),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 250),
            child: _buildScheduleCard(context),
          ),
        ],
      ),
    );
  }

  // ─── REUSABLE WIDGETS ──────────────────────────────────────────────────────

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1A1A2E),
      ),
    );
  }

  Widget _buildStatCard({
    required String icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionProgressCard(Map<String, int> distribution) {
    const emotionColors = {
      'happy': Color(0xFFFFC107),
      'sad': Color(0xFF42A5F5),
      'angry': Color(0xFFEF5350),
      'surprised': Color(0xFFAB47BC),
      'neutral': Color(0xFF78909C),
      'fearful': Color(0xFFFF7043),
      'disgusted': Color(0xFF66BB6A),
    };

    if (distribution.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'No emotion data yet. Start scanning to see progress!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final total = distribution.values.fold(0, (a, b) => a + b);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: distribution.entries.map((entry) {
          final color = emotionColors[entry.key] ?? const Color(0xFF78909C);
          final pct = total > 0 ? entry.value / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key[0].toUpperCase() + entry.key.substring(1),
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: color),
                    ),
                    Text(
                      '${entry.value} scans',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 8,
                    backgroundColor: color.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTherapistNotesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF26C6DA).withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.sticky_note_2_outlined, color: Color(0xFF26C6DA)),
              SizedBox(width: 8),
              Text(
                'Latest from your Therapist',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          _buildNoteItem(
              date: 'Feb 28',
              note:
                  'Child responded well to breathing exercises. Continue daily practice at home.'),
          _buildNoteItem(
              date: 'Feb 21',
              note:
                  'Emotion recognition improving. Suggest using the Feeling Faces chart at dinner.'),
        ],
      ),
    );
  }

  Widget _buildNoteItem({required String date, required String note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF26C6DA).withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              date,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00ACC1)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(note,
                style:
                    const TextStyle(fontSize: 13, color: Color(0xFF444444))),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String route,
  }) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyReportCard(Map<String, int> distribution) {
    final total = distribution.values.fold(0, (a, b) => a + b);
    final happy = distribution['happy'] ?? 0;
    final moodScore = total > 0 ? ((happy / total) * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF26C6DA), Color(0xFF7C4DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF26C6DA).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Summary',
            style: TextStyle(
                color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$moodScore%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'Positive Mood Score',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              const Text('📊',
                  style: TextStyle(fontSize: 60)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildReportStat('Total Scans', '$total'),
              _buildReportStat(
                  'Happy Moments', '$happy'),
              _buildReportStat('This Week',
                  total > 5 ? '🔥 Active' : '😴 Low'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label,
            style:
                const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  Widget _buildEmotionTrendsCard(Map<String, int> distribution) {
    if (distribution.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'No data yet. Start emotion scans to see trends!',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    const emojis = {
      'happy': '😊',
      'sad': '😢',
      'angry': '😠',
      'surprised': '😲',
      'neutral': '😐',
      'fearful': '😨',
      'disgusted': '🤢',
    };
    final maxVal =
        distribution.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: distribution.entries.map((entry) {
          final pct = maxVal > 0 ? entry.value / maxVal : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    emojis[entry.key] ?? '🙂',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 14,
                      backgroundColor: const Color(0xFFEEEEEE),
                      valueColor: const AlwaysStoppedAnimation(
                          Color(0xFF26C6DA)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${entry.value}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalmingTipsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEF5350).withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEF5350), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emergency, color: Color(0xFFEF5350)),
              SizedBox(width: 8),
              Text(
                'Emergency Calming Tips',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF5350),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            'Create a quiet, safe space',
            'Reduce sensory input (lights, noise)',
            'Offer comfort items',
            'Use calm, simple language',
            'Give time and space',
          ].map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Text('• ',
                        style: TextStyle(fontSize: 16)),
                    Text(tip,
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(BuildContext context, _Exercise ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF26C6DA).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
                child:
                    Text(ex.emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text(ex.desc,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF26C6DA).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              ex.duration,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF00ACC1),
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.chat_bubble_outline,
              size: 48, color: Color(0xFF26C6DA)),
          const SizedBox(height: 12),
          const Text(
            'Send a message to your child\'s therapist.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/chatbot'),
              icon: const Icon(Icons.send),
              label: const Text('Open Messenger'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26C6DA),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Next Scheduled Session:',
              style:
                  TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
          const SizedBox(height: 8),
          const Text(
            'Thursday, March 6 — 10:00 AM',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF26C6DA)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Reschedule',
                      style: TextStyle(color: Color(0xFF26C6DA))),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF26C6DA),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getMostCommonEmotion(Map<String, int> distribution) {
    if (distribution.isEmpty) return 'N/A';
    final sorted = distribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key[0].toUpperCase() +
        sorted.first.key.substring(1);
  }
}

class _Exercise {
  final String emoji;
  final String title;
  final String desc;
  final String duration;

  const _Exercise({
    required this.emoji,
    required this.title,
    required this.desc,
    required this.duration,
  });
}
