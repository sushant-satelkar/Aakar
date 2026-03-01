import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

/// 🩺 Therapist Dashboard — Professional session and client management
class TherapistDashboard extends StatefulWidget {
  const TherapistDashboard({super.key});

  @override
  State<TherapistDashboard> createState() => _TherapistDashboardState();
}

class _TherapistDashboardState extends State<TherapistDashboard> {
  int _selectedTab = 0;
  final _noteController = TextEditingController();

  static const _tabs = ['Clients', 'Notes', 'Analysis', 'Reports'];

  final List<_ClientEntry> _clients = [
    _ClientEntry(
        name: 'Client A',
        age: 8,
        emoji: '👦',
        lastSession: 'Feb 28',
        mood: 'Improving',
        moodColor: Color(0xFF43A047)),
    _ClientEntry(
        name: 'Client B',
        age: 6,
        emoji: '👧',
        lastSession: 'Feb 25',
        mood: 'Stable',
        moodColor: Color(0xFF1E88E5)),
    _ClientEntry(
        name: 'Client C',
        age: 10,
        emoji: '👦',
        lastSession: 'Feb 20',
        mood: 'Needs Review',
        moodColor: Color(0xFFE53935)),
  ];

  final List<_SessionNote> _notes = [
    _SessionNote(
      date: 'Feb 28',
      client: 'Client A',
      session: 'Session 12',
      note:
          'Child showed improved eye contact. Responded well to breathing techniques. Recommend continuing.',
    ),
    _SessionNote(
      date: 'Feb 25',
      client: 'Client B',
      session: 'Session 8',
      note:
          'Good session. Emotion recognition improving. Introduced \"How Big Is My Problem\" scale.',
    ),
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.currentUser?.fullName ?? 'Therapist';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FF),
      appBar: _buildAppBar(context, userName),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                _buildClientsTab(context),
                _buildNotesTab(context),
                _buildAnalysisTab(),
                _buildReportsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, String userName) {
    return AppBar(
      backgroundColor: const Color(0xFF43C6AC),
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF43C6AC), Color(0xFF191654)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dr. ${userName.split(' ').first} 👋',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const Text(
            'Therapist Dashboard',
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF43C6AC), Color(0xFF191654)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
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
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

  // ─── CLIENTS TAB ───────────────────────────────────────────────────────────

  Widget _buildClientsTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary stats
          FadeInDown(
            child: Row(
              children: [
                Expanded(
                    child: _buildStatCard('👥', 'Clients',
                        '${_clients.length}', const Color(0xFF43C6AC))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatCard('📅', 'Sessions this week', '5',
                        const Color(0xFF7C4DFF))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildStatCard(
                        '📈', 'Improving', '2', const Color(0xFF43A047))),
              ],
            ),
          ),
          const SizedBox(height: 24),

          FadeInLeft(
            delay: const Duration(milliseconds: 100),
            child: _sectionHeader('👥 Client Overview'),
          ),
          const SizedBox(height: 12),
          ..._clients.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildClientCard(context, e.value),
              )),
          const SizedBox(height: 24),

          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _sectionHeader('📞 Quick Actions'),
          ),
          const SizedBox(height: 12),
          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: _buildActionButton(
              context,
              icon: Icons.analytics,
              title: 'Emotion Analytics',
              subtitle: 'Full emotion trend data',
              color: const Color(0xFF43C6AC),
              route: '/analytics',
            ),
          ),
          const SizedBox(height: 10),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _buildActionButton(
              context,
              icon: Icons.book,
              title: 'Behavior Guide',
              subtitle: 'Reference for autism behaviors',
              color: const Color(0xFF7C4DFF),
              route: '/behavior-guide',
            ),
          ),
          const SizedBox(height: 10),
          FadeInUp(
            delay: const Duration(milliseconds: 450),
            child: _buildActionButton(
              context,
              icon: Icons.chat,
              title: 'AI Support Chat',
              subtitle: 'Evidence-based suggestions',
              color: const Color(0xFF00BCD4),
              route: '/chatbot',
            ),
          ),
        ],
      ),
    );
  }

  // ─── NOTES TAB ─────────────────────────────────────────────────────────────

  Widget _buildNotesTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📝 Add Session Note')),
          const SizedBox(height: 12),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: _buildAddNoteCard(context),
          ),
          const SizedBox(height: 24),
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('📋 Session Notes'),
          ),
          const SizedBox(height: 12),
          ..._notes.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildSessionNoteCard(e.value),
              )),
        ],
      ),
    );
  }

  // ─── ANALYSIS TAB ──────────────────────────────────────────────────────────

  Widget _buildAnalysisTab() {
    final emotionDistribution = {
      'Happy': 35,
      'Neutral': 25,
      'Anxious': 20,
      'Sad': 12,
      'Angry': 8,
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📊 Emotional Trend Analysis')),
          const SizedBox(height: 4),
          const Text(
            'Aggregate data across all sessions',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: _buildEmotionChart(emotionDistribution),
          ),
          const SizedBox(height: 24),
          FadeInLeft(
            delay: const Duration(milliseconds: 200),
            child: _sectionHeader('🔍 Key Insights'),
          ),
          const SizedBox(height: 12),
          FadeInLeft(
            delay: const Duration(milliseconds: 250),
            child: _buildInsightsCard(),
          ),
        ],
      ),
    );
  }

  // ─── REPORTS TAB ───────────────────────────────────────────────────────────

  Widget _buildReportsTab() {
    final reports = [
      _Report(
          title: 'Monthly Progress Report',
          client: 'Client A',
          date: 'Feb 2026',
          icon: Icons.summarize),
      _Report(
          title: 'Emotion Development Summary',
          client: 'Client B',
          date: 'Feb 2026',
          icon: Icons.bar_chart),
      _Report(
          title: 'Session Log',
          client: 'Client C',
          date: 'Feb 2026',
          icon: Icons.history),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(child: _sectionHeader('📁 Therapeutic Reports')),
          const SizedBox(height: 12),
          ...reports.asMap().entries.map((e) => FadeInLeft(
                delay: Duration(milliseconds: e.key * 80),
                child: _buildReportCard(e.value),
              )),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _buildTherapyFrameworkCard(),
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

  Widget _buildStatCard(
      String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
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
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color),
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

  Widget _buildClientCard(BuildContext context, _ClientEntry client) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF43C6AC).withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(client.emoji,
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
                    Text(
                      client.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: client.moodColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        client.mood,
                        style: TextStyle(
                          fontSize: 11,
                          color: client.moodColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Age: ${client.age}  •  Last Session: ${client.lastSession}',
                  style: const TextStyle(
                      fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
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
                      style:
                          const TextStyle(fontSize: 12, color: Colors.grey)),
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

  Widget _buildAddNoteCard(BuildContext context) {
    String _selectedClient = _clients.first.name;
    return StatefulBuilder(builder: (context, setInner) {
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
            const Text('Select Client:',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Colors.grey)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedClient,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              items: _clients
                  .map((c) => DropdownMenuItem(
                      value: c.name, child: Text(c.name)))
                  .toList(),
              onChanged: (v) => setInner(() => _selectedClient = v!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Write session note...',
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
                  final text = _noteController.text.trim();
                  if (text.isNotEmpty) {
                    setState(() {
                      _notes.insert(
                        0,
                        _SessionNote(
                          date: 'Today',
                          client: _selectedClient,
                          session:
                              'Session ${_notes.length + 1}',
                          note: text,
                        ),
                      );
                      _noteController.clear();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Note saved'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Save Note'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF43C6AC),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSessionNoteCard(_SessionNote note) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF43C6AC).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  note.session,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00897B)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                note.client,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const Spacer(),
              Text(
                note.date,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            note.note,
            style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmotionChart(Map<String, int> data) {
    const colors = {
      'Happy': Color(0xFFFFC107),
      'Neutral': Color(0xFF78909C),
      'Anxious': Color(0xFFFF9800),
      'Sad': Color(0xFF42A5F5),
      'Angry': Color(0xFFEF5350),
    };
    final total = data.values.fold(0, (a, b) => a + b);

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: color),
                    ),
                    const Spacer(),
                    Text(
                      '${entry.value}%',
                      style: TextStyle(
                          fontSize: 12,
                          color: color,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 10,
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

  Widget _buildInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFF43C6AC).withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...[
            '😊 Positive emotions represent 60% of recorded sessions',
            '📈 Client A shows consistent improvement over 4 weeks',
            '⚠️ Client C has increased anxiety — consider session adjustment',
            '🎯 Breathing techniques appear most effective across all clients',
            '📅 Thursday sessions yield best mood outcomes on average',
          ].map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(insight,
                          style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildReportCard(_Report report) {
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
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF43C6AC).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(report.icon,
                color: const Color(0xFF43C6AC), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(
                  '${report.client}  •  ${report.date}',
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon:
                const Icon(Icons.download, color: Color(0xFF43C6AC)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildTherapyFrameworkCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF43C6AC), Color(0xFF191654)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🩺 Therapy Framework',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16),
          ),
          const SizedBox(height: 12),
          ...[
            'ABA-informed emotion recognition',
            'Social stories for emotion vocabulary',
            'CBT techniques for older clients',
            'Parent collaboration and guidance',
            'Regular progress reviews with school',
          ].map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13)),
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

class _ClientEntry {
  final String name;
  final int age;
  final String emoji;
  final String lastSession;
  final String mood;
  final Color moodColor;

  const _ClientEntry({
    required this.name,
    required this.age,
    required this.emoji,
    required this.lastSession,
    required this.mood,
    required this.moodColor,
  });
}

class _SessionNote {
  final String date;
  final String client;
  final String session;
  final String note;

  const _SessionNote({
    required this.date,
    required this.client,
    required this.session,
    required this.note,
  });
}

class _Report {
  final String title;
  final String client;
  final String date;
  final IconData icon;

  const _Report({
    required this.title,
    required this.client,
    required this.date,
    required this.icon,
  });
}
