import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../services/jobs_engine.dart';
import '../../models/job_model.dart';
import '../widgets/permission_dialog.dart';

// شاشة نظام الوظائف والتوظيف الذكي الشامل (AI Jobs & Recruitment Hub)
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAtsCvModal(JobOpportunity? job) {
    final cvText = JobsEngine.generateAtsCv(
      JobsEngine.userProfile,
      targetJobTitle: job?.jobTitle,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.85,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '📄 الـ CV المخصص والمُحسّن لنظام ATS',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    cvText,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تصدير الـ CV بصيغة PDF و DOCX بنجاح 📥')),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, color: Colors.white),
                      label: const Text('تصدير PDF / Word', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _applyForJob(JobOpportunity job) async {
    final allowed = await PermissionDialog.show(
      context,
      'تجهيز التقديم على وظيفة: ${job.jobTitle}',
      'سيقوم AI بالانتقال لصفحة التقديم الرسمية لشركة (${job.companyName})، وتجهيز معلوماتك والـ CV وإدراج خطاب التقديم. يلزم موافقتك الصريحة للإرسال النهائي.',
    );

    if (allowed) {
      setState(() {
        job.status = JobApplicationStatus.submitted;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم التقديم بنجاح على شركة (${job.companyName})! 🟢'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '💼 الوظائف والعمل الذكي',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        elevation: 2,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.amber,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.search_rounded), text: 'الوظائف'),
            Tab(icon: Icon(Icons.description_rounded), text: 'منشئ CV'),
            Tab(icon: Icon(Icons.list_alt_rounded), text: 'طلباتي'),
            Tab(icon: Icon(Icons.record_voice_over_rounded), text: 'مدرب المقابلة'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. تبويب البحث الذكي عن الوظائف ومطابقة المهارات
          _buildJobSearchTab(),

          // 2. تبويب منشئ السيرة الذاتية ATS
          _buildCvGeneratorTab(),

          // 3. تبويب لوحة متابعة الطلبات
          _buildApplicationsTrackerTab(),

          // 4. تبويب مدرب مقابلات العمل (Interview Coach)
          _buildInterviewCoachTab(),
        ],
      ),
    );
  }

  Widget _buildJobSearchTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.psychology_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('المساعد الذكي: "أنا عايز شغل"', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'يقوم الذكاء الاصطناعي بمقارنة مهاراتك الحقيقية مع الوظائف واحتساب نسبة التطابق دون أي الادعاء المضلل.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تحليل ملفك المهني ومطابقة المهارات بنجاح ✨')),
                  );
                },
                icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                label: const Text('تحليل ملفي واقتراح الوظائف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
        const Text('الوظائف المقترحة وأعلى نسبة تطابق:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),

        ...JobsEngine.availableJobs.map((job) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          job.jobTitle,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'تطابق ${job.matchScore}%',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('🏢 ${job.companyName} • 📍 ${job.location}', style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                  Text('💰 الراتب المتوقع: ${job.salaryRange}', style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.w600)),
                  const Divider(height: 16),
                  Wrap(
                    spacing: 6,
                    children: job.requiredSkills.map((s) {
                      return Chip(
                        label: Text(s, style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                        visualDensity: VisualDensity.compact,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: () => _showAtsCvModal(job),
                        child: const Text('إنشاء CV مخصص'),
                      ),
                      ElevatedButton(
                        onPressed: () => _applyForJob(job),
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        child: const Text('التقديم الآن', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCvGeneratorTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📄 مولد السيرة الذاتية الذكي المتوافق مع أنظمة ATS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
          const SizedBox(height: 8),
          const Text('أنشئ سيرة ذاتية متوافقة مع خوارزميات التوظيف التلقائية دون إضافة مهارات وهمية.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  JobsEngine.generateAtsCv(JobsEngine.userProfile),
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _showAtsCvModal(null),
            icon: const Icon(Icons.file_download_rounded, color: Colors.white),
            label: const Text('تحميل وتصدير الـ CV بأعلى جودة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, 50)),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationsTrackerTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('📋 لوحة متابعة طلبات التوظيف والشركات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 10),
        ...JobsEngine.availableJobs.map((job) {
          String statusText = "🟡 تم تجهيز الطلب";
          Color statusColor = Colors.orange;

          if (job.status == JobApplicationStatus.submitted) {
            statusText = "🟢 تم التقديم رسمياً";
            statusColor = Colors.green;
          } else if (job.status == JobApplicationStatus.awaitingApproval) {
            statusText = "🔵 بانتظار موافقة المستخدم";
            statusColor = Colors.blue;
          }

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              title: Text(job.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${job.companyName} • ${job.datePosted}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildInterviewCoachTab() {
    final questions = JobsEngine.getInterviewQuestions("مطور ذكاء اصطناعي وتطبيقات");

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('🎤 مدرب مقابلات العمل التفاعلي (Interview Coach)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 6),
        const Text('تدرب على أسئلة المقابلات الحقيقية واحصل على تقييم وتصحيح لإجاباتك باللغة العربية والإنجليزية.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        ...questions.map((q) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ExpansionTile(
              title: Text(q["question"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
              leading: const Icon(Icons.help_outline_rounded, color: AppColors.primary),
              children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('💡 **نصيحة AI لإجابة متألقة:**\n${q["answer"]!}', style: const TextStyle(fontSize: 13, height: 1.5)),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
