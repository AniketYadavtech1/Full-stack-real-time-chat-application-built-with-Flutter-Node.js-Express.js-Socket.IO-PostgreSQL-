import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class VerticalText extends StatelessWidget {
  final String? title;
  final String? subTitle;
  final CrossAxisAlignment? crossAxisAlignment;

  const VerticalText({
    super.key,
    this.title,
    this.subTitle,
    this.crossAxisAlignment,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
      children: [
        Text(
          title ?? "",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        Text(
          subTitle ?? "",
          style: TextStyle(fontSize: 12, color: AppColors.black.withOpacity(0.6)),
        ),
      ],
    );
  }
}
