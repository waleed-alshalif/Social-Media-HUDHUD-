import 'package:flutter/material.dart';
import 'package:hudhud/features/setting/presentation/views/widgets/block_view_body.dart';

class BlockView extends StatelessWidget {
  const BlockView({super.key});

static const routeName = 'block_view';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: BlockViewBody()),
    );
  }
}