import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:ui_components/ui_components.dart';

import '../presentation/components/components.dart';
import '../presentation/resources/resources.dart';

void showFullScreenNetworkPdf(BuildContext context, String fileUrl) {
  showGeneralDialog(
    context: context,
    pageBuilder: (context, animation, secondaryAnimation) => _PdfViewer(file: fileUrl),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final opacity = CurvedAnimation(parent: animation, curve: const Interval(0.0, 1.0 / 3.0));

      final position = Tween(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.ease));

      return FadeTransition(opacity: opacity, child: SlideTransition(position: position, child: child));
    },
  );
}

void showFullScreenLocalPdf(BuildContext context, String filePath) {
  showGeneralDialog(
    context: context,
    pageBuilder: (context, animation, secondaryAnimation) => _PdfViewer.local(file: filePath),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final opacity = CurvedAnimation(parent: animation, curve: const Interval(0.0, 1.0 / 3.0));

      final position = Tween(
        begin: const Offset(0, 0.2),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.ease));

      return FadeTransition(opacity: opacity, child: SlideTransition(position: position, child: child));
    },
  );
}

enum _FileType { local, network }

class _PdfViewer extends StatefulWidget {
  const _PdfViewer({required this.file}) : _type = _FileType.network;

  const _PdfViewer.local({required this.file}) : _type = _FileType.local;

  final String file;
  final _FileType _type;

  @override
  State<_PdfViewer> createState() => _PdfViewerState();
}

class _PdfViewerState extends State<_PdfViewer> {
  late PdfController _pdfController;

  @override
  void initState() {
    _pdfController = PdfController(document: _prepareDocument());
    super.initState();
  }

  Future<PdfDocument> _prepareDocument() async {
    switch (widget._type) {
      case _FileType.local:
        return PdfDocument.openFile(widget.file);
      case _FileType.network:
        final tempDirectory = await getTemporaryDirectory();
        final fileSavePath = path.join(tempDirectory.path, "pdf_${widget.file.split('/').last}");
        await Dio().download(widget.file, fileSavePath);
        return PdfDocument.openFile(fileSavePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Material(
          color: context.colorScheme.surfaceContainerHighest,
          child: const SafeArea(child: SizedBox(child: NavigationToolbar(leading: CloseButton()))),
        ),
      ),
      body: SafeArea(
        child: PdfView(
          scrollDirection: Axis.vertical,
          controller: _pdfController,
          builders: PdfViewBuilders<DefaultBuilderOptions>(
            options: const DefaultBuilderOptions(),
            documentLoaderBuilder: (context) {
              return const Center(child: LoadingIndicator());
            },
            errorBuilder: (context, error) {
              return const Center(
                child: SafeArea(
                  minimum: EdgeInsets.all(Spacing.normal),
                  child: Column(
                    children: [
                      Text('Unable to load file'),
                      Text('We couldn’t load the file. Please check again later.'),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: context.colorScheme.surfaceContainerHighest,
        child: PdfPageNumber(
          controller: _pdfController,
          builder: (context, loadingState, page, pagesCount) {
            return Visibility(
              visible: (pagesCount ?? 0) > 0,
              child: BottomPersistenceBar(
                minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal, vertical: Spacing.xSmall),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed:
                            page == 1
                                ? null
                                : () => _pdfController.previousPage(duration: Durations.medium2, curve: Curves.ease),
                        color: colorScheme.onSurface,
                        icon: const SvgIcon(SvgIcons.arrowUp),
                      ),
                      if (pagesCount != null) Flexible(child: Text('$page/$pagesCount', style: textTheme.bodyLarge)),
                      IconButton(
                        onPressed:
                            page == pagesCount
                                ? null
                                : () => _pdfController.nextPage(duration: Durations.medium2, curve: Curves.ease),
                        color: colorScheme.onSurface,
                        icon: const SvgIcon(SvgIcons.arrowDown),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
