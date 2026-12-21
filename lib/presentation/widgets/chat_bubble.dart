import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_colors.dart';

class ChatBubble extends StatefulWidget {
  final String content;
  final bool isAi;

  const ChatBubble({
    super.key,
    required this.content,
    required this.isAi,
  });

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  // حالة لايك التفاعل
  bool _isLiked = false;

  // دالة نسخ النص للحافظة
  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: widget.content));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم نسخ النص بنجاح 📋'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // دالة فتح الشريط الصغير عند الضغط على الثلاث نقط الخارجيين
  void _openBubbleMenu(BuildContext context) {
    // الحصول على صيغة الوقت اليوم
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'م' : 'ص';
    final timeFormatted = "$hour:${now.minute.toString().padLeft(2, '0')} $period - اليوم";

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // مقبض النافذة
              Container(
                width: 35,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 15),

              // 1. الساعة اليوم
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      timeFormatted,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الساعة اليوم',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.access_time_rounded, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // 2. إعادة المحاولة
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF8F9FA),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.refresh_rounded, color: AppColors.primary, size: 20),
                ),
                title: const Text(
                  'إعادة المحاولة',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جاري إعادة المحاولة... 🔄')),
                  );
                },
              ),

              const SizedBox(height: 8),

              // 3. البحث في الويب
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF8F9FA),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.public_rounded, color: AppColors.primary, size: 20),
                ),
                title: const Text(
                  'البحث في الويب',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('جاري البحث في الويب... 🌐')),
                  );
                },
              ),

              const SizedBox(height: 8),

              // 4. الإبلاغ عن محتوى ضار أو إساءة الاستخدام (أخلاقيات ومسؤولية)
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFFFF5F5),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.flag_rounded, color: Colors.redAccent, size: 20),
                ),
                title: const Text(
                  'الإبلاغ عن إساءة أو خطأ',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: const Text('الإبلاغ عن محتوى غير مناسب', textAlign: TextAlign.right, style: TextStyle(color: Colors.redAccent, fontSize: 18)),
                      content: const Text(
                        'شكراً لحرصك على معايير الأمان والمسؤولية. تم تسجيل البلاغ وإرساله لفريق المراجعة لضمان أفضل تجربة أخلاقية وآمنة عبر NOVATREX AI 🛡️',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontSize: 14, height: 1.5),
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          child: const Text('تم', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.isAi ? Alignment.centerLeft : Alignment.centerRight,
      child: Column(
        crossAxisAlignment: widget.isAi ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // فقاعة الشات الرئيسية
          GestureDetector(
            onLongPress: () => _copyToClipboard(context),
            child: Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78,
              ),
              decoration: BoxDecoration(
                color: widget.isAi ? Colors.white : AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(22),
                  topRight: const Radius.circular(22),
                  bottomLeft: Radius.circular(widget.isAi ? 4 : 22),
                  bottomRight: Radius.circular(widget.isAi ? 22 : 4),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: widget.isAi
                    ? Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.2), width: 1)
                    : null,
              ),
              child: SelectableText(
                widget.content,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: widget.isAi ? Colors.black87 : Colors.white,
                  fontSize: 16,
                  fontWeight: widget.isAi ? FontWeight.w500 : FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ),

          // الشريط الخارجي تحت الشات: يظهر فقط لرسايل الـ AI، أما رسايل العميل فلا يظهر تحتها أي شيء
          if (widget.isAi)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. علامة أيقونة النسخ فقط بدون كلمة "نسخ"
                  InkWell(
                    onTap: () => _copyToClipboard(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 2. زر لايك للتفاعل (عند الضغط يضيء باللون السماوي)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isLiked = !_isLiked;
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        _isLiked ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                        size: 18,
                        color: _isLiked ? AppColors.primary : Colors.grey[600],
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 3. ثلاث نقط تفتح شريط صغير (الساعة اليوم، إعادة المحاولة، البحث في الويب)
                  InkWell(
                    onTap: () => _openBubbleMenu(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        Icons.more_horiz_rounded,
                        size: 20,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 8), // مسافة بسيطة تحت رسايل العميل بدون أي أزرار
        ],
      ),
    );
  }
}
