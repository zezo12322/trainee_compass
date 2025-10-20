import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:confetti/confetti.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:vibration/vibration.dart';
import '../stats/stats_screen.dart';
import '../profile/profile_screen.dart';
import '../../models/habit_model.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _dbService = DatabaseService();
  final _confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  int _currentIndex = 0;
  bool _isCompletingHabit = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _markHabitCompleted(Habit habit) async {
    if (habit.isCompletedToday()) {
      Fluttertoast.showToast(
        msg: 'رائع! أنت أنجزت عادتك اليوم بالفعل 🎉',
        backgroundColor: Colors.green,
      );
      return;
    }

    setState(() => _isCompletingHabit = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'المستخدم غير موجود';

      // Haptic feedback
      Vibration.vibrate(duration: 100);

      // تحديث العادة
      await _dbService.markHabitCompleted(habit.id, user.uid);

      // Confetti!
      _confettiController.play();

      // إشعار تهنئة
      if (habit.currentStreak + 1 % 7 == 0) {
        await NotificationService.sendCongratulationsNotification(
          habitName: habit.name,
          newStreak: habit.currentStreak + 1,
        );
      }

      Fluttertoast.showToast(
        msg: habit.currentStreak + 1 == 1
            ? 'رائع! يوم واحد يصنع فرقاً 🌟'
            : 'مذهل! ${habit.currentStreak + 1} أيام متتالية 🔥',
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: const Color(0xFF00D9A5),
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'خطأ: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isCompletingHabit = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboardPage(),
          const StatsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'الإحصائيات',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'الملف الشخصي',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardPage() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('خطأ: المستخدم غير موجود'));
    }

    return ValueListenableBuilder<Box<Habit>>(
      valueListenable: Hive.box<Habit>('habits').listenable(),
      builder: (context, box, _) {
        final habits = box.values.where((h) => h.isActive).toList();

        if (habits.isEmpty) {
          return _buildEmptyState();
        }

        final currentHabit = habits.first; // نركز على عادة واحدة

        return Stack(
          children: [
            // المحتوى الرئيسي
            CustomScrollView(
              slivers: [
                // AppBar
                SliverAppBar.large(
                  floating: true,
                  snap: true,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مرحباً ${user.displayName ?? 'متدرب'} 👋',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        _getGreeting(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () {
                        // فتح إعدادات الإشعارات
                      },
                    ),
                  ],
                ),

                // المحتوى
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // بطاقة العادة الرئيسية
                      _buildHabitCard(currentHabit),
                      const SizedBox(height: 24),

                      // زر الإنجاز
                      _buildCompleteButton(currentHabit),
                      const SizedBox(height: 24),

                      // الدافع
                      _buildMotivationCard(currentHabit),
                      const SizedBox(height: 24),

                      // الإحصائيات السريعة
                      _buildQuickStats(currentHabit),
                    ]),
                  ),
                ),
              ],
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirection: 3.14 / 2,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                maxBlastForce: 20,
                minBlastForce: 5,
                gravity: 0.3,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHabitCard(Habit habit) {
    final color = _parseColor(habit.color ?? '#6C63FF');
    final isCompletedToday = habit.isCompletedToday();

    return Card(
      elevation: isCompletedToday ? 2 : 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // الأيقونة
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  habit.icon ?? '📚',
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // اسم العادة
            Text(
              habit.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // السلسلة
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStreakBadge('السلسلة الحالية', habit.currentStreak, '🔥'),
                Container(width: 1, height: 40, color: Colors.white38),
                _buildStreakBadge('أطول سلسلة', habit.longestStreak, '🏆'),
              ],
            ),

            if (isCompletedToday) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'أنجزت اليوم!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStreakBadge(String label, int value, String emoji) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompleteButton(Habit habit) {
    final isCompleted = habit.isCompletedToday();

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isCompleted ? 1.0 : _pulseAnimation.value,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              gradient: isCompleted
                  ? LinearGradient(
                      colors: [Colors.grey[300]!, Colors.grey[400]!],
                    )
                  : const LinearGradient(
                      colors: [Color(0xFF00D9A5), Color(0xFF00B895)],
                    ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: isCompleted
                  ? []
                  : [
                      BoxShadow(
                        color: const Color(0xFF00D9A5).withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isCompleted || _isCompletingHabit
                    ? null
                    : () => _markHabitCompleted(habit),
                borderRadius: BorderRadius.circular(20),
                child: Center(
                  child: _isCompletingHabit
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              isCompleted ? 'تم الإنجاز اليوم!' : 'أنجزت اليوم',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMotivationCard(Habit habit) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'دافعك',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              habit.motivation,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(Habit habit) {
    final totalDays = habit.completionDates.length;
    final daysThisWeek = habit.completionDates.where((date) {
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      return date.isAfter(weekAgo);
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إحصائيات سريعة',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'إجمالي الأيام',
                '$totalDays',
                Icons.calendar_today,
                const Color(0xFF6C63FF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'هذا الأسبوع',
                '$daysThisWeek',
                Icons.calendar_view_week,
                const Color(0xFFFF6B9D),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rocket_launch_outlined,
              size: 100,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            Text(
              'ابدأ رحلتك',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'لم تقم بإنشاء أي عادة بعد',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'مساء الخير';
    return 'مساء الخير';
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF6C63FF);
    }
  }
}
