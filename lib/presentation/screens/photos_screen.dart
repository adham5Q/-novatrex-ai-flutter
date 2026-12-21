import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/media_saver_sharer.dart';

class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key});

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> {
  // التبويب النشط: 0 = الصور، 1 = القوالب
  int _selectedTabIndex = 0;

  // قائمة الصور والأنماط المعمولة بالذكاء الاصطناعي (AI)
  final List<Map<String, String>> _aiPhotos = [
    {
      "title": "بورتريه كوانتمي سينمائي",
      "tag": "AI Art",
      "imageUrl": "https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=500&auto=format&fit=crop",
    },
    {
      "title": "شخصية ثلاثية الأبعاد 3D",
      "tag": "AI Avatar",
      "imageUrl": "https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=500&auto=format&fit=crop",
    },
    {
      "title": "مدينة نيليّة مستقبلية",
      "tag": "Cyberpunk",
      "imageUrl": "https://images.unsplash.com/photo-1578632767115-351597cf2477?w=500&auto=format&fit=crop",
    },
    {
      "title": "لوحة زيتية كلاسيكية",
      "tag": "Oil Painting",
      "imageUrl": "https://images.unsplash.com/photo-1579783902614-a3fb3927b675?w=500&auto=format&fit=crop",
    },
    {
      "title": "خلفية زجاجية مضيئة",
      "tag": "Abstract Glass",
      "imageUrl": "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=500&auto=format&fit=crop",
    },
    {
      "title": "فن الواقع الافتراضي",
      "tag": "VR Concept",
      "imageUrl": "https://images.unsplash.com/photo-1534447677768-be436bb09401?w=500&auto=format&fit=crop",
    },
  ];

  // قائمة القوالب الجاهزة للذكاء الاصطناعي
  final List<Map<String, String>> _templates = [
    {
      "title": "قالب السيرة الذاتية الذكية",
      "tag": "Business",
      "imageUrl": "https://images.unsplash.com/photo-1586281380349-632531db7ed4?w=500&auto=format&fit=crop",
    },
    {
      "title": "قالب غلاف مجلة احترافية",
      "tag": "Fashion",
      "imageUrl": "https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=500&auto=format&fit=crop",
    },
    {
      "title": "قالب ملصق إعلاني مبتكر",
      "tag": "Marketing",
      "imageUrl": "https://images.unsplash.com/photo-1626785774573-4b799315345d?w=500&auto=format&fit=crop",
    },
  ];

  // دالة تحاكي اختيار صورة المستخدم ودمجها بـ AI
  void _openImageGeneratorModal(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isProcessing = false;
        bool isDone = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 15),

                  Text(
                    item["title"]!,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'اختر صورتك لدمجها تلقائياً بواسطة الذكاء الاصطناعي AI',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // عرض صورة القالب / النمط
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.network(
                            item["imageUrl"]!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                child: const Center(
                                  child: Icon(Icons.auto_awesome, size: 60, color: AppColors.primary),
                                ),
                              );
                            },
                          ),
                          if (isProcessing)
                            Container(
                              color: Colors.black54,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(color: Colors.white),
                                  SizedBox(height: 15),
                                  Text(
                                    'جاري معالجة صورتك بالذكاء الاصطناعي...',
                                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          if (isDone)
                            Container(
                              color: Colors.black26,
                              alignment: Alignment.topRight,
                              padding: const EdgeInsets.all(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.white, size: 16),
                                    SizedBox(width: 5),
                                    Text('تم الإنشاء بنجاح ✨', style: TextStyle(color: Colors.white, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // أزرار العمليات
                  if (!isProcessing && !isDone)
                    ElevatedButton.icon(
                      onPressed: () {
                        setModalState(() {
                          isProcessing = true;
                        });
                        Future.delayed(const Duration(seconds: 3), () {
                          if (mounted) {
                            setModalState(() {
                              isProcessing = false;
                              isDone = true;
                            });
                          }
                        });
                      },
                      icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white),
                      label: const Text(
                        'إضافة صورتك وتطبيق AI',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    )
                  else if (isDone)
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  MediaSaverSharer.saveImage(context, item["title"]!);
                                },
                                icon: const Icon(Icons.download_rounded, color: Colors.white),
                                label: const Text('حفظ الصورة', style: TextStyle(color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  minimumSize: const Size(0, 50),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  MediaSaverSharer.shareContent(context, title: item["title"]!, type: "image");
                                },
                                icon: const Icon(Icons.share_rounded, color: Colors.white),
                                label: const Text('مشاركة', style: TextStyle(color: Colors.white)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  minimumSize: const Size(0, 50),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () {
                            setModalState(() {
                              isDone = false;
                            });
                          },
                          icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
                          label: const Text('تجربة صورة أخرى', style: TextStyle(color: AppColors.primary)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 45),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentList = _selectedTabIndex == 0 ? _aiPhotos : _templates;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 1. الشريط العلوي: اسم الصفحة في المنتصف، وسهم الرجوع السماوي على اليمين لصفحة الشات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // اسم الصفحة في المنتصف بالضبط
                  const Text(
                    'الصور',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  // سهم الرجوع السماوي على يمين الصفحة
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded, // سهم الاتجاه لليمين في اللغات العربية للرجوع
                        color: AppColors.primary, // اللون السماوي
                        size: 24,
                      ),
                      onPressed: () => Navigator.pop(context), // الرجوع لصفحة الشات
                      tooltip: 'الرجوع للشات',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // 2. التبويبات بمسافة طبيعية على اليمين: "الصور" و "القوالب"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start, // المحاذاة لليمين بمسافة طبيعية
                children: [
                  _buildTabChip(title: 'الصور', index: 0),
                  const SizedBox(width: 15), // مسافة طبيعية بين الكلمتين
                  _buildTabChip(title: 'القوالب', index: 1),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 3. شبكة صور الذكاء الاصطناعي القادمة من النت
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.8,
                ),
                itemCount: currentList.length,
                itemBuilder: (context, index) {
                  final item = currentList[index];
                  return GestureDetector(
                    onTap: () => _openImageGeneratorModal(item),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              item["imageUrl"]!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  child: const Icon(Icons.image, size: 50, color: AppColors.primary),
                                );
                              },
                            ),

                            // تدرج لوني أسفل الكارت لإبراز النص
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withValues(alpha: 0.8),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item["tag"]!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item["title"]!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // كود تصميم التبويب (الصور / القوالب)
  Widget _buildTabChip({required String title, required int index}) {
    final bool isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
