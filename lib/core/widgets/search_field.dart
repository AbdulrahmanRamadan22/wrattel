import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final Duration debounceDuration;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  Timer? _debounceTimer;
  TextEditingController? _internalController;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
  }

  @override
  void didUpdateWidget(covariant SearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (widget.controller == null && _internalController == null) {
        _internalController = TextEditingController();
      } else if (widget.controller != null && _internalController != null) {
        _internalController!.dispose();
        _internalController = null;
      }
    }
  }

  void _onTextChanged(String value) {
    if (value.isEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (widget.onChanged == null) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounceDuration, () {
      if (mounted) {
        widget.onChanged!(value);
      }
    });
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _effectiveController.clear();
    widget.onChanged?.call('');
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderColor.withValues(alpha: 0.5)),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _effectiveController,
        builder: (context, value, _) {
          return TextField(
            controller: _effectiveController,
            onChanged: _onTextChanged,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: AppColors.textHintColor,
                fontSize: 13.sp,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.primaryColor,
                size: 22.sp,
              ),
              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                      onPressed: _clearSearch,
                      tooltip: 'مسح البحث',
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondaryColor,
                        size: 20.sp,
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 12.h,
                horizontal: 16.w,
              ),
            ),
          );
        },
      ),
    );
  }
}
