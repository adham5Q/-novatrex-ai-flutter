import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../screens/jobs_screen.dart';
import '../screens/image_studio_screen.dart';
import '../screens/app_builder_screen.dart';
import '../screens/agent_dashboard_screen.dart';
import '../screens/workspace_screen.dart';

// نافذة "+ الأدوات" المنظمة التي تحتوي على كافة الأدوات والوكلاء المتقدمة
class ToolsDrawerSheet extends StatelessWidget {
  const ToolsDrawerSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => const ToolsDrawerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tools = [
      {"icon": Icons.work_outline_rounded, "title": "💼 الوظائف والتوظيف", "color": Colors.orange, "screen": const JobsScreen()},
      {"icon": Icons.palette_outlined, "title": "🎨 استوديو الصور", "color": Colors.purple, "screen": const ImageStudioScreen()},
      {"icon": Icons.developer_mode_rounded, "title": "🛠️ منشئ التطبيقات", "color": Colors.blue, "screen": const AppBuilderScreen()},
      {"icon": Icons.smart_toy_outlined, "title": "🤖 لوحة الوكلاء", "color": Colors.green, "screen": const AgentDashboardScreen()},
      {"icon": Icons.folder_special_outlined, "title": "📁 المشروعات والذاكرة", "color": Colors.indigo, "screen": const WorkspaceScreen()},
      {"icon": Icons.search_rounded, "title": "🔍 البحث العميق", "color": Colors.teal, "action": "search"},
      {"icon": Icons.code_rounded, "title": "💻 محرر الأكواد", "color": Colors.deepOrange, "action": "code"},
      {"icon": Icons.analytics_outlined, "title": "📊 تحليل البيانات", "color": Colors.blueGrey, "action": "data"},
      {"icon": Icons.computer_rounded, "title": "🖥️ التحكم بالكمبيوتر", "color": Colors.brown, "action": "computer"},
      {"icon": Icons.translate_rounded, "title": "🌍 الترجمة الفورية", "color": Colors.cyan, "action": "translate"},
      {"icon": Icons.school_outlined, "title": "📚 الدراسة والتعلم", "color": Colors.deepPurple, "action": "study"},
      {"icon": Icons.alarm_rounded, "title": "⏰ المهام بالخلفية", "color": Colors.amber, "action": "tasks"},
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '+ أدوات المنظومة الذكية (NOVATREX AI)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: GridView.builder(
              itemCount: tools.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.95,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final tool = tools[index];
                final Color color = tool["color"] as Color;

                return InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    if (tool.containsKey("screen")) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => tool["screen"] as Widget),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم تشغيل أداة: ${tool["title"]} ✨')),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(tool["icon"] as IconData, color: color, size: 30),
                        const SizedBox(height: 8),
                        Text(
                          tool["title"] as String,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
