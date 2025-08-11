import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/features/chat/domain/entities/message_entity.dart';
import 'package:new_chatapp/features/chat/domain/usecases/fetch_messages_use_case.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_event.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final FetchMessagesUseCase fetchMessagesUseCase;
  final SocketService _socketService = SocketService();
  final List<MessageEntity> _messages = [];
  final _storage = FlutterSecureStorage();

  ChatBloc({required this.fetchMessagesUseCase}): super(ChatLoadingState()){
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    on<ReceiveMessageEvent>(_onReceiveMessage);
  }

  Future<void> _onLoadMessages(LoadMessagesEvent event, Emitter<ChatState> emit) async {
    emit(ChatLoadingState());
    try{
      final messages = await fetchMessagesUseCase(event.conversationId);
      _messages.clear();
      _messages.addAll(messages);
      emit(ChatLoadedState(List.from(_messages)));

      _socketService.socket.emit('joinConversation', event.conversationId);
      _socketService.socket.on('newMessage', (data) {
        print("step1 - receive : $data");
        add(ReceiveMessageEvent(data));
      });
    }
    catch(error) {
      emit(ChatErrorState('Failed to load messages'));

    }
  }

  // Future<void> _onSendMessage(SendMessageEvent event, Emitter<ChatState> emit) async {
  //   String userId = await _storage.read(key: 'userId') ?? '';
  //   print('userId : $userId');
  //
  //   // --- LANGKAH 1: BUAT PESAN SEMENTARA UNTUK UI ---
  //   // Kita buat objek pesan secara lokal agar bisa langsung ditampilkan.
  //   final optimisticMessage = MessageEntity(
  //     id: DateTime.now().millisecondsSinceEpoch.toString(), // ID sementara yang unik
  //     conversationId: event.conversationId,
  //     senderId: userId,
  //     content: event.content,
  //     createdAt: DateTime.now().toIso8601String(), // Waktu saat ini
  //   );
  //
  //   // --- LANGKAH 2: TAMBAHKAN PESAN KE STATE & PERBARUI UI ---
  //   // Tambahkan pesan baru ke daftar dan emit state baru agar UI diperbarui.
  //   _messages.add(optimisticMessage);
  //   emit(ChatLoadedState(List.from(_messages)));
  //
  //   // --- LANGKAH 3: KIRIM PESAN KE SERVER (SEPERTI SEBELUMNYA) ---
  //   // Objek yang dikirim ke server tidak perlu diubah.
  //   final messageToServer = {
  //     'conversationId' : event.conversationId,
  //     'content' : event.content,
  //     'senderId' : userId,
  //   };
  //   print("🔵 Emitting 'sendMessage' to server with data: $messageToServer");
  //
  //   _socketService.socket.emit('sendMessage', messageToServer);
  // }
  Future<void> _onSendMessage(SendMessageEvent event, Emitter<ChatState> emit) async {
  String userId = await _storage.read(key: 'userId') ?? '';
  print('userId : $userId');

  final newMessage = {
    'conversationId' : event.conversationId,
    'content' : event.content,
    'senderId' : userId,
  };
  _socketService.socket.emit('sendMessage', newMessage);

  }

  Future<void> _onReceiveMessage(ReceiveMessageEvent event, Emitter<ChatState> emit) async {
    print("step2 - receive event called");
    print(event.message);
    final message = MessageEntity(
        id: event.message['id'],
        conversationId: event.message['conversation_id'],
        senderId: event.message['sender_id'],
        content: event.message['content'],
        createdAt: event.message['created_at']
    );
    _messages.add(message);
    emit(ChatLoadedState(List.from(_messages)));
    print("🟢 Message received from socket: ${event.message}");

  }
}