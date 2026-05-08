import 'package:flutter/material.dart';
import 'category_item.dart';
import 'package:hudhud/core/utils/app_images.dart';

class CustomCategoryList extends StatefulWidget {
  const CustomCategoryList({super.key});

  @override
  State<CustomCategoryList> createState() => _CustomCategoryListState();
}

class _CustomCategoryListState extends State<CustomCategoryList> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> categories = [
    {'label': 'الكل', 'icon': Assets.imagesAllTrue},
    // {'label': 'غير مقروءة', 'unread': 32},

    // {
    //   'label': 'مفضلة',
      
    // },
    // {
    //   'label': 'المجموعات',
      
    // },
    // {
    //   'label': 'القنوات',
      
    // },
    // {
    //   'label': 'المجموعات',
     
    // },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16,),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.only(right: 8),
            scrollDirection: Axis.horizontal,
        
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final item = categories[index];
              return CategoryItem(
                label: item['label'],
                iconPath: item['icon'],
                unreadCount: item['unread'],
                isActive: selectedIndex == index,
                onTap: () {
                  setState(() => selectedIndex = index);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
