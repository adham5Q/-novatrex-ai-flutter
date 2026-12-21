import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  // التبويب المحدد من الفئات الخمسة: "مقترحة", "المفضلة", "المجلد", "الصور", "الكل"
  int _selectedCategoryIndex = 4; // الافتراضي "الكل"

  // نمط العرض: true = شبكة (Grid), false = قائمة (List)
  bool _isGridView = true;

  // وضع التحديد
  bool _isSelectionMode = false;
  final Set<int> _selectedItemIndices = {};

  // هل نعرض العناصر المحذوفة أم العادية؟
  bool _showDeletedItems = false;

  // فئات التبويب الخمسة المطلوبة بالضبط مع مسافات طبيعية
  final List<String> _categories = [
    "مقترحة",
    "المفضلة",
    "المجلد",
    "الصور",
    "الكل",
  ];

  // بيانات المكتبة المتاحة
  final List<Map<String, dynamic>> _libraryItems = [
    {
      "id": 1,
      "title": "مشروع تحليل البيانات بـ AI",
      "category": "مقترحة",
      "isFavorite": true,
      "icon": Icons.auto_graph_rounded,
      "date": "اليوم 10:30 ص",
      "type": "المجلد",
    },
    {
      "id": 2,
      "title": "صورة تصميم سينمائي ثلاثي الأبعاد",
      "category": "الصور",
      "isFavorite": true,
      "icon": Icons.image_rounded,
      "date": "أمس",
      "type": "الصور",
    },
    {
      "id": 3,
      "title": "مجلد البرمجة والتكود الذكي",
      "category": "المجلد",
      "isFavorite": false,
      "icon": Icons.folder_copy_rounded,
      "date": "منذ يومين",
      "type": "المجلد",
    },
    {
      "id": 4,
      "title": "اقتراحات نماذج ذكية مقترحة",
      "category": "مقترحة",
      "isFavorite": false,
      "icon": Icons.lightbulb_rounded,
      "date": "منذ 3 أيام",
      "type": "مقترحة",
    },
    {
      "id": 5,
      "title": "صورة خلفية المستقبل الكوانتمي",
      "category": "الصور",
      "isFavorite": true,
      "icon": Icons.photo_size_select_actual_rounded,
      "date": "الأسبوع الماضي",
      "type": "الصور",
    },
  ];

  // قائمة العناصر المحذوفة
  final List<Map<String, dynamic>> _deletedItems = [
    {
      "id": 101,
      "title": "محادثة قديمة ملغاة",
      "category": "الكل",
      "isFavorite": false,
      "icon": Icons.delete_outline_rounded,
      "date": "تم الحذف مؤخراً",
      "type": "محذوف",
    },
    {
      "id": 102,
      "title": "ملف صور مؤقت",
      "category": "الصور",
      "isFavorite": false,
      "icon": Icons.delete_sweep_rounded,
      "date": "تم الحذف مؤخراً",
      "type": "محذوف",
    },
  ];

  // تصفية العناصر بناءً على التبويب المختار ووضع المحذوفات
  List<Map<String, dynamic>> get _filteredItems {
    if (_showDeletedItems) {
      return _deletedItems;
    }

    final selectedCategory = _categories[_selectedCategoryIndex];

    if (selectedCategory == "الكل") {
      return _libraryItems;
    } else if (selectedCategory == "المفضلة") {
      return _libraryItems.where((item) => item["isFavorite"] == true).toList();
    } else {
      return _libraryItems.where((item) => item["category"] == selectedCategory || item["type"] == selectedCategory).toList();
    }
  }

  // فتح قائمة التلات نقط
  void _handleMenuSelection(String value) {
    setState(() {
      switch (value) {
        case 'select':
          _isSelectionMode = !_isSelectionMode;
          _selectedItemIndices.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isSelectionMode ? 'تم تفعيل وضع التحديد 🔘' : 'تم إلغاء وضع التحديد'),
              duration: const Duration(seconds: 2),
            ),
          );
          break;
        case 'grid':
          _isGridView = true;
          _showDeletedItems = false;
          break;
        case 'list':
          _isGridView = false;
          _showDeletedItems = false;
          break;
        case 'deleted':
          _showDeletedItems = true;
          _isSelectionMode = false;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('عرض العناصر المحذوفة 🗑️'),
              duration: Duration(seconds: 2),
            ),
          );
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 1. الشريط العلوي: كلمة "المكتبة" في النصف، على يمينها سهم رجوع لصفحة الشات، وعلى شمالها تلات نقط تحت بعض
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // كلمة "المكتبة" فوق في النصف
                  Text(
                    _showDeletedItems ? 'المحذوفة' : 'المكتبة',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  // على يمينها سهم رجوع لصفحة الشات (باللون الأزرق السماوي)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded, // سهم الرجوع لليمين للشات
                        color: AppColors.primary,
                        size: 24,
                      ),
                      onPressed: () {
                        if (_showDeletedItems) {
                          setState(() {
                            _showDeletedItems = false;
                          });
                        } else {
                          Navigator.pop(context); // الرجوع لصفحة الشات
                        }
                      },
                      tooltip: 'الرجوع لصفحة الشات',
                    ),
                  ),

                  // على شمالها تلات نقط تحت بعض (PopupMenu)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded, // تلات نقط تحت بعض
                        color: Colors.black87,
                        size: 26,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: _handleMenuSelection,
                      itemBuilder: (context) => [
                        // 1. تحديد
                        const PopupMenuItem(
                          value: 'select',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('تحديد', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              Icon(Icons.check_box_outlined, color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                        // 2. شبكة
                        const PopupMenuItem(
                          value: 'grid',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('شبكة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              Icon(Icons.grid_view_rounded, color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                        // 3. قائمة
                        const PopupMenuItem(
                          value: 'list',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('قائمة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              Icon(Icons.view_list_rounded, color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                        // 4. المحذوفة
                        const PopupMenuItem(
                          value: 'deleted',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('المحذوفة', style: TextStyle(fontSize: 15, color: Colors.redAccent, fontWeight: FontWeight.w600)),
                              Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // مسافة معقولة لكل الصفحات تحت سهم الرجوع
            const SizedBox(height: 20),

            // 2. شريط الكلمات الفئات تحت سهم الرجوع بمسافة معقولة: "مقترحة", "المفضلة", "المجلد", "الصور", "الكل" مع مسافات طبيعية
            if (!_showDeletedItems)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(_categories.length, (index) {
                    final isSelected = _selectedCategoryIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(left: 12), // مسافة طبيعية بين كل كلمة والثانية
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategoryIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : Colors.grey[300]!,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    )
                                  ]
                                : [],
                          ),
                          child: Text(
                            _categories[index],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

            const SizedBox(height: 15),

            // شريط إشعاري في حالة التحديد أو عرض المحذوفات
            if (_isSelectionMode)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المحدد: ${_selectedItemIndices.length} عنصر',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isSelectionMode = false;
                          _selectedItemIndices.clear();
                        });
                      },
                      child: const Text('إلغاء التحديد', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              ),

            // 3. عرض المحتوى (إما شبكة GridView أو قائمة ListView)
            Expanded(
              child: _filteredItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _showDeletedItems ? Icons.delete_sweep : Icons.folder_open_rounded,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _showDeletedItems ? 'لا توجد عناصر محذوفة' : 'لا توجد عناصر في هذه الفئة',
                            style: TextStyle(color: Colors.grey[600], fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : _isGridView
                      ? GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final isSelected = _selectedItemIndices.contains(index);

                            return GestureDetector(
                              onTap: () {
                                if (_isSelectionMode) {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedItemIndices.remove(index);
                                    } else {
                                      _selectedItemIndices.add(index);
                                    }
                                  });
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('فتح "${item['title']}"')),
                                  );
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: isSelected
                                      ? Border.all(color: AppColors.primary, width: 2)
                                      : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            item["icon"] as IconData,
                                            color: AppColors.primary,
                                            size: 24,
                                          ),
                                        ),
                                        if (_isSelectionMode)
                                          Icon(
                                            isSelected ? Icons.check_circle : Icons.circle_outlined,
                                            color: isSelected ? AppColors.primary : Colors.grey,
                                          )
                                        else
                                          IconButton(
                                            icon: Icon(
                                              item["isFavorite"] == true ? Icons.star_rounded : Icons.star_border_rounded,
                                              color: item["isFavorite"] == true ? Colors.amber : Colors.grey,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                item["isFavorite"] = !(item["isFavorite"] == true);
                                              });
                                            },
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      item["title"]!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      item["date"]!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = _filteredItems[index];
                            final isSelected = _selectedItemIndices.contains(index);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: isSelected ? const BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
                              ),
                              elevation: 2,
                              color: Colors.white,
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(item["icon"] as IconData, color: AppColors.primary),
                                ),
                                title: Text(
                                  item["title"]!,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                subtitle: Text(item["date"]!, style: const TextStyle(fontSize: 12)),
                                trailing: _isSelectionMode
                                    ? Checkbox(
                                        value: isSelected,
                                        activeColor: AppColors.primary,
                                        onChanged: (val) {
                                          setState(() {
                                            if (val == true) {
                                              _selectedItemIndices.add(index);
                                            } else {
                                              _selectedItemIndices.remove(index);
                                            }
                                          });
                                        },
                                      )
                                    : IconButton(
                                        icon: Icon(
                                          item["isFavorite"] == true ? Icons.star_rounded : Icons.star_border_rounded,
                                          color: item["isFavorite"] == true ? Colors.amber : Colors.grey,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            item["isFavorite"] = !(item["isFavorite"] == true);
                                          });
                                        },
                                      ),
                                onTap: () {
                                  if (_isSelectionMode) {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedItemIndices.remove(index);
                                      } else {
                                        _selectedItemIndices.add(index);
                                      }
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('فتح "${item['title']}"')),
                                    );
                                  }
                                },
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
}
