import 'package:flutter/material.dart';
import 'package:hudhud/features/channel/widgets/new_channel_view_body.dart';

class NewChannelView extends StatelessWidget {
  const NewChannelView({super.key});
  static const routeName = '/NewChannelView';
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: NewChannelViewBody()));
  }
}
