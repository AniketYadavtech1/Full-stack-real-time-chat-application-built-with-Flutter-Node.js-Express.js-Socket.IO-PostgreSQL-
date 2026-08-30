import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/app_colors.dart';
import '../../utils/common_text.dart';
import '../../utils/indicator.dart';

class DocumentFormat extends StatelessWidget {
  final String? title;
  final String? image;
  const DocumentFormat({super.key, this.title, this.image});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            // child: InkWell(
            //   onTap: () => Get.toNamed(Routes.docView, arguments: {"image": image ?? ""}),
            //   child: ClipRRect(
            //     borderRadius: BorderRadius.circular(8),
            //     child: CachedNetworkImage(
            //       imageUrl: image ?? "",
            //       fit: BoxFit.cover,
            //       errorWidget: (context, url, error) =>
            //           const Icon(Icons.library_books, color: AppColors.white, size: 45),
            //       placeholder: (context, url) => const Indicator(),
            //     ),
            //   ),
            // ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title ?? "No Title", style: AppText.black14500)],
            ),
          ),
        ],
      ),
    );
  }
}

class FullScreenImageView extends StatelessWidget {
  const FullScreenImageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: CachedNetworkImage(
          imageUrl: Get.arguments["image"],
          fit: BoxFit.cover,
          errorWidget: (context, url, error) => const Icon(Icons.person, color: AppColors.white, size: 45),
          placeholder: (context, url) => const Indicator(),
        ),
      ),
    );
  }
}
