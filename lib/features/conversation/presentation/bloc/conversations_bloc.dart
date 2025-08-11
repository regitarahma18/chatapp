import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/features/conversation/domain/entities/conversation_entity.dart';
import 'package:new_chatapp/features/conversation/domain/usecases/fetch_conversations_use_case.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_event.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_state.dart';
import 'package:new_chatapp/features/group/domain/entities/group_entity.dart';
import 'package:new_chatapp/features/group/domain/usecases/fetch_groups_use_case.dart';

class ConversationsBloc extends Bloc<ConversationsEvent, ConversationsState> {
  final FetchConversationsUseCase fetchConversationsUseCase;
  final FetchGroupsUseCase fetchGroupsUseCase;
  final SocketService _socketService = SocketService();

  ConversationsBloc({required this.fetchConversationsUseCase, required this.fetchGroupsUseCase,}) : super(ConversationsInitial()){
    on<FetchConversationsAndGroups>(_onFetchConversationsAndGroups);
    _initializeSocketListeners();
  }

  void _initializeSocketListeners() {
    _socketService.socket.on('conversationUpdated', (_) => add(FetchConversationsAndGroups()));
    _socketService.socket.on('groupUpdated', (_) => add(FetchConversationsAndGroups()));
  }

  Future<void> _onFetchConversationsAndGroups(FetchConversationsAndGroups event, Emitter<ConversationsState> emit) async {
    emit(ConversationsLoading());
    try {
      final results = await Future.wait([
        fetchConversationsUseCase(),
        fetchGroupsUseCase(),
      ]);
      final conversations = results[0] as List<ConversationEntity>;
      final groups = results[1] as List<GroupEntity>;
      emit(ConversationsLoaded(conversations, groups));
    } catch (e) {
      emit(ConversationsError('Failed to load data: ${e.toString()}'));
    }
  }
}