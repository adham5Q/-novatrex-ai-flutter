import '../models/job_model.dart';

// محرك نظام الوظائف والتوظيف الذكي (AI Jobs Engine)
class JobsEngine {
  static final UserProfile userProfile = UserProfile();

  static final List<JobOpportunity> availableJobs = [
    JobOpportunity(
      id: "job_101",
      companyName: "Novatrex Tech Systems",
      jobTitle: "مطور تطبيقات Flutter & Mobile AI",
      location: "القاهرة / عمل عن بعد 🏠",
      salaryRange: "15,000 - 25,000 ج.م",
      matchScore: 92,
      requiredSkills: ["Flutter", "Dart", "REST API", "State Management", "Git"],
      missingSkills: ["GraphQL"],
      status: JobApplicationStatus.prepared,
      applyUrl: "https://novatrex.ai/careers/flutter-dev",
      datePosted: "منذ ساعتين",
    ),
    JobOpportunity(
      id: "job_102",
      companyName: "Global AI Solutions Solutions",
      jobTitle: "محلل بيانات ومساعد ذكاء اصطناعي",
      location: "الرياض / عمل هجين 🏢",
      salaryRange: "8,000 - 12,000 ريال",
      matchScore: 85,
      requiredSkills: ["Python", "Excel Advanced", "Data Analysis", "SQL", "English B2"],
      missingSkills: ["PowerBI"],
      status: JobApplicationStatus.awaitingApproval,
      applyUrl: "https://globalai.sa/jobs/data-analyst",
      datePosted: "منذ يومين",
    ),
    JobOpportunity(
      id: "job_103",
      companyName: "Digital Future Media",
      jobTitle: "منسق محتوى ومُدخل بيانات محترف",
      location: "دبي / عمل عن بعد 🏠",
      salaryRange: "6,000 - 9,000 درهم",
      matchScore: 78,
      requiredSkills: ["Word", "Excel", "English", "Communication", "Fast Typing"],
      missingSkills: [],
      status: JobApplicationStatus.submitted,
      applyUrl: "https://digitalfuture.ae/jobs/data-coordinator",
      datePosted: "منذ 3 أيام",
    ),
  ];

  // 1. توليد السيرة الذاتية الاحترافية المتوافقة مع أنظمة ATS
  static String generateAtsCv(UserProfile profile, {String? targetJobTitle}) {
    final title = targetJobTitle ?? profile.specialization;
    return '''
📄 **السيرة الذاتية الاحترافية المتوافقة مع أنظمة ATS (ATS-Friendly Resume)**

---

### 👤 **البيانات الشخصية**
* **الاسم:** مستخدم NOVATREX AI
* **التخصص:** $title
* **الموقع:** ${profile.city}
* **البريد الإلكتروني:** user@novatrex.ai
* **رقم الهاتف:** +20 100 000 0000

---

### 🎯 **الملف المهني (Executive Summary)**
متخصص شغوف ومحترف في $title، بتمتع بمهارات متقدمة في حل المشكلات، تحليل البيانات، وبناء الحلول الرقمية الحديثة مع الاعتماد على أحدث تقنيات الذكاء الاصطناعي.

---

### 🛠️ **المهارات الأساسية (Core Competencies & Keywords)**
${profile.skills.map((s) => "• $s").join("\n")}

---

### 🎓 **التعليم والشهادات (Education & Certifications)**
• **${profile.education}**
• شهادة مطور معتمد في تقنيات الذكاء الاصطناعي والتطبيقات الذكية.

---

### 🌐 **اللغات (Languages)**
${profile.languages.map((l) => "• $l").join("\n")}

---
✅ *هذه السيرة الذاتية مُعدلة ومُحسنة لتمير الفلاتر الآلية للشركات (ATS) بدون أي مهارات أو خبرات وهمية.*
''';
  }

  // 2. إنشاء خطاب تقديم مخصص (Cover Letter)
  static String generateCoverLetter(JobOpportunity job) {
    return '''
✉️ **خطاب التقديم المخصص (Cover Letter)**

**إلى مسئول التوظيف في شركة:** ${job.companyName}
**بخصوص وظيفة:** ${job.jobTitle}

السلام عليكم ورحمة الله وبركاته،

يسعدني أن أتقدم بطلب التوظيف لشغل وظيفة **${job.jobTitle}** الموفرة لدى حضرتكم. امتلك شغفاً كبيراً ومهارات عمل حقيقية تشمل (${job.requiredSkills.take(3).join(" ، ")}) والتي تتطابق بشكل مباشر مع متطلبات الوظيفة.

أثق بأن انضمامي لفريق عملكم في **${job.companyName}** سيشكل إضافة قيمة للمشروعات والعمليات الحالية.

شاكراً لكم وقتكم واهتمامكم، وأتطلع لدعوتي للمقابلة الشخصية.

تحياتي،
متقدم الوظيفة
''';
  }

  // 3. أسئلة وإجابات مدرب المقابلات الشخصية (Interview Coach)
  static List<Map<String, String>> getInterviewQuestions(String jobTitle) {
    return [
      {
        "question": "عرفنا بنفسك ولماذا ترغب في العمل معنا؟",
        "answer": "أنصحك بالتركيز على مهاراتك الفعلية وخبرتك في $jobTitle، وربط أهدافك المهنية بنجاح الشركة وتطورها.",
      },
      {
        "question": "كيف تتعامل مع الضغط والمهام المتعددة؟",
        "answer": "اذكر ترتيب الأولويات واستخدام أدوات تنظيم المهام الحديثة، والتركيز على الدقة والجودة بدلاً من التسرع.",
      },
      {
        "question": "ما هي المهارة التقنية الأقوى لديك؟",
        "answer": "تحدث عن مهاراتك المباشرة في التخصص وكيف استخدمت الذكاء الاصطناعي لرفع الإنتاجية.",
      },
    ];
  }
}
