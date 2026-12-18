import 'package:flutter/material.dart';

class AppProgressIndicator extends StatelessWidget {
  const AppProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    const progressIndicatorSize = 20.0;

    return const SizedBox.square(dimension: progressIndicatorSize, child: CircularProgressIndicator());
  }
}
