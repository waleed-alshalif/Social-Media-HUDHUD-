import 'package:flutter/material.dart';
// import 'package:hudhud/core/widgets/background_shapes.dart';
import 'package:hudhud/features/home/presentation/view/widget/app_bar_home.dart';
import 'package:hudhud/features/home/presentation/view/widget/chat_item_list.dart';
import 'package:hudhud/features/home/presentation/view/widget/custom_category_list.dart';

class HomeViewBody extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  const HomeViewBody({super.key, required this.scaffoldKey});

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  final ScrollController _scrollController = ScrollController();
  bool _showStories = true;
  double _lastOffset = 0;

  @override
  void initState() {
    super.initState();
    // _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final currentOffset = _scrollController.offset;

    if (currentOffset > _lastOffset && currentOffset > 50 && _showStories) {
      setState(() => _showStories = false);
    } else if (currentOffset < _lastOffset &&
        currentOffset <= 50 &&
        !_showStories) {
      setState(() => _showStories = true);
    }

    _lastOffset = currentOffset;
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: false,
          snap: false,
          automaticallyImplyLeading: false,
          expandedHeight: _showStories ? 80 : 80, // it was 220 : 140
          flexibleSpace: AppBarHome(
            showStories: _showStories,
            scaffoldKey: widget.scaffoldKey,
          ),
        ),

        // const Positioned.fill(child: BackgroundShapes()),
        SliverToBoxAdapter(child: const SizedBox(height: 10)),
        SliverToBoxAdapter(child: const CustomCategoryList()),

        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => const ChatItemList(),
            childCount: 1,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
