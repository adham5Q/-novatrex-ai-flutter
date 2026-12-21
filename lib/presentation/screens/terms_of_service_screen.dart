import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({super.key});

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
  bool _isEnglish = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _isEnglish ? 'Terms of Service' : 'شروط الاستخدام',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _isEnglish = !_isEnglish;
              });
            },
            child: Text(
              _isEnglish ? 'العربية' : 'English',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Directionality(
          textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEnglish ? 'NOVATREX AI - Terms of Service' : 'شروط الاستخدام - منصة NOVATREX AI',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                _isEnglish ? 'Last Updated: February 2025' : 'آخر تحديث: فبراير 2025',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const Divider(height: 30),

              _buildSection(
                _isEnglish ? '1. Acceptance of Terms' : '1. قبول الشروط',
                _isEnglish
                    ? 'By accessing or using the NOVATREX AI mobile application, you agree to be bound by these Terms of Service. If you do not agree, please do not use the application.'
                    : 'باستخدامك لتطبيق NOVATREX AI، فإنك توافق على الالتزام بشروط الاستخدام هذه. إذا كنت لا توافق على أي بند، يرجى عدم استخدام التطبيق.',
              ),

              _buildSection(
                _isEnglish ? '2. User Accounts & Security' : '2. حسابات المستخدمين والأمان',
                _isEnglish
                    ? 'You are responsible for maintaining the confidentiality of your account credentials. You agree to notify us immediately of any unauthorized use of your account.'
                    : 'أنت مسؤول عن الحفاظ على سرية بيانات حسابك وكلمة المرور. وتتعهد بإبلاغنا فوراً عن أي استخدام غير مصرح به لحسابك.',
              ),

              _buildSection(
                _isEnglish ? '3. Acceptable Use Policy' : '3. قواعد الاستخدام المقبول',
                _isEnglish
                    ? 'You agree not to use the app for illegal activities, generating harmful or abusive content, attempting to bypass security guardrails, or infringing upon intellectual property rights.'
                    : 'تتعهد بعدم استخدام التطبيق في أنشطة غير قانونية، توليد محتوى ضار أو مسيء، محاولة تجاوز مرشحات الأمان، أو انتهاك حقوق الملكية الفكرية.',
              ),

              _buildSection(
                _isEnglish ? '4. AI Output & Limitations' : '4. مخرجات الذكاء الاصطناعي والقيود',
                _isEnglish
                    ? 'AI-generated responses and analysis may contain errors or inaccuracies. Users are responsible for verifying critical information, especially in legal, medical, or financial contexts.'
                    : 'قد تحتوي الردود والتحليلات المولدة بالذكاء الاصطناعي على أخطاء أو معلومات غير دقيقة. يتحمل المستخدم مسؤولية التحقق من المعلومات الحرجة، خاصة في المجالات القانونية أو الطبية أو المالية.',
              ),

              _buildSection(
                _isEnglish ? '5. Account Suspension & Termination' : '5. تعليق وإنهاء الحسابات',
                _isEnglish
                    ? 'We reserve the right to suspend or terminate accounts that violate these Terms of Service or engage in prohibited or harmful behavior.'
                    : 'نحتفظ بالحق في تعليق أو إنهاء الحسابات التي تنتهك شروط الاستخدام أو تمارس سلوكيات محظورة أو ضارة.',
              ),

              _buildSection(
                _isEnglish ? '6. Contact Information' : '6. معلومات التواصل',
                _isEnglish
                    ? 'For any questions regarding these terms, please contact: support@novatrex.ai'
                    : 'لأي استفسارات بخصوص شروط الاستخدام، يرجى التواصل عبر: support@novatrex.ai',
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.5),
          ),
        ],
      ),
    );
  }
}
