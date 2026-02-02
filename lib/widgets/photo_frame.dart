import 'dart:io';
import 'package:flutter/material.dart';
import 'package:personal_profile/theme/app_theme.dart';

class PhotoFrame extends StatelessWidget {
  final File? imageFile;
  final VoidCallback onTap;

  const PhotoFrame({super.key, this.imageFile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppTheme.woodBrown, width: 4),
          borderRadius: BorderRadius.circular(100), // Circular frame usually looks good or standard rectangle
          boxShadow: [
            BoxShadow(
              color: AppTheme.inkBlack.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(4), // Inner border spacing
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(92),
            border: Border.all(color: AppTheme.faintGold, width: 2),
            image: imageFile != null
                ? DecorationImage(
                    image: FileImage(imageFile!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: imageFile == null
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo,
                          color: AppTheme.woodBrown, size: 40),
                      SizedBox(height: 8),
                      Text("点击上传雅照",
                          style: TextStyle(color: AppTheme.woodBrown)),
                    ],
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
