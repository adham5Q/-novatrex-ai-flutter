import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

// نافذة موافقة الأمان والترخيص المسبق قبل الإجراءات الحساسة
class PermissionDialog extends StatelessWidget {
  final String actionTitle;
  final String actionDetails;
  final VoidCallback onAllow;
  final VoidCallback onDeny;

  const PermissionDialog({
    super.key,
    required this.actionTitle,
    required this.actionDetails,
    required this.onAllow,
    required this.onDeny,
  });

  static Future<bool> show(BuildContext context, String title, String details) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PermissionDialog(
        actionTitle: title,
        actionDetails: details,
        onAllow: () => Navigator.pop(context, true),
        onDeny: () => Navigator.pop(context, false),
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: Colors.amber, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'طلب إذن وموافقة أمان 🔒',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            actionTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            actionDetails,
            style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.4),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Text(
              '⚠️ حماية لبياناتك وصلاحياتك، لا يقوم النظام بأي إجراء خارجي حساس دون موافقتك الصريحة.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: onDeny,
          child: const Text('رفض / إلغاء', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          onPressed: onAllow,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: const Text('السماح بالتنفيذ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
