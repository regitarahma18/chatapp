import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/features/group_chat/data/models/group_message_model.dart';
import 'package:new_chatapp/features/group_chat/domain/entities/group_message_entity.dart';
import 'package:new_chatapp/features/group_chat/domain/usecases/fetch_group_messages_use_case.dart';
import 'group_chat_event.dart';
import 'group_chat_state.dart';

class GroupChatBloc extends Bloc<GroupChatEvent, GroupChatState> {
  final FetchGroupMessagesUseCase fetchGroupMessagesUseCase;
  final SocketService _socketService = SocketService();
  final _storage = FlutterSecureStorage();

  GroupChatBloc({required this.fetchGroupMessagesUseCase}) : super(GroupChatLoading()) {
    on<LoadGroupMessages>(_onLoadGroupMessages);
    on<SendGroupMessage>(_onSendGroupMessage);
    on<ReceiveNewGroupMessage>(_onReceiveNewGroupMessage);

    _socketService.socket.on('newGroupMessage', (data) {
      // 👇 TAMBAHKAN DUA BARIS PRINT INI
      print('--- 1. SOCKET MENDENGAR EVENT newGroupMessage ---');
      print('   -> DATA MENTAH DARI SERVER: $data');
      add(ReceiveNewGroupMessage(data));
    });
  }

  Future<void> _onLoadGroupMessages(LoadGroupMessages event, Emitter<GroupChatState> emit) async {
    emit(GroupChatLoading());
    try {
      final messages = await fetchGroupMessagesUseCase(event.groupId);
      emit(GroupChatLoaded(messages));
    } catch (e) {
      emit(GroupChatError('Failed to load messages: ${e.toString()}'));
    }
  }

  Future<void> _onSendGroupMessage(SendGroupMessage event, Emitter<GroupChatState> emit) async {
    final userId = await _storage.read(key: 'userId');
    if (userId == null) return;

    final messageData = {
      'groupId': event.groupId,
      'senderId': userId,
      'content': event.content,
    };
    // 👇 TAMBAHKAN DUA PRINT INI
    print('--- 1. FLUTTER MENGIRIM PESAN ---');
    print('   -> Data yang dikirim: $messageData');
    _socketService.socket.emit('sendGroupMessage', messageData);
  }

  // void _onReceiveNewGroupMessage(ReceiveNewGroupMessage event, Emitter<GroupChatState> emit) {
  //   if (state is GroupChatLoaded) {
  //     final currentState = state as GroupChatLoaded;
  //     final newMessage = GroupMessageModel.fromJson(event.messageData);
  //
  //     // Hanya tambahkan pesan jika belum ada di daftar (mencegah duplikat)
  //     if (!currentState.messages.any((msg) => msg.id == newMessage.id)) {
  //       final updatedMessages = List<GroupMessageEntity>.from(currentState.messages)..add(newMessage);
  //       emit(GroupChatLoaded(updatedMessages));
  //     }
  //   }
  // }
  // Masih di file group_chat_bloc.dart

  void _onReceiveNewGroupMessage(ReceiveNewGroupMessage event, Emitter<GroupChatState> emit) {
    print('--- 2. BLOC MEMPROSES EVENT ReceiveNewGroupMessage ---');
    if (state is GroupChatLoaded) {
      final currentState = state as GroupChatLoaded;

      try { // 👇 TAMBAHKAN BLOK TRY-CATCH INI

        final newMessage = GroupMessageModel.fromJson(event.messageData);
        print('--- 3. PARSING JSON BERHASIL --- Pesan: "${newMessage.content}"');

        if (!currentState.messages.any((msg) => msg.id == newMessage.id)) {
          final updatedMessages = List<GroupMessageEntity>.from(currentState.messages)..add(newMessage);
          emit(GroupChatLoaded(updatedMessages));
          print('--- 4. STATE BERHASIL DIPERBARUI & UI AKAN REBUILD ---');
        }

      } catch (e) {
        print('🔥🔥🔥 GAGAL PARSING JSON ATAU UPDATE STATE: $e 🔥🔥🔥');
      }
    }
  }

  @override
  Future<void> close() {
    // Hentikan listener saat BLoC ditutup untuk menghindari memory leak
    _socketService.socket.off('newGroupMessage');
    return super.close();
  }
}
