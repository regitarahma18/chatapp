import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/features/group_chat/domain/entities/group_message_entity.dart';
import 'package:new_chatapp/features/group_members/presentation/pages/group_members_page.dart';
import '../bloc/group_chat_bloc.dart';
import '../bloc/group_chat_event.dart';
import '../bloc/group_chat_state.dart';
import 'package:intl/intl.dart';

class GroupChatPage extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupChatPage({
    Key? key,
    required this.groupId,
    required this.groupName,
  }) : super(key: key);

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  String? _currentUserId;
  final ScrollController _scrollController = ScrollController();
  final _socketService = SocketService();

  @override
  void initState() {
    super.initState();
    _loadUserId();
    context.read<GroupChatBloc>().add(LoadGroupMessages(widget.groupId));
    _socketService.socket.emit('joinGroup', widget.groupId);
  }

  Future<void> _loadUserId() async {
    _currentUserId = await _storage.read(key: 'userId');
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _socketService.socket.emit('leaveGroup', widget.groupId);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isNotEmpty && _currentUserId != null) {
      context.read<GroupChatBloc>().add(SendGroupMessage(widget.groupId, content));
      _messageController.clear();
      Future.delayed(const Duration(milliseconds: 50), () => _scrollToBottom());
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  bool _shouldShowDateSeparator(int index, List<GroupMessageEntity> messages) {
    if (index >= messages.length - 1) {
      return true;
    }
    final currentMessageDate = DateTime.parse(messages[index].createdAt).toLocal();
    final nextMessageDate = DateTime.parse(messages[index + 1].createdAt).toLocal();

    return currentMessageDate.year != nextMessageDate.year ||
        currentMessageDate.month != nextMessageDate.month ||
        currentMessageDate.day != nextMessageDate.day;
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
              child: const Icon(Icons.groups_outlined, color: DefaultColors.darkText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.groupName,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupMembersPage(
                    groupId: widget.groupId,
                    groupName: widget.groupName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocListener<GroupChatBloc, GroupChatState>(
              listener: (context, state) {
                if (state is GroupChatLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                }
              },
              child: BlocBuilder<GroupChatBloc, GroupChatState>(
                builder: (context, state) {
                  if (state is GroupChatLoading || _currentUserId == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is GroupChatLoaded) {
                    final reversedMessages = state.messages.reversed.toList();
                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      itemCount: reversedMessages.length,
                      itemBuilder: (context, index) {
                        final message = reversedMessages[index];
                        final isSentByMe = message.senderId == _currentUserId;

                        final showDateSeparator = _shouldShowDateSeparator(index, reversedMessages);
                        final dateSeparator = showDateSeparator
                            ? _buildDateSeparator(_formatDateSeparator(DateTime.parse(message.createdAt).toLocal()))
                            : const SizedBox.shrink();

                        final messageWidget = isSentByMe
                            ? _buildSentMessage(context, message.content, message.createdAt)
                            : _buildReceivedMessage(context, message.senderName, message.content, message.createdAt);

                        // Urutan diubah: pemisah tanggal dulu, baru bubble
                        return Column(
                          children: [
                            dateSeparator,
                            messageWidget,
                          ],
                        );
                      },
                    );
                  }
                  if (state is GroupChatError) {
                    return Center(child: Text(state.message));
                  }
                  return const Center(child: Text('Mulai percakapan grup!'));
                },
              ),
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildReceivedMessage(BuildContext context, String senderName, String message, String time) {
    final formattedTime = DateFormat('HH:mm').format(DateTime.parse(time).toLocal());
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(right: 50, top: 4, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: DefaultColors.receiverMessage,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              senderName,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: DefaultColors.buttonColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DefaultColors.darkText),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 4),
                  child: Text(
                    formattedTime,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, color: DefaultColors.greyText),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSentMessage(BuildContext context, String message, String time) {
    final formattedTime = DateFormat('HH:mm').format(DateTime.parse(time).toLocal());
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(left: 50, top: 4, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: DefaultColors.senderMessage,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DefaultColors.darkText),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 4),
              child: Text(
                formattedTime,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, color: DefaultColors.darkText.withOpacity(0.7)),
              ),
            ),
          ],
        ),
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