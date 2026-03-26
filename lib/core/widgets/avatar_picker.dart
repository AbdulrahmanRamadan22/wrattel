import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path show extension;
import 'package:path_provider/path_provider.dart';


import '../theme/app_colors.dart';

class AvatarPicker extends StatefulWidget {
  const AvatarPicker({super.key, this.onImageSelected});

  final ValueChanged<File?>? onImageSelected;

  @override
  State<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<AvatarPicker> {
  File? _image;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        requestFullMetadata: false,
      );

      if (picked != null && mounted) {
        final permanentFile = await _saveImagePermanently(picked.path);
        setState(() => _image = permanentFile);
        widget.onImageSelected?.call(_image);
      }
    } catch (e) {
      debugPrint('Image picker error: $e');
    }
  }
 
  /// Copy image to permanent storage to avoid cache deletion
  Future<File> _saveImagePermanently(String tempPath) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'profile_${DateTime.now().millisecondsSinceEpoch}${path.extension(tempPath)}';
    return File(tempPath).copy('${directory.path}/$fileName');
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          // ── Avatar ──────────────────────────────────────────────────
          Container(
            width: 96.w,
            height: 96.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              border: Border.all(
                color: AppColors.primaryColor.withValues(alpha: 0.3),
                width: 2,
              ),
              image: _image != null
                  ? DecorationImage(
                      image: FileImage(_image!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _image == null
                ? Icon(
                    Icons.person_rounded,
                    size: 48.sp,
                    color: AppColors.primaryColor.withValues(alpha: 0.5),
                  )
                : null,
          ),

          // ── Camera button ────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.backgroundColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: 14.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}