import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../widgets/logo_widget.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import '../../core/session_manager.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _showGoogleAccountPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.network(
                    'https://upload.wikimedia.org/wikipedia/commons/5/53/Google_%22G%22_Logo.svg',
                    height: 24,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.account_circle, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'اختيار حساب Google',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Text('U', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                title: const Text('المستخدم الحالي', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('user@gmail.com'),
                onTap: () {
                  Navigator.pop(context);
                  _completeGoogleSignIn(context, 'user@gmail.com');
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                title: const Text('استخدام حساب آخر'),
                onTap: () {
                  Navigator.pop(context);
                  _completeGoogleSignIn(context, 'new.user@gmail.com');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _completeGoogleSignIn(BuildContext context, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await SessionManager.login(email: email, name: "حساب Google");

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Row(
          children: [
            const Icon(Icons.mark_email_read_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تم تسجيل الدخول بنجاح! تم إرسال رسالة الترحيب إلى $email ✉️',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const ChatScreen(isGuest: false),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // اللوجو (التاج)
              const LogoWidget(),
              const SizedBox(height: 30),

              // العنوان الرئيسي
              const Text(
                'مرحبًا بك في',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'NOVATREX AI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              // الوصف الفرعي
              Text(
                'أحضر ملفاتك وأفكارك وسؤالك الكبير التالي. سجّل الدخول للاستمتاع بالتجربة الكاملة.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),

              const Spacer(flex: 3),

              // الشروط وإخلاء المسؤولية مع روابط تفاعلية
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(fontSize: 11, height: 1.5, color: Colors.grey[500]),
                  children: [
                    const TextSpan(text: 'قد يرتكب NOVATREX AI أخطاء، لذا تحقق من أي معلومات مهمة. قد تُراجع الدردشات وتُستخدم من أجل تحسين نماذج الذكاء الاصطناعي لدينا. بمتابعتك، فإنك توافق على '),
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const TermsOfServiceScreen()),
                          );
                        },
                        child: const Text(
                          'الشروط',
                          style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    const TextSpan(text: ' وتؤكد أنك قرأت '),
                    WidgetSpan(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
                          );
                        },
                        child: const Text(
                          'سياسة الخصوصية',
                          style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 1. زر المتابعة باستخدام Google
              ElevatedButton(
                onPressed: () => _showGoogleAccountPicker(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'G',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'المتابعة باستخدام Google',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 2. زر سجّل الدخول أو أنشئ حسابًا
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.8),
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'سجّل الدخول أو أنشئ حسابًا',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 3. زر تخطي
              TextButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChatScreen(isGuest: true),
                    ),
                    (route) => false,
                  );
                },
                child: const Text(
                  'تخطي',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
