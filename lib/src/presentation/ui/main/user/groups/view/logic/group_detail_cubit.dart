import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef GroupDetailState = DataState<GroupData>;

final class GroupDetailCubit extends BaseCubit<GroupDetailState> {
  GroupDetailCubit({required this.id, required this.userRepository, GroupData? groupData})
    : super(GroupDetailState(data: groupData));

  final int id;
  @protected
  final UserRepository userRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => userRepository.getGroupData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
