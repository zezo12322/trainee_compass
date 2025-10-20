import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../dashboard/dashboard_screen.dart';
import '../../models/habit_model.dart';
import '../../models/user_model.dart';
import '../../services/database_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _habitNameController = TextEditingController();
  final _motivationController = TextEditingController();
  final _dbService = DatabaseService();

  int _currentPage = 0;
  bool _isLoading = false;
  String _selectedIcon = '📚';
  Color _selectedColor = const Color(0xFF6C63FF);

  final List<String> _iconOptions = [
    '📚',
    '💪',
    '🧘',
    '🏃',
    '✍️',
    '🎨',
    '🎵',
    '🌱',
    '💼',
    '🍎',
  ];

  final List<Color> _colorOptions = [
    const Color(0xFF6C63FF),
    const Color(0xFFFF6B9D),
    const Color(0xFF00D9A5),
    const Color(0xFFFFB800),
    const Color(0xFF00B4D8),
    const Color(0xFF9B59B6),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _habitNameController.dispose();
    _motivationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    // التحقق من البيانات
    if (_habitNameController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'الرجاء إدخال اسم العادة');
      return;
    }

    if (_motivationController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: 'الرجاء إدخال دافعك (لماذا)');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'المستخدم غير موجود';

      // إنشاء العادة الأولى
      final habit = Habit(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _habitNameController.text.trim(),
        motivation: _motivationController.text.trim(),
        createdAt: DateTime.now(),
        icon: _selectedIcon,
        color: '#${_selectedColor.value.toRadixString(16).substring(2)}',
        isActive: true,
      );

      // حفظ العادة
      await _dbService.addHabit(habit, user.uid);

      // تحديث ملف المستخدم
      var userProfile = _dbService.getUserProfile();
      if (userProfile == null) {
        userProfile = UserProfile(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
          hasCompletedOnboarding: true,
          currentHabitId: habit.id,
        );
      } else {
        userProfile = userProfile.copyWith(
          hasCompletedOnboarding: true,
          currentHabitId: habit.id,
        );
      }

      await _dbService.updateUserProfile(userProfile);

      if (!mounted) return;

      // الذهاب للشاشة الرئيسية
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );

      Fluttertoast.showToast(
        msg: 'رائع! لنبدأ رحلة بناء عادتك 🚀',
        toastLength: Toast.LENGTH_LONG,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'خطأ: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // مؤشر التقدم
            LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),

            // المحتوى
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomePage(),
                  _buildHabitNamePage(),
                  _buildMotivationPage(),
                  _buildCustomizationPage(),
                ],
              ),
            ),

            // الأزرار
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        child: const Text('السابق'),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: CustomButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              if (_currentPage == 3) {
                                _completeOnboarding();
                              } else {
                                _nextPage();
                              }
                            },
                      text: _currentPage == 3 ? 'ابدأ الآن!' : 'التالي',
                      isLoading: _isLoading,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // صفحة الترحيب
  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.rocket_launch_rounded,
              size: 70,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'مرحباً في بوصلة المتدرب! 🧭',
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(
            'أنا هنا لمساعدتك في بناء عادات إيجابية تدوم',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.psychology, color: Color(0xFF6C63FF)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'التركيز على عادة واحدة بعمق',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.favorite, color: Color(0xFFFF6B9D)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'فهم دافعك الحقيقي "لماذا"',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Color(0xFFFFB800),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'بناء سلسلة إنجازات قوية',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // صفحة اسم العادة
  Widget _buildHabitNamePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Center(child: Text('📝', style: const TextStyle(fontSize: 80))),
          const SizedBox(height: 40),
          Text(
            'ما هي العادة التي تريد بناءها؟',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'اختر عادة واحدة فقط للتركيز عليها',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          CustomTextField(
            controller: _habitNameController,
            label: 'اسم العادة',
            hint: 'مثال: القراءة، الرياضة، التأمل',
            prefixIcon: Icons.stars,
            maxLength: 30,
          ),
          const SizedBox(height: 30),
          Text(
            'أمثلة للإلهام:',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildSuggestionChip('القراءة 📚'),
              _buildSuggestionChip('الرياضة 💪'),
              _buildSuggestionChip('التأمل 🧘'),
              _buildSuggestionChip('الكتابة ✍️'),
              _buildSuggestionChip('تعلم لغة 🌍'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        _habitNameController.text = label.split(' ')[0];
      },
      backgroundColor: Colors.grey[100],
    );
  }

  // صفحة الدافع (أهم سؤال!)
  Widget _buildMotivationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Center(child: Text('🎯', style: const TextStyle(fontSize: 80))),
          const SizedBox(height: 40),
          Text(
            'لماذا تريد بناء هذه العادة؟',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber[200]!),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb, color: Color(0xFFFFB800)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'هذا السؤال هو الأهم! دافعك الحقيقي هو ما سيجعلك تستمر',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.amber[900]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          CustomTextField(
            controller: _motivationController,
            label: 'دافعي الحقيقي',
            hint: 'مثال: لأكون أكثر ثقافة في مجالي',
            prefixIcon: Icons.favorite,
            maxLines: 4,
            maxLength: 150,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700]),
                    const SizedBox(width: 8),
                    Text(
                      'أمثلة جيدة:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildExampleText('✓ لأكون أكثر صحة ونشاطاً'),
                _buildExampleText('✓ لأطور مهاراتي المهنية'),
                _buildExampleText('✓ لأكون قدوة لأطفالي'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(color: Colors.green[900])),
    );
  }

  // صفحة التخصيص
  Widget _buildCustomizationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            'اختر أيقونة ولون لعادتك',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          // معاينة
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _selectedColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _selectedColor, width: 2),
            ),
            child: Column(
              children: [
                Text(_selectedIcon, style: const TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  _habitNameController.text.isNotEmpty
                      ? _habitNameController.text
                      : 'اسم العادة',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _selectedColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // اختيار الأيقونة
          Text('اختر أيقونة', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _iconOptions.map((icon) {
              final isSelected = icon == _selectedIcon;
              return GestureDetector(
                onTap: () => setState(() => _selectedIcon = icon),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _selectedColor.withOpacity(0.2)
                        : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? _selectedColor : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(icon, style: const TextStyle(fontSize: 32)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 30),

          // اختيار اللون
          Text('اختر لون', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _colorOptions.map((color) {
              final isSelected = color == _selectedColor;
              return GestureDetector(
                onTap: () => setState(() => _selectedColor = color),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.black : Colors.white,
                      width: isSelected ? 3 : 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
