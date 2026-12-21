import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/memory_manager.dart';

// شاشة إدارة مساحات العمل والمشروعات مع ذاكرة السياق المتكاملة
class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  bool _isMemoryActive = MemoryManager.isMemoryEnabled;

  @override
  Widget build(BuildContext context) {
    final prefs = MemoryManager.getPreferences();
    final workspaces = MemoryManager.getWorkspaces();

    return Scaffold(
      appBar: AppBar(
        title: const Text('📁 المشروعات والذاكرة الذكية', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // مفتاح التحكم في الذاكرة
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: SwitchListTile(
              title: const Text('تشغيل ذاكرة السياق للمشروعات', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('يتذكر الذكاء الاصطناعي تفضيلاتك وقراراتك السابقة'),
              value: _isMemoryActive,
              activeThumbColor: AppColors.primary,
              onChanged: (val) {
                setState(() {
                  _isMemoryActive = val;
                  MemoryManager.isMemoryEnabled = val;
                });
              },
            ),
          ),

          const SizedBox(height: 16),
          const Text('الذاكرة التفضيلية المحفوظة:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ...prefs.map((p) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.memory_rounded, color: AppColors.primary),
              title: Text(p["key"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(p["value"]!),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () {
                  setState(() {
                    prefs.remove(p);
                  });
                },
              ),
            ),
          )),

          const SizedBox(height: 20),
          const Text('مساحات العمل والمشروعات الحالية:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          ...workspaces.map((w) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: const Icon(Icons.folder_special_rounded, color: AppColors.primary, size: 30),
              title: Text(w["name"] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${w["chatsCount"]} محادثة • ${w["filesCount"]} ملفات • ${w["lastUpdated"]}'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم فتح مساحة العمل: ${w["name"]} ✨')),
                );
              },
            ),
          )),
        ],
      ),
    );
  }
}
