import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_sizer/flutter_sizer.dart';
import 'dart:html' as html;

import 'dart:ui_web' as ui;
import 'package:universal_html/html.dart' as html;
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

import '../../controllers/models/categories_model/get_appointments_model.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_app_bar_widget.dart';

class ReportsPdfViewScreen extends StatefulWidget {
  final Ongoing? apt;
  final String? pdfUrl;

  const ReportsPdfViewScreen({
    super.key,
    this.apt,
    this.pdfUrl,
  });

  @override
  State<ReportsPdfViewScreen> createState() => _ReportsPdfViewScreenState();
}

class _ReportsPdfViewScreenState extends State<ReportsPdfViewScreen> {
  bool _isDownloading = false;
  int _progress = 0;
  bool _hasLoadError = false;

  String get _pdfUrl => widget.pdfUrl ?? widget.apt?.report ?? '';

  bool get _isValidUrl => _pdfUrl.trim().isNotEmpty;


  @override
  void initState() {
    super.initState();

    if (kIsWeb && _isValidUrl) {
      // Register view factory for HTML iframe
      ui.platformViewRegistry.registerViewFactory(
        'pdf-viewer-$_pdfUrl',
            (int viewId) => html.IFrameElement()
          ..src = _pdfUrl
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%',
      );
    }
  }

  // Future<void> _downloadPdf() async {
  //   if (!_isValidUrl) return;
  //
  //   setState(() {
  //     _isDownloading = true;
  //     _progress = 0;
  //   });
  //
  //   try {
  //     if (kIsWeb) {
  //       setState(() => _isDownloading = false);
  //       html.AnchorElement anchor = html.AnchorElement(href: _pdfUrl)
  //         ..target = 'blank'
  //         ..download = 'report.pdf'
  //         ..click();
  //       return;
  //     }
  //
  //     final dir = await getApplicationDocumentsDirectory();
  //     final filePath =
  //         '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf';
  //
  //     await Dio().download(
  //       _pdfUrl,
  //       filePath,
  //       onReceiveProgress: (rec, total) {
  //         setState(() => _progress = ((rec / total) * 100).toInt());
  //       },
  //     );
  //     _showDownloadedSnackbar(filePath);
  //   } catch (e) {
  //     ScaffoldMessenger.of(context)
  //         .showSnackBar(const SnackBar(content: Text("Download failed")));
  //   } finally {
  //     setState(() => _isDownloading = false);
  //   }
  // }

  Future<void> _sharePdf() async {
    if (!_isValidUrl) return;

    try {
      if (kIsWeb) {
        await Share.share(_pdfUrl);
        return;
      }

      final dir = await getTemporaryDirectory();
      final filePath =
          '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await Dio().download(_pdfUrl, filePath);
      await Share.shareXFiles([XFile(filePath)], text: 'Report PDF');
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Share failed")));
    }
  }

  // void _showDownloadedSnackbar(String filePath) {
  //   final snackBar = SnackBar(
  //     content: Text("Downloaded to local storage"),
  //     action: SnackBarAction(
  //         label: "Open", onPressed: () => OpenFile.open(filePath)),
  //   );
  //   ScaffoldMessenger.of(context)
  //     ..hideCurrentSnackBar()
  //     ..showSnackBar(snackBar);
  // }

  // Future<void> _downloadPdf() async {
  //   if (!_isValidUrl) return;
  //
  //   setState(() {
  //     _isDownloading = true;
  //     _progress = 0;
  //   });
  //
  //   try {
  //     final dir = await getApplicationDocumentsDirectory();
  //     final filePath =
  //         '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf';
  //
  //     await Dio().download(
  //       _pdfUrl,
  //       filePath,
  //       onReceiveProgress: (rec, total) {
  //         final percent = ((rec / total) * 100).toInt();
  //         setState(() => _progress = percent);
  //       },
  //     );
  //
  //     _showDownloadedSnackbar(filePath);
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Download failed")),
  //     );
  //   } finally {
  //     setState(() => _isDownloading = false);
  //   }
  // }
  //
  // void _showDownloadedSnackbar(String filePath) {
  //   final snackBar = SnackBar(
  //     backgroundColor: Colors.grey.shade800,
  //     duration: const Duration(days: 1),
  //     content: const Text("Downloaded to local storage"),
  //     action: SnackBarAction(
  //       label: "Open",
  //       textColor: Colors.white,
  //       onPressed: () => OpenFile.open(filePath),
  //     ),
  //     behavior: SnackBarBehavior.floating,
  //   );
  //
  //   ScaffoldMessenger.of(context)
  //     ..hideCurrentSnackBar()
  //     ..showSnackBar(snackBar);
  // }
  //
  // Future<void> _sharePdf() async {
  //   if (!_isValidUrl) return;
  //
  //   try {
  //     final dir = await getTemporaryDirectory();
  //     final filePath =
  //         '${dir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf';
  //     await Dio().download(_pdfUrl, filePath);
  //     await Share.shareXFiles([XFile(filePath)], text: 'Report PDF');
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Share failed")),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    debugPrint("PDF Url : $_pdfUrl");
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: gBgColor,
        // appBar: CommonAppBarWidget(
        //   title: "Reports",
        //   showTitleText: true,
        //   showBack: true,
        //   // onDownloadTap: _isValidUrl ? _downloadPdf : null,
        //   onShareTap: _isValidUrl ? _sharePdf : null,
        //   isDownloading: _isDownloading,
        //   downloadProgress: _progress,
        // ),
        body: Column(
          children: [
            CommonAppBar(
              title: widget.apt?.client?.name ?? '',
              subtitle: 'Reports',
              onBack: () {
                NavigationHelper.pop(context);
              },
              trailing: IconButton(
                tooltip: 'Share',
                onPressed: _isValidUrl ? _sharePdf : null,
                icon: Icon(
                  Icons.share,
                  color: gBlackColor,
                  size: 3.h,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Builder(
                  builder: (context) {
                    if (!_isValidUrl || _hasLoadError) {
                      return Center(
                        child: Text(
                          "No File found",
                          style: TextStyle(
                            fontSize: fontSize16,
                            fontFamily: kFontMedium,
                            color: Colors.red,
                          ),
                        ),
                      );
                    }

                    if (kIsWeb) {
                      return Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height,
                          child: HtmlElementView(
                            viewType: 'pdf-viewer-$_pdfUrl',
                          ),
                        ),
                      );
                    }

                    return SfPdfViewer.network(
                      _pdfUrl,
                      onDocumentLoadFailed: (details) {
                        setState(() => _hasLoadError = true);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
/// END  ///