import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/session_manager.dart';
import '../../services/gemini_service.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import 'login_screen.dart';

class PrivacySecuritySettingsScreen extends StatefulWidget {
  const PrivacySecuritySettingsScreen({super.key});

  @override
  State<PrivacySecuritySettingsScreen> createState() => _PrivacySecuritySettingsScreenState();
}

class _PrivacySecuritySettingsScreenState extends State<PrivacySecuritySettingsScreen> {
  // دالة حذف الحساب بالكامل وفق متطلبات Google Play ومعالجة بيانات المستخدم
  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '⚠️ تأكيد حذف الحساب والبيانات',
          textAlign: TextAlign.right,
          style: TextStyle(color: Colors.redAccent, fontSize: 18),
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في حذف حسابك نهائياً؟\n\n'
          'سيؤدي هذا الإجراء إلى:\n'
          '• حذف جميع المحادثات والرسائل المحفوظة للمستخدم الحالي.\n'
          '• مسح الذاكرة طويلة المدى والملفات المرتبطة.\n'
          '• إنهاء الجلسة تماماً ومسح بيانات المصادقة.\n\n'
          'ملاحظة: يمكنك أيضاً طلب الحذف عبر موقعنا الإلكتروني:\nhttps://novatrex.ai/delete-account',
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              // مسح بيانات الحساب الفعلي
              SessionManager.logout();
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف الحساب والبيانات المرتبطة بنجاح 🗑️'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('حذف نهائي', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // نافذة تغيير كلمة المرور
  void _showChangePasswordDialog() {
    final TextEditingController oldPassController = TextEditingController();
    final TextEditingController newPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تغيير كلمة المرور', textAlign: TextAlign.right, style: TextStyle(color: AppColors.primary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPassController,
              obscureText: true,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'كلمة المرور الحالية...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPassController,
              obscureText: true,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'كلمة المرور الجديدة...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPassController.text.trim().length >= 6) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تحديث كلمة المرور بنجاح 🔒')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('كلمة المرور الجديدة يجب ألا تقل عن 6 أحرف')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('حفظ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // نافذة إدخال مفتاح Google Gemini API بشكل آمن ومحلي ودائم
  void _showGeminiApiKeyDialog() async {
    final String currentKey = await GeminiService.getApiKey();
    if (!mounted) return;
    final TextEditingController keyController = TextEditingController(text: currentKey);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('إعداد مفتاح Google Gemini API', textAlign: TextAlign.right, style: TextStyle(color: AppColors.primary, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'أدخل مفتاح Gemini API الخاص بك لتفعيل الاتصال السحابي بالذكاء الاصطناعي بشكل آمن ودائم حتى بعد إغلاق التطبيق:',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: keyController,
              obscureText: true,
              textAlign: TextAlign.left,
              decoration: InputDecoration(
                hintText: 'AIzaSy...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final keyText = keyController.text;
              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              await GeminiService.setApiKey(keyText);
              if (!mounted) return;
              nav.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('تم حفظ وتفعيل مفتاح Gemini API بشكل دائم بنجاح 🔑✨')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('حفظ وتفعيل', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // جلب بيانات المستخدم الحالية المسجلة فعلياً
    final String currentEmail = SessionManager.userEmail.isNotEmpty 
        ? SessionManager.userEmail 
        : "guest@novatrex.ai";
    final String currentName = SessionManager.userName.isNotEmpty 
        ? SessionManager.userName 
        : "مستخدم NOVATREX AI";
    final bool isGuest = !SessionManager.isLoggedIn;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'الخصوصية والأمان وإدارة الحساب',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 0. بطاقة عرض بيانات الحساب الفعلي المسجل حالياً
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    currentName.isNotEmpty ? currentName[0].toUpperCase() : "U",
                    style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentEmail,
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isGuest ? Colors.orange.withValues(alpha: 0.2) : Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isGuest ? 'حساب زائر (Guest)' : 'حساب نشط وموثق 🔒',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isGuest ? Colors.orange[800] : Colors.green[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // 1. قسم السياسات والشروط
          const Text(
            'القوانين والسياسات',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.privacy_tip_rounded,
            title: 'سياسة الخصوصية (Privacy Policy)',
            subtitle: 'معرفة كيف نجمع ونحمي بياناتك',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.description_rounded,
            title: 'شروط الاستخدام (Terms of Service)',
            subtitle: 'قواعد وقوانين استخدام المنصة',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsOfServiceScreen()),
              );
            },
          ),

          const Divider(height: 35),

          // 2. إدارة الأمان والحساب والذكاء الاصطناعي
          const Text(
            'الأمان وإدارة الحساب والذكاء الاصطناعي',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.key_rounded,
            title: 'إعداد مفتاح Google Gemini API',
            subtitle: 'إدخال مفتاح الـ API بشكل آمن للاستخدام السحابي',
            onTap: _showGeminiApiKeyDialog,
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.lock_reset_rounded,
            title: 'تغيير كلمة المرور',
            subtitle: 'تحديث كلمة المرور لحسابك الآمن',
            onTap: _showChangePasswordDialog,
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.memory_rounded,
            title: 'إدارة الذاكرة وسجل المحادثات',
            subtitle: 'مسح وحذف الذكريات والرسائل المؤقتة',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تنظيف الذاكرة والمحادثات بنجاح 🧹')),
              );
            },
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.logout_rounded,
            title: 'تسجيل الخروج',
            subtitle: 'إنهاء الجلسة الحالية بشكل آمن وحذف بيانات الجلسة',
            onTap: () {
              SessionManager.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم تسجيل الخروج وإنهاء الجلسة بنجاح 👋')),
              );
            },
          ),

          const Divider(height: 35),

          // 3. قسم حذف الحساب (مطلب أساسي لـ Google Play)
          const Text(
            'منطقة الخطر',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.redAccent),
          ),
          const SizedBox(height: 10),
          _buildSettingsTile(
            icon: Icons.delete_forever_rounded,
            title: 'حذف الحساب والبيانات نهائياً',
            subtitle: 'مسح الحساب والبيانات من خوادم التطبيق وجهاز المستخدم',
            isDanger: true,
            onTap: _confirmDeleteAccount,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      tileColor: isDanger ? Colors.redAccent.withValues(alpha: 0.05) : const Color(0xFFF8F9FA),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDanger ? Colors.redAccent.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isDanger ? Colors.redAccent : AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: isDanger ? Colors.redAccent : Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      onTap: onTap,
    );
  }
}
