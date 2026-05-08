import 'package:flutter/material.dart';
import 'package:hudhud/features/home/presentation/view/widget/category_item.dart';

class CustomProfileCategoryList extends StatefulWidget {
  const CustomProfileCategoryList({super.key});

  @override
  State<CustomProfileCategoryList> createState() => _CustomProfileCategoryListState();
}

class _CustomProfileCategoryListState extends State<CustomProfileCategoryList> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> categories = [
    {'label': 'الوسائط', },
    {'label': 'الملفات ', },

    {
      'label': 'الروابط',
      
    },
    {
      'label': 'الاصوات',
      
    },
    {
      'label': 'القنوات',
      
    },
    {
      'label': 'المجموعات',
     
    },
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
