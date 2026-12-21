import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/app_colors.dart';
import '../widgets/chat_bubble.dart';
import 'photos_screen.dart';
import 'library_screen.dart';
import 'welcome_screen.dart';
import '../../core/safety_guardrails.dart';
import '../../core/session_manager.dart';
import '../../services/ai_orchestrator.dart';
import '../widgets/tools_drawer_sheet.dart';
import 'privacy_security_settings_screen.dart';

class ChatScreen extends StatefulWidget {
  final bool isGuest;
  final String? welcomeMessage;

  const ChatScreen({
    super.key,
    this.isGuest = false,
    this.welcomeMessage,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // [قاعدة]: لما تشوف "TextEditingController" اعرف إن ده "الحارس والمتحكم" في الكلام اللي اليوزر بيكتبه في خانة الكتابة
  final TextEditingController _controller = TextEditingController();

  // [قاعدة]: لما تشوف "List<Map<...>>" اعرف إن دي "قائمة أو دفتر" بنخزن جواه كل الرسايل اللي دارت في الشات بالترتيب
  final List<Map<String, String>> _messages = [
    {"role": "ai", "content": "أهلاً بك! أنا NOVATREX AI، مساعدك الذكي، موجود هنا علشان أساعدك في أي حاجة تحتاجها."}
  ];

  // قائمة الشاتات المحفوظة (تبدأ فارغة ويضاف إليها عند حفظ أي محادثة)
  final List<Map<String, dynamic>> _savedChats = [];

  // نص البحث الحالي في المحادثة
  String _searchQuery = '';

  // قائمة الملفات التي تم تحميلها
  final List<Map<String, String>> _downloadedFiles = [
    {"name": "تقرير الذكاء الاصطناعي.pdf", "size": "2.4 MB • تم التحميل مؤخراً", "type": "pdf"},
    {"name": "صورة تصميم كوانتمي.png", "size": "1.1 MB • تم التحميل مؤخراً", "type": "image"},
    {"name": "ملف تحليل البيانات.docx", "size": "3.5 MB • تم التحميل مؤخراً", "type": "doc"},
  ];

  // قائمة الرسائل المفلترة للبحث
  List<Map<String, String>> get _displayedMessages {
    if (_searchQuery.trim().isEmpty) {
      return _messages;
    }
    final query = _searchQuery.trim().toLowerCase();
    return _messages.where((msg) {
      return msg["content"]!.toLowerCase().contains(query);
    }).toList();
  }

  // حالة المؤشر ثلاث نقاط للكتابة والبحث
  bool _isAiTyping = false;

  // حالة الميكروفون لتحويل الصوت لكلام (Speech to Text) ومحرك نطق الصوت (Text to Speech)
  bool _isListening = false;
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  // أداة اختيار الصور من الهواتف
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
    _initSpeech();

    if (widget.welcomeMessage != null) {
      _messages.clear();
      _messages.add({"role": "ai", "content": widget.welcomeMessage!});
    } else if (widget.isGuest) {
      _messages.clear();
      _messages.add({
        "role": "ai",
        "content": "لا أجيد الرد في الوقت الحالي، قم بتسجيل الدخول سأقوم بالرد فوراً 🔒"
      });
    }
  }

  // تهيئة محرك تحويل الصوت إلى كلام (Speech to Text)
  void _initSpeech() async {
    try {
      await _speechToText.initialize(
        onError: (val) {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
          }
        },
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            if (mounted) {
              setState(() {
                _isListening = false;
              });
            }
          }
        },
      );
    } catch (_) {}
  }

  // دالة نطق الرد الصوتي للبوت المتحدث
  void _speakResponse(String text) async {
    try {
      await _flutterTts.setLanguage("ar");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.speak(text);
    } catch (_) {}
  }

  // دالة حفظ الشات الحالي
  void _saveCurrentChat() {
    final newTitle = _messages.length > 1
        ? _messages[1]["content"]!
        : "دردشة جديدة ${_savedChats.length + 1}";
    final cleanTitle = newTitle.length > 25 ? "${newTitle.substring(0, 25)}..." : newTitle;

    setState(() {
      _savedChats.insert(0, {
        "id": DateTime.now().millisecondsSinceEpoch,
        "title": cleanTitle,
        "isPinned": false,
        "date": "اليوم",
        "messages": List<Map<String, String>>.from(_messages),
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ هذه الدردشة في القائمة الجانبية بنجاح 💾'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // دالة فتح خيارات الشات المحفوظ (تثبيت - إعادة تسمية - حذف)
  void _openSavedChatOptionsModal(Map<String, dynamic> chat) {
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
              Container(
                width: 35,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 15),

              Text(
                chat["title"] as String,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Divider(height: 20),

              // 1. تثبيت
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF8F9FA),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    chat["isPinned"] == true ? Icons.push_pin : Icons.push_pin_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: Text(
                  chat["isPinned"] == true ? 'إلغاء التثبيت' : 'تثبيت',
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    chat["isPinned"] = !(chat["isPinned"] == true);
                    _savedChats.sort((a, b) {
                      if (a["isPinned"] == b["isPinned"]) return 0;
                      return a["isPinned"] == true ? -1 : 1;
                    });
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(chat["isPinned"] == true ? 'تم تثبيت الدردشة للأعلى 📌' : 'تم إلغاء تثبيت الدردشة'),
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),

              // 2. إعادة تسمية
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF8F9FA),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.edit_rounded, color: AppColors.primary, size: 20),
                ),
                title: const Text(
                  'إعادة تسمية',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showRenameChatDialog(chat);
                },
              ),

              const SizedBox(height: 8),

              // 3. حذف
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                tileColor: const Color(0xFFF8F9FA),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                ),
                title: const Text(
                  'حذف',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _savedChats.removeWhere((item) => item["id"] == chat["id"]);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم حذف الدردشة بنجاح 🗑️')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // نافذة تعديل اسم الشات
  void _showRenameChatDialog(Map<String, dynamic> chat) {
    final TextEditingController renameController = TextEditingController(text: chat["title"]);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('إعادة تسمية الدردشة', textAlign: TextAlign.right, style: TextStyle(color: AppColors.primary, fontSize: 18)),
          content: TextField(
            controller: renameController,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: 'ادخل الاسم الجديد...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (renameController.text.trim().isNotEmpty) {
                  setState(() {
                    chat["title"] = renameController.text.trim();
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تعديل اسم الدردشة بنجاح ✏️')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('حفظ', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // 1. فتح كاميرا الهاتف الشخصية مباشرة
  Future<void> _pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _messages.add({"role": "user", "content": "📸 تم إرفاق صورة من الكاميرا"});
          _messages.add({"role": "ai", "content": "تم استقبال الصورة من الكاميرا بنجاح! جاري تحليلها بواسطة NOVAX AI..."});
        });
      }
    } catch (_) {
      // إغلاق هادئ
    }
  }

  // 2. فتح الصور التي على جهاز الهاتف المحمول مباشرة
  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _messages.add({"role": "user", "content": "🖼️ صورة مرفقة: ${image.name}"});
          _messages.add({"role": "ai", "content": "تم رفع الصورة للشات بنجاح! يمكنني مساعدتك في تحليلها الآن ✨"});
        });
      }
    } catch (_) {
      // إغلاق هادئ
    }
  }

  // 3. فتح ملفات جهاز الهاتف المحمول مباشرة
  Future<void> _pickFile() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.isNotEmpty) {
        final fileName = result.files.first.name;
        setState(() {
          _messages.add({"role": "user", "content": "📄 ملف مرفق: $fileName"});
          _messages.add({"role": "ai", "content": "تم اختيار الملف ($fileName) وقراءته بواسطة الذكاء الاصطناعي بنجاح 📑"});
        });
      }
    } catch (_) {
      // إغلاق هادئ
    }
  }

  // 4. فتح الشريط الصغير للمكونات الإضافية (Thinki - تعليم - Visualize)
  void _openComponentsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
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
              Container(
                width: 35,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 15),

              // الثلاث مكونات الطولية: Thinki، تعليم، Visualize
              _buildComponentItem(
                icon: Icons.auto_awesome_rounded,
                title: 'Thinki',
                subtitle: 'نمط التفكير والتحليل التكتيكي العميق',
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _controller.text = '💡 Thinki: ';
                    _controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: _controller.text.length),
                    );
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildComponentItem(
                icon: Icons.school_rounded,
                title: 'تعليم',
                subtitle: 'نمط الشرح والدراسة التعليمية التفاعلية',
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _controller.text = '📚 تعليم: ';
                    _controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: _controller.text.length),
                    );
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildComponentItem(
                icon: Icons.remove_red_eye_rounded,
                title: 'Visualize',
                subtitle: 'تجسيد الصورة والأفكار بصرياً',
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _controller.text = '🎨 Visualize: ';
                    _controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: _controller.text.length),
                    );
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // 5. نافذة الإملاء الصوتي التفاعلي الذكي
  void _openVoiceDictationModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),

              // موجات أجهزة الصوت التفاعلية
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.1),
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 15),

              const Text(
                '🎙️ الإملاء الصوتي المباشر',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 5),
              Text(
                'تحدث بصوتك أو اختر جملة صوتية سريعة لتحويلها فوراً لنص متبوع بسهم الإرسال',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 20),

              // خيارات الإملاء السريع
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _buildVoiceSampleChip('أهلاً NOVAX AI، كيف يمكنك مساعدتي اليوم؟'),
                  _buildVoiceSampleChip('صمم لي صورة بالذكاء الاصطناعي 🎨'),
                  _buildVoiceSampleChip('أعطني خطة عمل مبتكرة 💡'),
                  _buildVoiceSampleChip('اكتب لي كود برمجي احترافي 💻'),
                ],
              ),

              const SizedBox(height: 25),

              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
                label: const Text('تم الإملاء والتجهيز للإرسال', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVoiceSampleChip(String text) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _controller.text = text;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // دالة تنفيذ البحث الفوري في المحادثة
  void _executeSearch(String query) {
    if (query.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء كتابة كلمة للبحث عنها 🔍')),
      );
      return;
    }

    final trimmedQuery = query.trim();
    final lower = trimmedQuery.toLowerCase();
    final matches = _messages.where((msg) => msg["content"]!.toLowerCase().contains(lower)).toList();

    setState(() {
      _searchQuery = trimmedQuery;
    });

    if (matches.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم العثور على (${matches.length}) نتيجة لـ "$trimmedQuery" ✨'),
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لم يتم العثور على أي نتائج لـ "$trimmedQuery" ❌'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // 6. دالة فتح شريط البحث الصغير في المحادثة مع زر "حفظ هذه الدردشة" أول شيء
  void _openSearchInChatModal() {
    final TextEditingController searchController = TextEditingController(text: _searchQuery);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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

              // أول حاجة: زر "حفظ هذه الدردشة"
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _saveCurrentChat();
                },
                icon: const Icon(Icons.bookmark_add_rounded, color: Colors.white),
                label: const Text(
                  'حفظ هذه الدردشة',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // شريط البحث الصغير في المحادثة مع زر البحث الفوري
              TextField(
                controller: searchController,
                textAlign: TextAlign.right,
                onSubmitted: (val) {
                  Navigator.pop(context);
                  _executeSearch(val);
                },
                decoration: InputDecoration(
                  hintText: 'ادخل الكلمة ثم اضغط على علامة البحث 🔍...',
                  prefixIcon: IconButton(
                    icon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 24),
                    onPressed: () {
                      Navigator.pop(context);
                      _executeSearch(searchController.text);
                    },
                    tooltip: 'بحث فوراً',
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 7. دالة إظهار الملفات التي تم تحميلها مع خيار الحذف الفوري
  void _openDownloadedFilesModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_downloadedFiles.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Text(
                        'الملفات التي تم تحميلها',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  if (_downloadedFiles.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 25),
                      child: Text(
                        'لا توجد ملفات محملة حالياً 📭',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _downloadedFiles.length,
                        itemBuilder: (context, index) {
                          final file = _downloadedFiles[index];
                          final isPdf = file["type"] == "pdf";

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            elevation: 0,
                            color: const Color(0xFFF8F9FA),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              leading: TextButton.icon(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                ),
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                label: const Text(
                                  'حذف',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: () {
                                  final removedName = file["name"]!;
                                  setModalState(() {
                                    _downloadedFiles.removeAt(index);
                                  });
                                  setState(() {});
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تم حذف "$removedName" بنجاح 🗑️'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                              title: Text(
                                file["name"]!,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                file["size"]!,
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                              trailing: Icon(
                                isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                                color: isPdf ? Colors.redAccent : AppColors.primary,
                                size: 22,
                              ),
                              onTap: () {
                                Navigator.pop(context); // إغلاق النافذة السفلية

                                final fileName = file["name"]!;
                                final fileType = file["type"]!;

                                String contentText = '';
                                if (fileType == "pdf") {
                                  contentText = "📑 محتوى ملف \"$fileName\":\n"
                                      "────────────────────────\n"
                                      "• العنوان: التقرير الفني الشامل لأنظمة الذكاء الاصطناعي.\n"
                                      "• الملخص: يتضمن نتائج الاختبارات الرقمية وخوارزميات NOVATREX AI البصرية.\n"
                                      "• التوصيات: تم القراءة والتحليل بنجاح وجاهز لاستخراج البيانات.";
                                } else if (fileType == "image") {
                                  contentText = "🎨 معاينة صورة \"$fileName\":\n"
                                      "────────────────────────\n"
                                      "• الأبعاد والوضوح: 1080x1080 عالي الدقة.\n"
                                      "• الوصف البصري: تصميم جرافيك كوانتمي تم إنشاؤه عبر نمط Visualized بنجاح.";
                                } else {
                                  contentText = "📊 محتوى مستند \"$fileName\":\n"
                                      "────────────────────────\n"
                                      "• النوع: مستند نصوص وتحليل بيانات كوانتمية.\n"
                                      "• حالة القراءة: تم استخراج النص والبيانات بالكامل بواسطة الذكاء الاصطناعي.";
                                }

                                setState(() {
                                  _searchQuery = ''; // إلغاء أي فلتر بحث لضمان ظهور الملف في المحادثة
                                  _messages.add({
                                    "role": "user",
                                    "content": "📂 فتح ومعاينة ملف: $fileName",
                                  });
                                  _messages.add({
                                    "role": "ai",
                                    "content": contentText,
                                  });
                                });
                              },
                            ),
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

  Widget _buildComponentItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      tileColor: const Color(0xFFF8F9FA),
      trailing: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
      onTap: onTap,
    );
  }

  // دالة إرسال الرسالة النصية والمعالجة الذكية مع فحص سياسات الأمان
  void _sendMessage({bool isExecuteMode = false}) {
    final text = _controller.text.trim();
    if (text.isEmpty) return; // لو الكلام فاضي اخرج ومتعملش حاجة

    if (widget.isGuest) {
      setState(() {
        _messages.add({"role": "user", "content": text});
        _messages.add({
          "role": "ai",
          "content": "لا أجيد الرد في الوقت الحالي، قم بتسجيل الدخول سأقوم بالرد فوراً 🔒"
        });
        _controller.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('قم بتسجيل الدخول سأقوم بالرد فوراً 🔒'),
          action: SnackBarAction(
            label: 'تسجيل الدخول',
            textColor: Colors.amber,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                (route) => false,
              );
            },
          ),
        ),
      );
      return;
    }

    // 1. التثبت الصارم من السياسات والأمان ومنع المواضيع السياسية والعسكرية والحروب
    if (SafetyGuardrails.containsForbiddenTopic(text)) {
      setState(() {
        _messages.add({"role": "user", "content": text});
        _messages.add({"role": "ai", "content": SafetyGuardrails.forbiddenTopicRefusal});
        _controller.clear();
      });
      return;
    }

    // 2. معالجة المحادثة وتفعيل الثلاث نقاط الحركة مثل مسنجر قبل إظهار الإجابة المباشرة
    setState(() {
      _messages.add({"role": "user", "content": text});
      _isAiTyping = true;
      _controller.clear();
    });

    AIOrchestrator.processGoal(text, history: _messages, isExecuteMode: isExecuteMode).then((result) {
      if (!mounted) return;
      setState(() {
        _isAiTyping = false;
        _messages.add({"role": "ai", "content": result["output"] as String});
      });
    });
  }

  @override
  void dispose() {
    try {
      _speechToText.stop();
      _flutterTts.stop();
    } catch (_) {}
    _controller.dispose();
    super.dispose();
  }

  // 1. دالة المايك الصغير (تحويل الصوت لكلام - Speech to Text) الحقيقية
  void _toggleListening() async {
    if (_isListening) {
      try {
        await _speechToText.stop();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنهاء الاستماع بنجاح 🎙️'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      bool initialized = false;
      try {
        initialized = await _speechToText.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              if (mounted) {
                setState(() {
                  _isListening = false;
                });
              }
            }
          },
        );
      } catch (_) {
        initialized = false;
      }

      if (initialized) {
        if (!mounted) return;
        setState(() {
          _isListening = true;
        });

        // البحث التلقائي عن حزمة اللغة العربية المتاحة في جهاز المستخدم
        String selectedLocale = 'ar_SA';
        try {
          final locales = await _speechToText.locales();
          for (var l in locales) {
            if (l.localeId.toLowerCase().startsWith('ar')) {
              selectedLocale = l.localeId;
              break;
            }
          }
        } catch (_) {}

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎙️ جاري الاستماع باللغة العربية... تحدث الآن وسيتحول صوتك لكلام'),
            duration: Duration(seconds: 3),
          ),
        );
        try {
          await _speechToText.listen(
            listenOptions: SpeechListenOptions(
              localeId: selectedLocale,
              listenFor: const Duration(seconds: 40),
              pauseFor: const Duration(seconds: 3),
              cancelOnError: false,
              partialResults: true,
              listenMode: ListenMode.dictation,
            ),
            onResult: (result) {
              if (mounted) {
                setState(() {
                  _controller.text = result.recognizedWords;
                  _controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: _controller.text.length),
                  );
                  if (result.finalResult) {
                    _isListening = false;
                  }
                });
              }
            },
          );
        } catch (_) {
          if (mounted) {
            setState(() => _isListening = false);
            _openVoiceDictationModal();
          }
        }
      } else {
        if (mounted) {
          _openVoiceDictationModal();
        }
      }
    }
  }

  // 2. دالة فتح البوت الصوتي التفاعلي (موجات الصوت - Voice Bot)
  void _openVoiceBot() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.55,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 30),

              // عنوان البوت الصوتي
              const Text(
                'NOVAX VOICE BOT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'تحدث مباشرة مع البوت الصوتي',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 40),

              // شكل موجات صوتية تفاعلية للذكاء الاصطناعي
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  const replyText = "أهلاً بك! تم تحويل سؤالك وإجابتك بالصورة والنص والرد الصوتي المباشر بنجاح ✨";
                  setState(() {
                    _messages.add({"role": "user", "content": "🎙️ سؤال صوتي للمتحدث الذكي"});
                    _messages.add({"role": "ai", "content": replyText});
                  });
                  _speakResponse(replyText); // رد صوتي منطوق فوري!
                },
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 25,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    size: 70,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // زر بدء المحادثة المباشرة وتجربة السؤال الصوتي
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  const replyText = "تم تحويل واستخراج الصورة المطلوبة مع النطق الصوتي المباشر بنجاح ✨";
                  setState(() {
                    _messages.add({"role": "user", "content": "🎙️ سؤال صوتي: صمم لي صورة بالذكاء الاصطناعي"});
                    _messages.add({"role": "ai", "content": replyText});
                  });
                  _speakResponse(replyText); // رد صوتي مسموع مباشر
                },
                icon: const Icon(Icons.mic_rounded, color: Colors.white),
                label: const Text('اضغط والتحدث مع البوت الآن', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
              ),

              const SizedBox(height: 15),

              // زر إنهاء المكالمة / المحادثة الصوتية
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.call_end, color: Colors.redAccent),
                label: const Text(
                  'إنهاء المحادثة',
                  style: TextStyle(color: Colors.redAccent, fontSize: 15),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 3. دالة فتح قائمة التاج الملكي
  void _openCrownMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // مقبض النافذة
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 15),

              // عناصر القائمة بالترتيب والتخصيص المطلوب بالضبط
              _buildCrownMenuItem(Icons.camera_alt_rounded, 'الكاميرا', () {
                Navigator.pop(context);
                _pickFromCamera(); // 1. فتح كاميرا الهاتف مباشرة
              }),
              const SizedBox(height: 10),
              _buildCrownMenuItem(Icons.photo_library_rounded, 'الصور', () {
                Navigator.pop(context);
                _pickFromGallery(); // 2. فتح صور جهاز الهاتف المحمول مباشرة
              }),
              const SizedBox(height: 10),
              _buildCrownMenuItem(Icons.attach_file_rounded, 'ملفات', () {
                Navigator.pop(context);
                _pickFile(); // 3. فتح ملفات جهاز الهاتف المحمول مباشرة
              }),
              const SizedBox(height: 10),
              _buildCrownMenuItem(Icons.extension_rounded, 'مكونات إضافية', () {
                Navigator.pop(context);
                _openComponentsSheet(); // 4. فتح شريط المكونات الصغير
              }),
              const SizedBox(height: 10),
              _buildCrownMenuItem(Icons.psychology_rounded, 'فكرة بعمق 🧠', () {
                Navigator.pop(context);
                // ينزل المخ تلقائياً في شريط الكتابة لتكتب بجانبه وتضغط إرسال
                setState(() {
                  _controller.text = '🧠 ';
                  _controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: _controller.text.length),
                  );
                });
              }),
            ],
          ),
        );
      },
    );
  }

  // قائمة الدردشات المحفوظة بشكل رأسي تحت قسم الإعدادات في القائمة الجانبية
  Widget _buildVerticalSavedChatsList() {
    if (_savedChats.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Center(
          child: Text(
            'لا توجد دردشات محفوظة حالياً',
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      itemCount: _savedChats.length,
      itemBuilder: (context, index) {
        final chat = _savedChats[index];
        final bool isPinned = chat["isPinned"] == true;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isPinned ? AppColors.primary.withValues(alpha: 0.08) : const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPinned ? AppColors.primary : AppColors.primary.withValues(alpha: 0.2),
              width: isPinned ? 1.5 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.pop(context); // غلق القائمة الجانبية
                setState(() {
                  _searchQuery = '';
                  _messages.clear();
                  final List<dynamic> loadedMsgs = chat["messages"] as List<dynamic>;
                  for (var m in loadedMsgs) {
                    _messages.add(Map<String, String>.from(m as Map));
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم فتح "${chat['title']}" ✨')),
                );
              },
              onLongPress: () {
                Navigator.pop(context);
                _openSavedChatOptionsModal(chat);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    // 1. زر الثلاث نقاط على شمال كل شات بيفتح شريط أدوات الخيارات (التثبيت - إعادة التسمية - حذف)
                    PopupMenuButton<String>(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.more_vert_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                      tooltip: 'خيارات الدردشة',
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      color: Colors.white,
                      elevation: 6,
                      onSelected: (value) {
                        if (value == 'pin') {
                          setState(() {
                            chat["isPinned"] = !(chat["isPinned"] == true);
                            _savedChats.sort((a, b) {
                              if (a["isPinned"] == b["isPinned"]) return 0;
                              return a["isPinned"] == true ? -1 : 1;
                            });
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                chat["isPinned"] == true
                                    ? 'تم تثبيت الدردشة للأعلى 📌'
                                    : 'تم إلغاء تثبيت الدردشة',
                              ),
                            ),
                          );
                        } else if (value == 'rename') {
                          _showRenameChatDialog(chat);
                        } else if (value == 'delete') {
                          setState(() {
                            _savedChats.removeWhere((item) => item["id"] == chat["id"]);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم حذف الدردشة بنجاح 🗑️')),
                          );
                        }
                      },
                      itemBuilder: (BuildContext context) => [
                        // 1. التثبيت
                        PopupMenuItem<String>(
                          value: 'pin',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                chat["isPinned"] == true ? 'إلغاء التثبيت' : 'التثبيت',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Icon(
                                chat["isPinned"] == true
                                    ? Icons.push_pin_rounded
                                    : Icons.push_pin_outlined,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        // 2. إعادة التسمية
                        const PopupMenuItem<String>(
                          value: 'rename',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'إعادة التسمية',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(
                                Icons.edit_rounded,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                        // 3. حذف
                        const PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                'حذف',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.redAccent,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.redAccent,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // عنوان الشات وأيقونة التثبيت/العلامة على اليمين
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              chat["title"] as String,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isPinned ? FontWeight.bold : FontWeight.w600,
                                color: isPinned ? AppColors.primary : Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isPinned)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.push_pin_rounded, color: AppColors.primary, size: 14),
                            ),
                          const Icon(Icons.bookmark_rounded, color: AppColors.primary, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCrownMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      tileColor: const Color(0xFFF8F9FA),
      trailing: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey, // ربط السلك بالصفحة
      // [قاعدة]: القائمة الجانبية تظهر فقط للمستخدمين المسجلين وتختفي في وضع التخطي
      endDrawer: widget.isGuest
          ? null
          : Drawer(
              child: Container(
          color: Colors.white,
          child: ListView(
            padding: const EdgeInsets.only(top: 60, bottom: 20),
            children: [
              // [قاعدة]: رأس القائمة الجانبية (اسم NOVAX AI على اليمين وعلامة البحث على الشمال باللون الأزرق السماوي)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // علامة البحث على الشمال باللون الأزرق السماوي
                    IconButton(
                      icon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('فتح البحث...')),
                        );
                      },
                      tooltip: 'بحث',
                    ),
                    // اسم NOVATREX AI باللون الأزرق السماوي
                    const Text(
                      'NOVATREX AI',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 30, thickness: 1),
              // أدوات طولية في القائمة الجانبية
              _buildDrawerItem(Icons.photo, 'الصور', () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PhotosScreen()),
                );
              }),
              const SizedBox(height: 10),
              _buildDrawerItem(Icons.library_add, 'المكتبة', () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LibraryScreen()),
                );
              }),
              const SizedBox(height: 10),
              _buildDrawerItem(Icons.history, 'السجل', () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('السجل')),
                );
              }),
              const SizedBox(height: 10),
              _buildDrawerItem(Icons.preview, 'معاينة', () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('معاينة')),
                );
              }),
              const SizedBox(height: 10),
              _buildDrawerItem(Icons.settings, 'الإعدادات', () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrivacySecuritySettingsScreen()),
                );
              }),
              const SizedBox(height: 10),
              _buildDrawerItem(Icons.logout_rounded, 'تسجيل الخروج', () {
                Navigator.pop(context);
                SessionManager.logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                  (route) => false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تسجيل الخروج بنجاح 👋')),
                );
              }),

              const Divider(height: 25, thickness: 1),

              // عنوان قسم الدردشات المحفوظة
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_savedChats.length}',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الدردشات المحفوظة',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.bookmark_rounded, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // قائمة الدردشات المحفوظة بشكل رأسي تحت قسم الإعدادات
              _buildVerticalSavedChatsList(),
            ],
          ),
        ),
      ),
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              // ترك مساحة أمان علوية للشعار وزر الـ AI
              const SizedBox(height: 70),

              // شريط نتائج البحث التفاعلي الفوري عند البحث في الشات
              if (_searchQuery.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 20),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        tooltip: 'إلغاء البحث',
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'نتائج البحث عن: "$_searchQuery" (${_displayedMessages.length})',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.search_rounded, color: AppColors.primary, size: 18),
                        ],
                      ),
                    ],
                  ),
                ),

              // [قاعدة]: عرض جميع رسائل المحادثة أو نتائج البحث الفوري
              Expanded(
                child: _displayedMessages.isEmpty && _searchQuery.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 50, color: Colors.grey),
                            const SizedBox(height: 10),
                            Text(
                              'لا توجد نتائج مطابقة لـ "$_searchQuery"',
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _displayedMessages.length + (_isAiTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == _displayedMessages.length && _isAiTyping) {
                            return const MessengerTypingIndicator();
                          }
                          final msg = _displayedMessages[index];
                          return ChatBubble(
                            content: msg["content"]!,
                            isAi: msg["role"] == "ai",
                          );
                        },
                      ),
              ),

              // منطقة الكتابة السفلية الشاملة للمايك والتحدث الصوتي والتاج والأدوات
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // شريط الأدوات المتقدمة السريع وزر "نفّذها 🚀"
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // زر "+ الأدوات" الشامل لـ 18+ أداة ووكيل
                          OutlinedButton.icon(
                            onPressed: () => ToolsDrawerSheet.show(context),
                            icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
                            label: const Text('+ الأدوات', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            ),
                          ),

                          // زر "🚀 نفّذها" لإطلاق المنسق الذكي والوكلاء المتعددين
                          ElevatedButton.icon(
                            onPressed: () => _sendMessage(isExecuteMode: true),
                            icon: const Icon(Icons.rocket_launch_rounded, size: 16, color: Colors.white),
                            label: const Text('🚀 نفّذها', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            ),
                          ),
                        ],
                      ),
                    ),

                    TextField(
                      controller: _controller,
                      textAlign: TextAlign.right,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                    hintText: 'ابدا رحلتك.....',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF0F0F0),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    
                    // الأيقونات اليسارية: المتحدث الصوتي المباشر + المايك الذي يتحول لسهم إرسال
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 4.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 1. المتحدث الصوتي المباشر (على اليسار بجانب المايك في نفس الخانة)
                          IconButton(
                            icon: const Icon(
                              Icons.graphic_eq_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            onPressed: _openVoiceBot,
                            tooltip: 'البوت الصوتي المباشر',
                          ),

                          // 2. المايك الذي يتحول لسهم إرسال تحويل الصوت لكلام
                          IconButton(
                            icon: Icon(
                              _controller.text.trim().isNotEmpty
                                  ? Icons.arrow_upward_rounded
                                  : (_isListening ? Icons.mic : Icons.mic_none),
                              color: _controller.text.trim().isNotEmpty
                                  ? AppColors.primary
                                  : (_isListening ? Colors.red : Colors.grey[700]),
                              size: 22,
                            ),
                            onPressed: () {
                              if (_controller.text.trim().isNotEmpty) {
                                _sendMessage();
                              } else {
                                _toggleListening(); // تشغيل تحويل الصوت لكلام المباشر
                              }
                            },
                            tooltip: _controller.text.trim().isNotEmpty ? 'إرسال الرسالة' : 'تحويل الصوت إلى كلام',
                          ),
                        ],
                      ),
                    ),

                    // [قاعدة]: التاج الملكي منفرد على اليمين (عند الضغط عليه تفتح قائمة المرفقات والمكونات)
                    suffixIcon: GestureDetector(
                      onTap: _openCrownMenu,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 15),
                        child: Text(
                          '♕',
                          style: TextStyle(
                            fontSize: 30,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

          // [زر التلات نقط باللون الأزرق السماوي علي الشمال] (يظهر فقط بعد تسجيل الدخول)
          if (!widget.isGuest)
            Positioned(
              top: 45,
              left: 15,
              child: PopupMenuButton<String>(
                icon: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.more_vert_rounded, // تلات نقط
                    color: AppColors.primary, // اللون السماوي
                    size: 26,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'save_chat':
                      _saveCurrentChat();
                      break;
                    case 'new_chat':
                      if (_messages.length > 1) {
                        _saveCurrentChat();
                      }
                      setState(() {
                        _messages.clear();
                        _messages.add({"role": "ai", "content": "أهلاً بك! أنا NOVATREX AI، مساعدك الذكي، موجود هنا علشان أساعدك في أي حاجة تحتاجها."});
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم حفظ الدردشة السابقة وبدء دردشة جديدة ✨')),
                      );
                      break;
                    case 'downloaded_files':
                      _openDownloadedFilesModal();
                      break;
                    case 'search_chat':
                      _openSearchInChatModal();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  // 1. حفظ الدردشة (أول حاجة بناءً على طلبك)
                  const PopupMenuItem(
                    value: 'save_chat',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('حفظ الدردشة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Icon(Icons.bookmark_add_rounded, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                  // 2. دردشة جديدة
                  const PopupMenuItem(
                    value: 'new_chat',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('دردشة جديدة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Icon(Icons.add_comment_rounded, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                  // 3. ملفات التي تم تحميلها
                  const PopupMenuItem(
                    value: 'downloaded_files',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('ملفات التي تم تحميلها', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Icon(Icons.download_for_offline_rounded, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                  // 4. البحث في الدردشة
                  const PopupMenuItem(
                    value: 'search_chat',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('البحث في الدردشة', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // [قاعدة]: زر الـ AI المضيء باللون الأزرق السماوي (يظهر فقط بعد تسجيل الدخول)
          if (!widget.isGuest)
            Positioned(
              top: 45,
              right: 15,
              child: GestureDetector(
                onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'A͜͡I͜͡',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),

          if (widget.isGuest)
            Positioned(
              top: 45,
              left: 70,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.login_rounded, size: 16, color: Colors.white),
                label: const Text(
                  'تسجيل الدخول',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // [قاعدة]: دالة مساعدة لرسم عناصر القائمة الجانبية بشكل منظم ومنسق
  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      trailing: Icon(icon, color: AppColors.primary), // الأيقونة على اليمين
      title: Text(
        title,
        textAlign: TextAlign.right, // النص محاذي لليمين
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}

// أداة الثلاث نقاط المتحركة مثل مسنجر قبل عرض الرد المباشر
class MessengerTypingIndicator extends StatefulWidget {
  const MessengerTypingIndicator({super.key});

  @override
  State<MessengerTypingIndicator> createState() => _MessengerTypingIndicatorState();
}

class _MessengerTypingIndicatorState extends State<MessengerTypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final double opacity = ((_controller.value - (index * 0.2)) % 1.0).clamp(0.2, 1.0);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: Opacity(
                    opacity: opacity,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
