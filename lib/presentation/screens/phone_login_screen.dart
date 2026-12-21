import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../widgets/logo_widget.dart';
import 'chat_screen.dart';
import '../../core/session_manager.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();

  final List<Map<String, String>> _countries = [
    {"name": "مصر", "code": "+20", "flag": "🇪🇬"},
    {"name": "السعودية", "code": "+966", "flag": "🇸🇦"},
    {"name": "الإمارات العربية المتحدة", "code": "+971", "flag": "🇦🇪"},
    {"name": "الكويت", "code": "+965", "flag": "🇰🇼"},
    {"name": "قطر", "code": "+974", "flag": "🇶🇦"},
    {"name": "عمان", "code": "+968", "flag": "🇴🇲"},
    {"name": "الأردن", "code": "+962", "flag": "🇯🇴"},
    {"name": "العراق", "code": "+964", "flag": "🇮🇶"},
    {"name": "المغرب", "code": "+212", "flag": "🇲🇦"},
    {"name": "الجزائر", "code": "+213", "flag": "🇩🇿"},
    {"name": "تونس", "code": "+216", "flag": "🇹🇳"},
    {"name": "لبنان", "code": "+961", "flag": "🇱🇧"},
    {"name": "فلسطين", "code": "+970", "flag": "🇵🇸"},
    {"name": "السودان", "code": "+249", "flag": "🇸🇩"},
    {"name": "اليمن", "code": "+967", "flag": "🇾🇪"},
    {"name": "سوريا", "code": "+963", "flag": "🇸🇾"},
    {"name": "ليبيا", "code": "+218", "flag": "🇱🇾"},
    {"name": "موريتانيا", "code": "+222", "flag": "🇲🇷"},
    {"name": "الصومال", "code": "+252", "flag": "🇸🇴"},
    {"name": "جيبوتي", "code": "+253", "flag": "🇩🇯"},
    {"name": "جزر القمر", "code": "+269", "flag": "🇰🇲"},
    {"name": "البحرين", "code": "+973", "flag": "🇧🇭"},
    {"name": "الولايات المتحدة", "code": "+1", "flag": "🇺🇸"},
    {"name": "كندا", "code": "+1", "flag": "🇨🇦"},
    {"name": "المملكة المتحدة", "code": "+44", "flag": "🇬🇧"},
    {"name": "فرنسا", "code": "+33", "flag": "🇫🇷"},
    {"name": "ألمانيا", "code": "+49", "flag": "🇩🇪"},
    {"name": "إيطاليا", "code": "+39", "flag": "🇮🇹"},
    {"name": "إسبانيا", "code": "+34", "flag": "🇪🇸"},
    {"name": "تركيا", "code": "+90", "flag": "🇹🇷"},
    {"name": "روسيا", "code": "+7", "flag": "🇷🇺"},
    {"name": "الصين", "code": "+86", "flag": "🇨🇳"},
    {"name": "اليابان", "code": "+81", "flag": "🇯🇵"},
    {"name": "كوريا الجنوبية", "code": "+82", "flag": "🇰🇷"},
    {"name": "الهند", "code": "+91", "flag": "🇮🇳"},
    {"name": "باكستان", "code": "+92", "flag": "🇵🇰"},
    {"name": "بنغلاديش", "code": "+880", "flag": "🇧🇩"},
    {"name": "إندونيسيا", "code": "+62", "flag": "🇮🇩"},
    {"name": "ماليزيا", "code": "+60", "flag": "🇲🇾"},
    {"name": "الفلبين", "code": "+63", "flag": "🇵🇭"},
    {"name": "فيتنام", "code": "+84", "flag": "🇻🇳"},
    {"name": "تايلاند", "code": "+66", "flag": "🇹🇭"},
    {"name": "إيران", "code": "+98", "flag": "🇮🇷"},
    {"name": "أفغانستان", "code": "+93", "flag": "🇦🇫"},
    {"name": "البرازيل", "code": "+55", "flag": "🇧🇷"},
    {"name": "المكسيك", "code": "+52", "flag": "🇲🇽"},
    {"name": "الأرجنتين", "code": "+54", "flag": "🇦🇷"},
    {"name": "كولومبيا", "code": "+57", "flag": "🇨🇴"},
    {"name": "تشيلي", "code": "+56", "flag": "🇨🇱"},
    {"name": "بيرو", "code": "+51", "flag": "🇵🇪"},
    {"name": "جنوب إفريقيا", "code": "+27", "flag": "🇿🇦"},
    {"name": "نيجيريا", "code": "+234", "flag": "🇳🇬"},
    {"name": "إثيوبيا", "code": "+251", "flag": "🇪🇹"},
    {"name": "كينيا", "code": "+254", "flag": "🇰🇪"},
    {"name": "غانا", "code": "+233", "flag": "🇬🇭"},
    {"name": "أستراليا", "code": "+61", "flag": "🇦🇺"},
    {"name": "نيوزيلندا", "code": "+64", "flag": "🇳🇿"},
    {"name": "سنغافورة", "code": "+65", "flag": "🇸🇬"},
    {"name": "هولندا", "code": "+31", "flag": "🇳🇱"},
    {"name": "بلجيكا", "code": "+32", "flag": "🇧🇪"},
    {"name": "سويسرا", "code": "+41", "flag": "🇨🇭"},
    {"name": "النمسا", "code": "+43", "flag": "🇦🇹"},
    {"name": "السويد", "code": "+46", "flag": "🇸🇪"},
    {"name": "النرويج", "code": "+47", "flag": "🇳🇴"},
    {"name": "الدنمارك", "code": "+45", "flag": "🇩🇰"},
    {"name": "فنلندا", "code": "+358", "flag": "🇫🇮"},
    {"name": "بولندا", "code": "+48", "flag": "🇵🇱"},
    {"name": "اليونان", "code": "+30", "flag": "🇬🇷"},
    {"name": "البرتغال", "code": "+351", "flag": "🇵🇹"},
    {"name": "أيرلندا", "code": "+353", "flag": "🇮🇪"},
    {"name": "التشيك", "code": "+420", "flag": "🇨🇿"},
    {"name": "رومانيا", "code": "+40", "flag": "🇷🇴"},
    {"name": "المجر", "code": "+36", "flag": "🇭🇺"},
    {"name": "أوكرانيا", "code": "+380", "flag": "🇺🇦"},
    {"name": "قبرص", "code": "+357", "flag": "🇨🇾"},
    {"name": "مالطا", "code": "+356", "flag": "🇲🇹"},
    {"name": "أذربيجان", "code": "+994", "flag": "🇦🇿"},
    {"name": "جورجيا", "code": "+995", "flag": "🇬🇪"},
    {"name": "أرمينيا", "code": "+374", "flag": "🇦🇲"},
    {"name": "كازاخستان", "code": "+7", "flag": "🇰🇿"},
    {"name": "أوزبكستان", "code": "+998", "flag": "🇺🇿"},
  ];

  late Map<String, String> _selectedCountry;

  @override
  void initState() {
    super.initState();
    _selectedCountry = _countries.first;
  }

  void _showCountryPicker() {
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredCountries = _countries.where((country) {
              final q = searchQuery.trim().toLowerCase();
              return country["name"]!.toLowerCase().contains(q) ||
                  country["code"]!.toLowerCase().contains(q);
            }).toList();

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              height: MediaQuery.of(context).size.height * 0.75,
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
                  const Text(
                    'اختر الدولة من قائمة دول العالم',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // حقل البحث التفاعلي في الدول
                  TextField(
                    textAlign: TextAlign.right,
                    onChanged: (val) {
                      setModalState(() {
                        searchQuery = val;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الدولة أو رمز الاتصال...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      filled: true,
                      fillColor: const Color(0xFFF8F9FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),

                  const Divider(height: 25),

                  Expanded(
                    child: filteredCountries.isEmpty
                        ? Center(
                            child: Text(
                              'لا توجد دولة تطابق بحثك',
                              style: TextStyle(color: Colors.grey[500], fontSize: 14),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredCountries.length,
                            itemBuilder: (context, index) {
                              final country = filteredCountries[index];
                              final bool isSelected =
                                  _selectedCountry["code"] == country["code"] &&
                                      _selectedCountry["name"] == country["name"];

                              return ListTile(
                                tileColor: isSelected
                                    ? AppColors.primary.withValues(alpha: 0.08)
                                    : null,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                leading: Text(country["flag"]!,
                                    style: const TextStyle(fontSize: 24)),
                                title: Text(country["name"]!,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.black87,
                                    )),
                                trailing: Text(country["code"]!,
                                    style: const TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold)),
                                onTap: () {
                                  setState(() {
                                    _selectedCountry = country;
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _submitPhone() async {
    if (_phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال رقم الهاتف لاستكمال التسجيل')),
      );
      return;
    }

    final fullNumber = "${_selectedCountry['code']} ${_phoneController.text.trim()}";
    await SessionManager.login(phone: fullNumber);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Row(
          children: [
            const Icon(Icons.mark_chat_read_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تم إرسال رسالة الترحيبية على رسائل الهاتف والواتساب إلى ($fullNumber) بنجاح 📱💬',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const ChatScreen(isGuest: false),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // اللوجو (التاج) في منتصف أعلى الشاشة
              const Center(child: LogoWidget()),
              const SizedBox(height: 25),

              const Text(
                'المتابعة باستخدام رقم الهاتف',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'أدخل رقم هاتفك لتلقي رمز التحقق وسنرسل لك رسالة ترحيبية فورية.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 35),

              // مربع اختيار الدولة مع السهم ورقم الهاتف
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                  color: const Color(0xFFF8F9FA),
                ),
                child: Row(
                  children: [
                    // زر قائمة الدول مع السهم
                    InkWell(
                      onTap: _showCountryPicker,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              _selectedCountry["code"]!,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedCountry["flag"]!,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 30,
                      child: VerticalDivider(width: 20, thickness: 1, color: Colors.grey),
                    ),

                    // حقل كتابة رقم الهاتف
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          hintText: 'رقم الهاتف...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // زر المتابعة
              ElevatedButton(
                onPressed: _submitPhone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'المتابعة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // شروط الاستخدام
              Text(
                'بمتابعتك فإنك توافق على شروط الاستخدام وسياسة الخصوصية الخاصة بـ NOVATREX AI',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
