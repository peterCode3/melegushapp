import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:melegush/src/core/base/loading_handler.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/alert_message.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

Future<void> openFile(BuildContext context, String url) async {
  LoadingHandler loadingHandler = LoadingDialogHandler(context: context);
  try {
    loadingHandler.startLoading();
    final tempDirectory = await getTemporaryDirectory();
    final saveFilePath =
        tempDirectory.path + Platform.pathSeparator + DateTime.now().microsecondsSinceEpoch.toRadixString(32);
    await Dio().download(url, saveFilePath);
    OpenFilex.open(saveFilePath);
  } catch (error) {
    if (context.mounted) {
      showErrorMessage(context: context, content: context.localizations.unknownErrorMessage);
    }
  } finally {
    loadingHandler.stopLoading();
  }
}
