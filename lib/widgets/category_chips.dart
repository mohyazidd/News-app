import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';

class CategoryChips extends StatelessWidget {
  final NewsController controller = Get.put(NewsController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: controller.categories.map((category) {
            final isSelected =
                controller.selectedCategory.value == category.name;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(
                  category.name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                ),
                selected: isSelected,
                selectedColor: Colors.blue, 
                backgroundColor: Colors.grey[200],
                onSelected: (selected) {
                  if (selected) {
                    controller.selectCategory(category.name);
                  }
                },
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}
