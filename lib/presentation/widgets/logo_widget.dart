import 'package:flutter/material.dart';
import '../../core/app_colors.dart'; 

class LogoWidget extends StatelessWidget {
  const LogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,  // عرض البرواز
      height: 120, // طول البرواز
      decoration: BoxDecoration(
        color: AppColors.primary, 
        borderRadius: BorderRadius.circular(28), // الحواف الدائرية الاحترافية (Squircle)
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4), // لون الوهج
            blurRadius: 25, // درجة وضوح ونعومة الظل
            offset: const Offset(0, 8), // اتجاه ومكان الظل تحت المربع
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28), 
        child: Image.asset(
          'assets/logo.jpg', 
          width: 120,
          height: 120,
          fit: BoxFit.cover, // ملء مربع اللوجو بالكامل بوضوح واحترافية عالية بدون فراغات
        ),
      ),
    );
  }
}
