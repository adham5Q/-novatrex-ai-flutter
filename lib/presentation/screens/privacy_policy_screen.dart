import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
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
          _isEnglish ? 'Privacy Policy' : 'سياسة الخصوصية',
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
                _isEnglish ? 'NOVATREX AI - Privacy Policy' : 'سياسة الخصوصية - منصة NOVATREX AI',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                _isEnglish ? 'Last Updated: February 2025' : 'آخر تحديث: فبراير 2025',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const Divider(height: 30),

              _buildSection(
                _isEnglish ? '1. Introduction & Responsible Entity' : '1. المقدمة والجهة المسؤولة',
                _isEnglish
                    ? 'NOVATREX AI ("we", "our", or "us") respects your privacy and is committed to protecting your personal data. This privacy policy explains how we collect, use, and protect your information when you use our mobile application.'
                    : 'نحن في منصة NOVATREX AI نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية. توضح سياسة الخصوصية هذه كيفية جمع واستخدام وحماية معلوماتك عند استخدام تطبيق الهاتف المحمول الخاص بنا ووسائل التواصل الرسمية.',
              ),

              _buildSection(
                _isEnglish ? '2. Data We Collect' : '2. البيانات التي جمعها التطبيق',
                _isEnglish
                    ? '• Account Information: Email address, name, and login credentials.\n• User Content: Chat messages, prompts, uploaded documents, images, and voice recordings.\n• Technical Data: Device identifiers, crash logs, and diagnostic data collected securely.'
                    : '• بيانات الحساب: البريد الإلكتروني، الاسم، وبيانات تسجيل الدخول الآمنة.\n• محتوى المستخدم: رسائل المحادثة، الأوامر النصية، المستندات المرفوعة، الصور، والتسجيلات الصوتية.\n• البيانات التقنية: معرفات الأجهزة، سجلات الأعطال، وبيانات التشخيص الضرورية لتحسين الأداء.',
              ),

              _buildSection(
                _isEnglish ? '3. Purpose of Data Collection' : '3. الغرض من جمع البيانات',
                _isEnglish
                    ? 'We use the collected data strictly to provide, maintain, and improve our AI assistant services, process files, perform OCR and image/audio analysis, and maintain secure session history.'
                    : 'نستخدم البيانات حصرياً لتشغيل وتقديم وتحسين خدمات المساعد الذكي، معالجة الملفات، إجراء التحليلات البصرية والصوتية، الحفاظ على سجل المحادثات والذاكرة، وتوفير تجربة مستخدم آمنة ومخصصة.',
              ),

              _buildSection(
                _isEnglish ? '4. Data Sharing & Third-Party AI Providers' : '4. مشاركة البيانات ومزودو الذكاء الاصطناعي',
                _isEnglish
                    ? 'Chat prompts and files may be securely transmitted to authorized, enterprise-grade AI processing APIs to generate responses. We do not sell your personal data to third parties.'
                    : 'يتم إرسال نصوص المحادثات والملفات بشكل آمن إلى مزودي خدمات الذكاء الاصطناعي المعتمدين لتوليد الردود وتحليل البيانات. نحن لا نقوم ببيع بياناتك الشخصية لأي طرف ثالث.',
              ),

              _buildSection(
                _isEnglish ? '5. Data Security & Retention' : '5. حماية البيانات والاحتفاظ بها',
                _isEnglish
                    ? 'We implement robust security measures, including HTTPS/TLS encryption during transit and secure local/cloud storage. Data is retained as long as your account is active or as needed to provide services.'
                    : 'نطبق إجراءات أمنية صارمة تشمل تشفير الاتصالات عبر HTTPS وTLS والتخزين الآمن. نحتفظ بالبيانات طالما أن حسابك نشط أو طالما كانت الحاجة قائمة لتقديم الخدمات.',
              ),

              _buildSection(
                _isEnglish ? '6. Account & Data Deletion' : '6. حذف الحساب والبيانات',
                _isEnglish
                    ? 'You have the full right to delete your account and associated data at any time directly through the app settings ("Privacy & Security" -> "Delete Account") or via our official web deletion portal.'
                    : 'يحق لك تماماً حذف حسابك وجميع بياناتك المرتبطة في أي وقت مباشرة من خلال إعدادات التطبيق (الخصوصية والأمان -> حذف الحساب) أو عبر بوابة طلب الحذف الإلكترونية الخاصة بنا.',
              ),

              _buildSection(
                _isEnglish ? '7. Contact Us' : '7. تواصل معنا',
                _isEnglish
                    ? 'For any privacy-related inquiries, data requests, or support, please contact us at: privacy@novatrex.ai'
                    : 'لأي استفسارات تتعلق بالخصوصية أو طلبات البيانات أو الدعم، يرجى التواصل معنا عبر البريد الإلكتروني: privacy@novatrex.ai',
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
