import 'package:flutter/material.dart';
// import 'custom_add_states.dart';
// import 'custom_states.dart';

class StatesListView extends StatelessWidget {
  const StatesListView({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 10,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            // return const CustomAddStates();
            return; 
          } else {
            return;
            // return const CustomStates();
          }
        },
      ),
    );
  }
}
