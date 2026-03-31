import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../../core/theme/app_colors.dart';

class TeacherCvScreen extends StatefulWidget {
  final String pdfUrl;
  final String teacherName;

  const TeacherCvScreen({
    super.key,
    required this.pdfUrl,
    required this.teacherName,
  });

  @override
  State<TeacherCvScreen> createState() => _TeacherCvScreenState();
}

class _TeacherCvScreenState extends State<TeacherCvScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  bool _isDownloading = false;

  Future<void> _downloadPdf() async {
    if (_isDownloading) return;

    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }
      if (!status.isGranted) {
        await Permission.photos.request();
        await Permission.videos.request();
      }
    }

    setState(() => _isDownloading = true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('بدأ تنزيل السيرة الذاتية...', style: TextStyle(fontFamily: 'Cairo'))),
    );

    try {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      final String fileName = 'CV_${widget.teacherName.replaceAll(' ', '_')}.pdf';
      final String savePath = '${directory?.path}/$fileName';

      await Dio().download(widget.pdfUrl, savePath);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تنزيل السيرة الذاتية بنجاح لملف التنزيلات', style: const TextStyle(fontFamily: 'Cairo')),
          backgroundColor: AppColors.primaryColor,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء التنزيل', style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'السيرة الذاتية لـ ${widget.teacherName}',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
            color: AppColors.textPrimaryColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: _isDownloading
                ? SizedBox(
                    width: 20.sp,
                    height: 20.sp,
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor)),
                  )
                : const Icon(Icons.download_rounded),
            onPressed: _isDownloading ? null : _downloadPdf,
            tooltip: 'تنزيل السيرة الذاتية',
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SfPdfViewer.network(
        widget.pdfUrl,
        key: _pdfViewerKey,
        canShowScrollHead: false,
      ),
    );
  }
}
