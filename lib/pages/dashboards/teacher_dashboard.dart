import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

/// 👩‍🏫 Teacher Dashboard — Classroom-focused emotional support for teachers
/// Does NOT show: therapist session notes, home-only parent data
class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _selectedTab = 0;
  final _observationController = TextEditingController();

  static const _tabs = ['Overview', 'Observations', 'Activities', 'Exercises'];

  final List<_ClassroomObservation> _observations = [
    _ClassroomObservation(
      date: 'Feb 28',
      student: 'Student A',
      note: 'Became upset during group activity. Needed sensory break.',
    ),
    _ClassroomObservation(
      date: 'Feb 26',
      student: 'Student B',
      note: 'Showed great emotion recognition during \"Feelings Circle\" time.',
    ),
  ];

  @override
  void dispose() {
    _observationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.currentUser?.fullName ?? 'Teacher';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      appBar: _buildAppBar(context, userName),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildOverviewTab(context),
                _buildObservationsTab(context),
                _buildActivitiesTab(context),
                _buildExercisesTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, String userName) {
    return AppBar(
      backgroundColor: const Color(0xFF5C6BC0),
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
            'Teacher Dashboard',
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
      color: const Color(0xFF5C6BC0),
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
                      color: selected ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Text(
                  _tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white60,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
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

  Widget _buildOverviewTab(BuildContext context) {
    // Anonymized classroom emotion data
    final classroomData = {
      'Calm': 12,
      'Happy': 8,
      'Anxious': 5,
      'Frustrated': 3,
      'Withdrawn': 2,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Classroom stats
          FadeInDown(
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: '🏫',
                    label: 'Students',
                    value: '24',
                    color: const Color(0xFF5C6BC0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: '😊',
                    label: 'Calm Today',
                    value: '75%',
                    color: const Color(0xFF43A047),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: '⚠️',
                    label: 'Need Help',
                    value: '3',
                    color: const Color(0xFFE53935),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Anonymized Emotional Overview
          FadeInLeft(
            delay: const Duration(milliseconds: 100),
            child: _sectionHeader('📊 Classroom Emotional Overview'),
          ),
          const SizedBox(height: 4),
          const Text(
            'Anonymized data — individual identities are protected',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          FadeInLeft(
            delay: const Duration(milliseconds: 150),
            child: _buildClassroomOverviewCard(classroomData),
          ),
          const SizedBox(height: 24),

          // Quick Actions
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('⚡ Quick Actions'),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: _buildActionButton(
              context,
              icon: Icons.analytics,
              title: 'Full Analytics',
              subtitle: 'Classroom emotion trends',
              color: const Color(0xFF5C6BC0),
              route: '/analytics',
            ),
          ),
          const SizedBox(height: 10),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _buildActionButton(
              context,
              icon: Icons.book,
              title: 'Behavior Guide',
              subtitle: 'Understanding classroom behaviors',
              color: const Color(0xFFFF9800),
              route: '/behavior-guide',
            ),
          ),
          const SizedBox(height: 10),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: _buildActionButton(
              context,
              icon: Icons.chat,
              title: 'Educational Chat',
              subtitle: 'Get teaching strategies',
              color: const Color(0xFF00BCD4),
              route: '/chatbot',
            ),
          ),
          const SizedBox(height: 24),

          // Classroom Warning Signs
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _sectionHeader('🚨 Classroom Warning Signs'),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 450),
            child: _buildWarningSignsCard(),
          ),
        ],
      ),
    );
  }

  // ─── OBSERVATIONS TAB ──────────────────────────────────────────────────────

  Widget _buildObservationsTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📝 Add Classroom Observation')),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: _buildAddObservationCard(context),
          ),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('📋 Recent Observations'),
          ),
          const SizedBox(height: 12),
          ..._observations.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildObservationCard(e.value),
              )),
        ],
      ),
    );
  }

  // ─── ACTIVITIES TAB ────────────────────────────────────────────────────────

  Widget _buildActivitiesTab(BuildContext context) {
    final activities = [
      _Activity(
          emoji: '🫁',
          title: 'Group Breathing Break',
          desc: 'Lead the class in a 2-minute breathing exercise',
          trigger: 'Anxious',
          duration: '2 min'),
      _Activity(
          emoji: '🎵',
          title: 'Calm Music Moment',
          desc: 'Play soft background music to settle the class',
          trigger: 'Frustrated',
          duration: '5 min'),
      _Activity(
          emoji: '🤸',
          title: 'Stretch & Reset',
          desc: 'Short movement break to release tension',
          trigger: 'Restless',
          duration: '3 min'),
      _Activity(
          emoji: '🧩',
          title: 'Emotion Check-In',
          desc: 'Quick round where students share their emotion with a card',
          trigger: 'Morning',
          duration: '5 min'),
      _Activity(
          emoji: '🌟',
          title: 'Praise & Celebrate',
          desc: 'Recognize positive behaviors publicly',
          trigger: 'Happy',
          duration: '2 min'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('🎯 Emotion-Based Activities')),
          const SizedBox(height: 4),
          const Text(
            'Trigger-based activities you can use during class',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ...activities.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildActivityCard(e.value),
              )),
        ],
      ),
    );
  }

  // ─── EXERCISES TAB ─────────────────────────────────────────────────────────

  Widget _buildExercisesTab(BuildContext context) {
    final exercises = [
      _ClassExercise(
          emoji: '🃏',
          title: 'Feelings Flashcards',
          desc: 'Matching emotion names to faces',
          level: 'All levels'),
      _ClassExercise(
          emoji: '🎭',
          title: 'Emotion Charades',
          desc: 'Act out an emotion for classmates to guess',
          level: 'Group'),
      _ClassExercise(
          emoji: '🌤️',
          title: 'Weather Report',
          desc: '"How is your inner weather today?" — morning check-in',
          level: 'Daily'),
      _ClassExercise(
          emoji: '📓',
          title: 'Emotion Journal',
          desc: 'Write or draw how you felt today',
          level: 'Individual'),
      _ClassExercise(
          emoji: '🤝',
          title: 'Kindness Circle',
          desc: 'Share one kind thing they noticed today',
          level: 'Group'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📚 Classroom Exercises')),
          const SizedBox(height: 4),
          const Text(
            'Assign these exercises for the class — no private data shared',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ...exercises.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildExerciseCard(e.value),
              )),
          const SizedBox(height: 24),
          FadeInUp(
            child: _buildClassroomStrategiesCard(),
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
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildClassroomOverviewCard(Map<String, int> data) {
    final total = data.values.fold(0, (a, b) => a + b);
    const colors = {
      'Calm': Color(0xFF43A047),
      'Happy': Color(0xFFFFC107),
      'Anxious': Color(0xFFFF9800),
      'Frustrated': Color(0xFFE53935),
      'Withdrawn': Color(0xFF78909C),
    };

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
        children: data.entries.map((entry) {
          final color = colors[entry.key] ?? const Color(0xFF78909C);
          final pct = total > 0 ? entry.value / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 90,
                  child: Text(
                    entry.key,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontSize: 13),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: pct,
                      minHeight: 10,
                      backgroundColor: color.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${entry.value}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 13),
                ),
              ],
            ),
          );
        }).toList(),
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 13, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningSignsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE91E63).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE91E63), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber, color: Color(0xFFE91E63)),
              SizedBox(width: 8),
              Text(
                'Signs to Watch For in Class',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE91E63),
                    fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...[
            'Covers ears during loud noises',
            'Avoids group activities consistently',
            'Meltdowns during unexpected changes',
            'Repetitive movements (stimming)',
            'Difficulty following multi-step directions',
            'Overwhelming reaction to busy spaces',
          ].map((sign) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.circle,
                        size: 7, color: Color(0xFFE91E63)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(sign,
                            style: const TextStyle(fontSize: 13))),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildAddObservationCard(BuildContext context) {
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
          TextField(
            controller: _observationController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText:
                  'Describe what you observed (anonymized)...',
              hintStyle:
                  const TextStyle(color: Colors.grey, fontSize: 14),
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final text = _observationController.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    _observations.insert(
                      0,
                      _ClassroomObservation(
                        date: 'Today',
                        student: 'Classroom',
                        note: text,
                      ),
                    );
                    _observationController.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Observation saved'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.save),
              label: const Text('Save Observation'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C6BC0),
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

  Widget _buildObservationCard(_ClassroomObservation obs) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF5C6BC0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.article_outlined,
                color: Color(0xFF5C6BC0), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      obs.student,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const Spacer(),
                    Text(
                      obs.date,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  obs.note,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF444444)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(_Activity activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF5C6BC0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(activity.emoji,
                  style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(activity.title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5C6BC0).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        activity.duration,
                        style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF5C6BC0),
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(activity.desc,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Trigger: ${activity.trigger}',
                    style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFE65100),
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(_ClassExercise ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF5C6BC0).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
                child:
                    Text(ex.emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(ex.desc,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF43A047).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              ex.level,
              style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF2E7D32),
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassroomStrategiesCard() {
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
          const Text(
            '🏫 Classroom Best Practices',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: Color(0xFF1A1A2E)),
          ),
          const SizedBox(height: 12),
          ...[
            ('📋', 'Visual schedules reduce anxiety'),
            ('🔇', 'Quiet zones for overwhelm'),
            ('⏰', 'Advance warning for transitions'),
            ('👏', 'Positive reinforcement'),
            ('🎯', 'Clear, simple instructions'),
            ('🎨', 'Sensory breaks throughout the day'),
          ].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text(item.$1,
                        style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.$2,
                          style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ─── Data Classes ──────────────────────────────────────────────────────────────

class _ClassroomObservation {
  final String date;
  final String student;
  final String note;
  const _ClassroomObservation({
    required this.date,
    required this.student,
    required this.note,
  });
}

class _Activity {
  final String emoji;
  final String title;
  final String desc;
  final String trigger;
  final String duration;
  const _Activity({
    required this.emoji,
    required this.title,
    required this.desc,
    required this.trigger,
    required this.duration,
  });
}

class _ClassExercise {
  final String emoji;
  final String title;
  final String desc;
  final String level;
  const _ClassExercise({
    required this.emoji,
    required this.title,
    required this.desc,
    required this.level,
  });
}
