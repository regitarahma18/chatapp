import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/chat/presentation/pages/chat_page.dart';
import 'package:new_chatapp/features/contacts/presentation/pages/contacts_page.dart';
import 'package:new_chatapp/features/conversation/domain/entities/conversation_entity.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_event.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_bloc.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_state.dart';
import 'package:new_chatapp/features/group/domain/entities/group_entity.dart';
import 'package:new_chatapp/features/group_chat/domain/presentation/pages/group_chat_page.dart';
import 'package:intl/intl.dart';

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({Key? key}) : super(key: key);

  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<ConversationEntity> _allConversations = [];
  List<GroupEntity> _allGroups = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<ConversationsBloc>().add(FetchConversationsAndGroups());
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _formatTimestamp(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return '';
    }
    try {
      final messageTime = DateTime.parse(timeString).toLocal();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final messageDate = DateTime(messageTime.year, messageTime.month, messageTime.day);

      if (messageDate == today) {
        return DateFormat('HH:mm').format(messageTime);
      } else if (messageDate == yesterday) {
        return 'Kemarin';
      } else {
        return DateFormat('dd/MM/yy').format(messageTime);
      }
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final query = _searchController.text.toLowerCase();
    final filteredConversations = _allConversations.where((convo) {
      final nameMatch = convo.participantName.toLowerCase().contains(query);
      final messageMatch = (convo.lastMessage ?? '').toLowerCase().contains(query);
      return nameMatch || messageMatch;
    }).toList();

    final filteredGroups = _allGroups.where((group) {
      final nameMatch = group.name.toLowerCase().contains(query);
      final messageMatch = (group.lastMessage ?? '').toLowerCase().contains(query);
      return nameMatch || messageMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Text('Messages', style: textTheme.titleLarge),
        ),
        centerTitle: false,
        actions: const [],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: DefaultColors.buttonColor,
          labelColor: DefaultColors.buttonColor,
          unselectedLabelColor: DefaultColors.greyText,
          indicatorWeight: 3.0,
          tabs: const [
            Tab(child: Text('PERSONAL')),
            Tab(child: Text('GROUPS')),
          ],
        ),
      ),
      body: BlocListener<ConversationsBloc, ConversationsState>(
        listener: (context, state) {
          if (state is ConversationsLoaded) {
            setState(() {
              _allConversations = state.conversations;
              _allGroups = state.groups;
            });
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari pesan atau grup...',
                  prefixIcon: const Icon(Icons.search, color: DefaultColors.greyText),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                child: BlocBuilder<ConversationsBloc, ConversationsState>(
                  builder: (context, state) {
                    if (state is ConversationsLoading && _allConversations.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is ConversationsError) {
                      return Center(child: Text(state.message));
                    }
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _buildConversationList(filteredConversations),
                        _buildGroupList(filteredGroups),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ContactsPage())),
        backgroundColor: DefaultColors.buttonColor,
        child: const Icon(Icons.message, color: DefaultColors.whiteText),
      ),
    );
  }

  Widget _buildConversationList(List<ConversationEntity> conversations) {
    final textTheme = Theme.of(context).textTheme;
    final subtitleStyle = textTheme.bodyMedium?.copyWith(color: DefaultColors.greyText);

    if (conversations.isEmpty) return Center(child: Text('Tidak ada obrolan ditemukan.', style: textTheme.bodyMedium));

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: conversations.length,
      separatorBuilder: (context, index) => Divider(height: 1, indent: 80, endIndent: 16, color: DefaultColors.buttonColor.withOpacity(0.2)),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: DefaultColors.buttonColor.withOpacity(0.25), // Warna latar diperbarui
            backgroundImage: NetworkImage("https://picsum.photos/seed/${conversation.id}/200"),
            child: Text(
              conversation.participantName.isNotEmpty ? conversation.participantName[0].toUpperCase() : '?',
              style: textTheme.titleMedium?.copyWith(
                color: DefaultColors.darkText, // Warna teks diperbarui
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          title: Text(conversation.participantName, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text(conversation.lastMessage ?? '', style: subtitleStyle, overflow: TextOverflow.ellipsis),
          trailing: Text(_formatTimestamp(conversation.lastMessageTime), style: textTheme.bodySmall?.copyWith(fontSize: 12, color: DefaultColors.greyText)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ChatPage(conversationId: conversation.id, mate: conversation.participantName))),
        );
      },
    );
  }

  Widget _buildGroupList(List<GroupEntity> groups) {
    final textTheme = Theme.of(context).textTheme;
    final subtitleStyle = textTheme.bodyMedium?.copyWith(color: DefaultColors.greyText);

    if (groups.isEmpty) return Center(child: Text('Tidak ada grup ditemukan.', style: textTheme.bodyMedium));

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: groups.length,
      separatorBuilder: (context, index) => Divider(height: 1, indent: 80, endIndent: 16, color: DefaultColors.buttonColor.withOpacity(0.2)),
      itemBuilder: (context, index) {
        final group = groups[index];
        IconData iconData;
        switch (group.type) {
          case 'fakultas': iconData = Icons.school_outlined; break;
          case 'prodi': iconData = Icons.groups_outlined; break;
          case 'role': iconData = Icons.badge_outlined; break;
          case 'kelas': iconData = Icons.class_outlined; break;
          default: iconData = Icons.public;
        }

        String subtitleText = group.type.toUpperCase();
        if (group.lastMessage != null) {
          final sender = group.lastMessageSender ?? 'Someone';
          subtitleText = '$sender: ${group.lastMessage!}';
        }

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: DefaultColors.buttonColor.withOpacity(0.25), // Warna latar disamakan
            child: Icon(iconData, color: DefaultColors.darkText),
          ),
          title: Text(group.name, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text(
            subtitleText,
            style: subtitleStyle,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(_formatTimestamp(group.lastMessageTime), style: textTheme.bodySmall?.copyWith(fontSize: 12, color: DefaultColors.greyText)),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GroupChatPage(
                groupId: group.id,
                groupName: group.name,
              ),
            ),
          ),
        );
      },
    );
  }
}
