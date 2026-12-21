import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

// استوديو إنشاء وتعديل الصور بالذكاء الاصطناعي (Creative Image Studio)
class ImageStudioScreen extends StatefulWidget {
  const ImageStudioScreen({super.key});

  @override
  State<ImageStudioScreen> createState() => _ImageStudioScreenState();
}

class _ImageStudioScreenState extends State<ImageStudioScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _isGenerating = false;
  String? _generatedImageUrl;

  void _generateImage() {
    if (_promptController.text.trim().isEmpty) return;

    setState(() {
      _isGenerating = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _generatedImageUrl = "assets/logo.jpg";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إنشاء الصورة بدقة فائقة عبر NOVATREX AI Studio 🎨')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎨 استوديو الصور الذكي', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اكتب وصف الصورة التي تتخيلها:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _promptController,
              maxLines: 3,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'مثال: تصميم شعار مستقبلي بتقنية الكوانتوم مع إضاءة نيون زرقاء...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateImage,
              icon: _isGenerating
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.palette_rounded, color: Colors.white),
              label: Text(_isGenerating ? 'جاري الإنشاء...' : 'إنشاء الصورة الآن 🎨', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
            const SizedBox(height: 25),
            if (_generatedImageUrl != null) ...[
              const Text('النتيجة النهائية:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(_generatedImageUrl!, width: double.infinity, height: 280, fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.download_rounded), label: const Text('تنزيل')),
                  OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.auto_fix_high_rounded), label: const Text('إزالة الخلفية')),
                  OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.high_quality_rounded), label: const Text('رفع الجودة')),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
