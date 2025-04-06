import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'manage_group_state.dart';

final class ManageGroupCubit extends BaseCubit<ManageGroupState> {
  ManageGroupCubit({this.groupId, this.groupData, required LoadingHandler loadingHandler, required this.userRepository})
    : _loadingHandler = loadingHandler,
      super(
        ManageGroupState(
          isEdit: groupId != null,
          titleInput: groupData == null ? const GroupTitleInput.pure() : GroupTitleInput.dirty(groupData.title),
          nameInput: groupData == null ? const GroupNameInput.pure() : GroupNameInput.dirty(groupData.name),
        ),
      );

  final int? groupId;
  final GroupData? groupData;
  final LoadingHandler _loadingHandler;
  @protected
  final UserRepository userRepository;

  void onTitleChanged(String value) {
    emit(state.copyWith(titleInput: GroupTitleInput.dirty(value)));
  }

  void onNameChanged(String value) {
    emit(state.copyWith(nameInput: GroupNameInput.dirty(value)));
  }

  Future<void> save() async {
    if (state.isNotValid) return;

    try {
      emit(state.copyWith(status: const ProgressStatus.processing()));
      final result = await processRequest(
        () {
          if (groupId != null) {
            return userRepository.updateGroup(id: groupId!, title: state.titleInput.value, name: state.nameInput.value);
          }
          return userRepository.createGroup(title: state.titleInput.value, name: state.nameInput.value);
        },
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      if (result != null) {
        emit(state.copyWith(status: ProgressStatus.success(result)));
      }
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
