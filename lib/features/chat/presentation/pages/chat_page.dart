import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/chat/domain/entities/message_entity.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_event.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_state.dart';
import 'package:intl/intl.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;
  final String mate;
  const ChatPage({Key? key, required this.conversationId, required this.mate}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  String userId = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ChatBloc>(context).add(LoadMessagesEvent(widget.conversationId));
    fetchUserId();
  }

  fetchUserId() async {
    userId = await _storage.read(key: 'userId') ?? '';
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isNotEmpty) {
      BlocProvider.of<ChatBloc>(context).add(
        SendMessageEvent(widget.conversationId, content),
      );
      _messageController.clear();
      // Langsung scroll ke bawah setelah mengirim pesan
      Future.delayed(const Duration(milliseconds: 50), () => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  bool _shouldShowDateSeparator(int index, List<MessageEntity> messages) {
    if (index == 0) {
      return true;
    }
    final currentMessageDate = DateTime.parse(messages[index].createdAt).toLocal();
    final previousMessageDate = DateTime.parse(messages[index - 1].createdAt).toLocal();
    return currentMessageDate.year != previousMessageDate.year ||
        currentMessageDate.month != previousMessageDate.month ||
        currentMessageDate.day != previousMessageDate.day;
  }

  String _formatDateSeparator(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return 'Hari Ini';
    } else if (messageDate == yesterday) {
      return 'Kemarin';
    } else {
      return DateFormat('d MMMM yyyy', 'id_ID').format(date);
    }
  }

  Widget _buildDateSeparator(String dateText) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: DefaultColors.buttonColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          dateText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: DefaultColors.greyText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: DefaultColors.buttonColor.withOpacity(0.25),
              backgroundImage: NetworkImage("https://picsum.photos/seed/${widget.conversationId}/200"),
              child: Text(
                widget.mate.isNotEmpty ? widget.mate[0].toUpperCase() : '?',
                style: textTheme.titleMedium?.copyWith(
                  color: DefaultColors.darkText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              widget.mate,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            )
          ],
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search_outlined))
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocListener<ChatBloc, ChatState>(
              listener: (context, state) {
                if (state is ChatLoadedState) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                }
              },
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  if (state is ChatLoadingState) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ChatLoadedState) {
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final message = state.messages[index];
                        final isSentByMe = message.senderId == userId;

                        final showDateSeparator = _shouldShowDateSeparator(index, state.messages);
                        final dateSeparator = showDateSeparator
                            ? _buildDateSeparator(_formatDateSeparator(DateTime.parse(message.createdAt).toLocal()))
                            : const SizedBox.shrink();

                        return Column(
                          children: [
                            dateSeparator,
                            _MessageBubble(
                              message: message.content,
                              time: message.createdAt,
                              isSentByMe: isSentByMe,
                            ),
                          ],
                        );
                      },
                    );
                  } else if (state is ChatErrorState) {
                    return Center(child: Text(state.message));
                  }
                  return const Center(child: Text('Mulai percakapan!'));
                },
              ),
            ),
          ),
          _buildMessageInput()
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "Ketik pesan...",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                minLines: 1,
                maxLines: 5,
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 24,
              backgroundColor: DefaultColors.buttonColor,
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String message;
  final String time;
  final bool isSentByMe;

  const _MessageBubble({
    Key? key,
    required this.message,
    required this.time,
    required this.isSentByMe,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final alignment = isSentByMe ? Alignment.centerRight : Alignment.centerLeft;
    final color = isSentByMe ? DefaultColors.senderMessage : DefaultColors.receiverMessage;
    final textColor = isSentByMe ? DefaultColors.darkText : DefaultColors.darkText;
    final timeColor = isSentByMe ? DefaultColors.darkText.withOpacity(0.7) : DefaultColors.greyText;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        // Menggunakan Wrap agar bubble pas dengan kontennya
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 4),
              child: Text(
                DateFormat('HH:mm').format(DateTime.parse(time).toLocal()),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, color: timeColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
