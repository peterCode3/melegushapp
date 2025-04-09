import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart' hide XFile;
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'manage_vehicle_state.dart';

final class ManageLogisticVehicleCubit extends BaseCubit<ManageLogisticVehicleState> {
  ManageLogisticVehicleCubit({
    this.id,
    this.data,
    required LoadingHandler loadingHandler,
    required PermissionHandler photosPermissionHandler,
    required this.logisticRepository,
  }) : _loadingHandler = loadingHandler,
       _photosPermissionHandler = photosPermissionHandler,
       super(ManageLogisticVehicleState(isEdit: id != null));

  final int? id;
  final LogisticVehicleData? data;
  final LoadingHandler _loadingHandler;
  final PermissionHandler _photosPermissionHandler;
  @protected
  final LogisticRepository logisticRepository;
  final ImagePicker _imagePicker = ImagePicker();

  void addDocument() {
    final documents = [...state.documents, const DocumentForm()];
    emit(state.copyWith(documents: documents));
  }

  void removeDocument(int index) {
    final documents = [...state.documents];
    documents.removeAt(index);
    emit(state.copyWith(documents: documents));
  }

  void onDocumentNameChanged(int index, String value) {
    final documents = [...state.documents];
    documents[index] = documents[index].copyWith(nameInput: DocumentNameInput.dirty(value));
    emit(state.copyWith(documents: documents));
  }

  void onDocumentAttachmentRemoved(int index) {
    final documents = [...state.documents];
    documents[index] = documents[index].copyWith(
      attachmentFile: const Optional.empty(),
      attachment: const Optional.empty(),
    );
    emit(state.copyWith(documents: documents));
  }

  Future<void> onDocumentAttachmentSelect(int index) async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.isNotEmpty) {
      final documents = [...state.documents];
      documents[index] = documents[index].copyWith(
        attachmentFile: Optional(result.files.first.xFile),
        attachment: const Optional.empty(),
      );
      emit(state.copyWith(documents: documents));
    }
  }

  Future<void> save() async {
    if (state.isNotValid) return;
  }
}
