import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../../../../global_widgets/buttons/custom_back_button.dart';

class PdfTutorialViewer extends StatefulWidget {
  final String title;
  final String pdfUrl;

  const PdfTutorialViewer({
    super.key,
    required this.title,
    required this.pdfUrl,
  });

  @override
  State<PdfTutorialViewer> createState() => _PdfTutorialViewerState();
}

class _PdfTutorialViewerState extends State<PdfTutorialViewer> {
  late Future<File> _pdfFile;
  bool _isLoading = true;
  int _totalPages = 0;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pdfFile = _downloadPDF(widget.pdfUrl);
  }

  Future<File> _downloadPDF(String url) async {
    final response = await http.get(Uri.parse(url));
    final bytes = response.bodyBytes;
    final filename = url.substring(url.lastIndexOf("/") + 1);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes);
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: CustomBackButton(),
        title: Text(
          widget.title,
          style: textTheme.bodyLarge?.copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<File>(
        future: _pdfFile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData) {
            return Stack(
              children: [
                PDFView(
                  filePath: snapshot.data!.path,
                  enableSwipe: true,
                  swipeHorizontal: false,
                  autoSpacing: false,
                  pageFling: false,
                  onRender: (pages) {
                    setState(() {
                      _totalPages = pages!;
                      _isLoading = false;
                    });
                  },
                  onPageChanged: (int? page, int? total) {
                    setState(() {
                      _currentPage = page!;
                    });
                  },
                ),
                if (_isLoading)
                  Center(
                    child: CircularProgressIndicator(),
                  ),
                if (!_isLoading && _totalPages > 1)
                  Positioned(
                    bottom: 20.h,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surface
                              .withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Page ${_currentPage + 1} of $_totalPages',
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }
          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
