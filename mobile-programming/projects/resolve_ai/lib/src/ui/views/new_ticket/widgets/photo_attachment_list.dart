import 'dart:io';

import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app_colors.dart';

class PhotoAttachmentListWidget extends StatelessWidget {
  const PhotoAttachmentListWidget({
    super.key,
    required this.photoPaths,
    required this.onAddTap,
    required this.onRemoveAt,
  });

  final List<String> photoPaths;
  final VoidCallback onAddTap;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        InkWell(
          onTap: onAddTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.backgroundPlaster,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.borderStrong,
                width: 1.5,
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_a_photo_outlined,
                  size: 20,
                  color: AppColors.textSteel,
                ),
                SizedBox(height: 4),
                Text(
                  'Anexar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSteel,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (var i = 0; i < photoPaths.length; i++)
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundPlaster,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: Image.file(
                      File(photoPaths[i]),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 20,
                              color: AppColors.textSteel,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Foto ${i + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSteel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: InkWell(
                    onTap: () => onRemoveAt(i),
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.textGraphite,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: AppColors.onCobalt,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
