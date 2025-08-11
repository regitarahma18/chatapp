import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/fetch_group_members_use_case.dart';
import 'group_members_event.dart';
import 'group_members_state.dart';

class GroupMembersBloc extends Bloc<GroupMembersEvent, GroupMembersState> {
  final FetchGroupMembersUseCase fetchGroupMembersUseCase;

  GroupMembersBloc({required this.fetchGroupMembersUseCase}) : super(GroupMembersInitial()) {
    on<LoadGroupMembers>((event, emit) async {
      emit(GroupMembersLoading());
      try {
        final members = await fetchGroupMembersUseCase(event.groupId);
        emit(GroupMembersLoaded(members));
      } catch (e) {
        emit(GroupMembersError('Failed to load members'));
      }
    });
  }
}