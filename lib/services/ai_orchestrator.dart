import '../core/ai_router.dart';
import '../models/agent_task.dart';
import '../core/safety_guardrails.dart';
import 'gemini_service.dart';
import 'search_engine.dart';
import 'coding_engine.dart';
import 'agent_workflow_engine.dart';

// المنسق المركزي الشامل (AI Orchestrator) للربط الحقيقي مع Google Gemini API والأدوات
class AIOrchestrator {
  static String _lastOutput = "";

  static Future<Map<String, dynamic>> processGoal(String goal, {List<Map<String, String>>? history, bool isExecuteMode = false}) async {
    if (SafetyGuardrails.containsForbiddenTopic(goal)) {
      return {
        "success": false,
        "isForbidden": true,
        "output": SafetyGuardrails.forbiddenTopicRefusal,
        "tasks": <AgentTask>[],
        "modelUsed": AIRouter.getModelName(AIModelType.reasoning),
      };
    }

    final AIModelType routedModel = AIRouter.autoRoute(goal, previousContext: _lastOutput);
    final String modelName = AIRouter.getModelName(routedModel);

    // تمرير تاريخ المحادثة الكامل للحفاظ على السياق (ChatGPT-like multi-turn context)
    final chatHistory = history ?? [{"role": "user", "content": goal}];
    final String actualAnswer = await _executeSpecializedTask(goal, chatHistory, routedModel, isExecuteMode);

    _lastOutput = actualAnswer;

    return {
      "success": true,
      "isForbidden": false,
      "output": actualAnswer,
      "tasks": _generateTasksForModel(routedModel, goal),
      "modelUsed": modelName,
    };
  }

  static Future<String> _executeSpecializedTask(String prompt, List<Map<String, String>> history, AIModelType modelType, bool isExecuteMode) async {
    final cleanPrompt = prompt.trim();
    final lower = cleanPrompt.toLowerCase();

    // التحيات والمحادثة البسيطة
    if (lower == "مرحبا" || lower == "أهلا" || lower == "السلام عليكم") {
      return "وعليكم السلام ورحمة الله وبركاته، أهلاً بيك! أنا متصل الآن بنموذج Google Gemini AI وجاهز للإجابة على كافة أسئلتك واحتياجاتك.";
    }

    // محاولة الاتصال بالنموذج الحقيقي عبر GeminiService مع إرسال التاريخ الكامل
    final geminiResult = await GeminiService.generateResponse(history);
    
    // إذا كان الرد قادماً من Gemini بنجاح، نعيده للمستخدم مباشرة
    if (!geminiResult.contains("⚠️ مرحباً بك! لم تقم بإدخال مفتاح Google Gemini API بعد")) {
      return geminiResult;
    }

    // في حال عدم وجود مفتاح، نقوم بتفعيل الأدوات المحلية أو إرجاع رسالة التوجيه لضبط المفتاح
    switch (modelType) {
      case AIModelType.search:
        final res = SearchEngine.searchWeb(cleanPrompt);
        final sources = res["sources"] as List<SearchSource>;
        final summary = res["summary"] as String;
        final srcText = sources.map((s) => "• [${s.title}](${s.url}) - (${s.date})\n  ${s.snippet}").join("\n\n");
        return "$geminiResult\n\n🌐 **نتائج البحث المحلي المتاحة:**\n$summary\n\n$srcText";

      case AIModelType.coding:
        if (lower.contains("خطأ") || lower.contains("مراجعة") || lower.contains("debug")) {
          return "$geminiResult\n\n${CodingEngine.debugAndReview(cleanPrompt)}";
        }
        return "$geminiResult\n\n${CodingEngine.generateCode(language: "dart", taskDescription: cleanPrompt)}";

      default:
        return geminiResult;
    }
  }

  static List<AgentTask> _generateTasksForModel(AIModelType modelType, String goal) {
    return AgentWorkflowEngine.decomposeTask(goal);
  }
}
