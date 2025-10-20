import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../auth/login_screen.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _dbService = DatabaseService();
  bool _isLoading = false;

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'خطأ: ${e.toString()}',
        backgroundColor: Colors.red,
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _syncWithFirebase() async {
    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw 'المستخدم غير موجود';

      await _dbService.syncHabitsFromFirebase(user.uid);

      Fluttertoast.showToast(
        msg: 'تم المزامنة بنجاح ✓',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'خطأ في المزامنة: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Center(child: Text('خطأ: المستخدم غير موجود'));
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // AppBar مع صورة المستخدم
          SliverAppBar.large(
            floating: false,
            pinned: true,
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.7),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      backgroundImage: user.photoURL != null
                          ? NetworkImage(user.photoURL!)
                          : null,
                      child: user.photoURL == null
                          ? Text(
                              user.displayName?.substring(0, 1).toUpperCase() ??
                                  'M',
                              style: TextStyle(
                                fontSize: 40,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.displayName ?? 'متدرب',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.email ?? '',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // المحتوى
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // معلومات الحساب
                _buildSectionTitle('معلومات الحساب'),
                const SizedBox(height: 12),
                _buildInfoCard(user),
                const SizedBox(height: 24),

                // الإعدادات
                _buildSectionTitle('الإعدادات'),
                const SizedBox(height: 12),
                _buildSettingsCard(),
                const SizedBox(height: 24),

                // المزامنة والبيانات
                _buildSectionTitle('البيانات'),
                const SizedBox(height: 12),
                _buildDataCard(),
                const SizedBox(height: 24),

                // عن التطبيق
                _buildSectionTitle('عن التطبيق'),
                const SizedBox(height: 12),
                _buildAboutCard(),
                const SizedBox(height: 24),

                // زر تسجيل الخروج
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: _isLoading ? null : _handleLogout,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.logout),
                    label: const Text('تسجيل الخروج'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildInfoCard(User user) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _buildInfoTile(
            icon: Icons.person,
            title: 'الاسم',
            value: user.displayName ?? 'غير محدد',
          ),
          const Divider(height: 1),
          _buildInfoTile(
            icon: Icons.email,
            title: 'البريد الإلكتروني',
            value: user.email ?? '',
          ),
          const Divider(height: 1),
          _buildInfoTile(
            icon: Icons.verified_user,
            title: 'حالة التحقق',
            value: user.emailVerified ? 'تم التحقق ✓' : 'غير محقق',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title),
      subtitle: Text(value),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications, color: Color(0xFF6C63FF)),
            title: const Text('الإشعارات'),
            subtitle: const Text('إدارة إشعارات التذكير'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // فتح إعدادات الإشعارات
              _showNotificationSettings();
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.language, color: Color(0xFF6C63FF)),
            title: const Text('اللغة'),
            subtitle: const Text('العربية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // تغيير اللغة (قريباً)
              Fluttertoast.showToast(msg: 'قريباً');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.cloud_sync, color: Color(0xFF00D9A5)),
            title: const Text('مزامنة البيانات'),
            subtitle: const Text('مزامنة مع Firebase'),
            trailing: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_right),
            onTap: _isLoading ? null : _syncWithFirebase,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.download, color: Color(0xFF6C63FF)),
            title: const Text('تصدير البيانات'),
            subtitle: const Text('حفظ نسخة احتياطية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // تصدير البيانات (قريباً)
              Fluttertoast.showToast(msg: 'قريباً');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info, color: Color(0xFF6C63FF)),
            title: const Text('عن التطبيق'),
            subtitle: const Text('الإصدار 1.0.0'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'بوصلة المتدرب',
                applicationVersion: '1.0.0',
                applicationIcon: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.rocket_launch,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                children: [
                  const Text(
                    'تطبيق لبناء العادات الإيجابية والمهارات الحياتية',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.help, color: Color(0xFFFF6B9D)),
            title: const Text('المساعدة والدعم'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Fluttertoast.showToast(msg: 'قريباً');
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: Color(0xFFFFB800)),
            title: const Text('سياسة الخصوصية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Fluttertoast.showToast(msg: 'قريباً');
            },
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إعدادات الإشعارات',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('إشعارات التذكير'),
                subtitle: const Text('تذكيرك بإنجاز عادتك اليومية'),
                value: true,
                onChanged: (value) {
                  // تغيير إعدادات الإشعارات
                },
              ),
              SwitchListTile(
                title: const Text('الإشعارات التحفيزية'),
                subtitle: const Text('رسائل تحفيزية أثناء اليوم'),
                value: true,
                onChanged: (value) {
                  // تغيير إعدادات الإشعارات
                },
              ),
              SwitchListTile(
                title: const Text('إشعارات التهنئة'),
                subtitle: const Text('عند الوصول لإنجازات جديدة'),
                value: true,
                onChanged: (value) {
                  // تغيير إعدادات الإشعارات
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('حفظ'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
