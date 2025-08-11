import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/chat/presentation/pages/chat_page.dart';
import 'package:new_chatapp/features/group_chat/domain/presentation/pages/group_chat_page.dart';
import 'package:new_chatapp/features/search/domain/entities/search_result_entity.dart';
import 'package:new_chatapp/features/search/presentation/bloc/search_bloc.dart';
import 'package:new_chatapp/features/search/presentation/bloc/search_event.dart';
import 'package:new_chatapp/features/search/presentation/bloc/search_state.dart';
import 'package:intl/intl.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Kirim event setiap kali teks di controller berubah
    _searchController.addListener(() {
      context.read<SearchBloc>().add(PerformSearch(_searchController.text));
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTimestamp(String? timeString) {
    if (timeString == null || timeString.isEmpty) return '';
    try {
      final messageTime = DateTime.parse(timeString).toLocal();
      final now = DateTime.now();
      if (now.difference(messageTime).inDays == 0) {
        return DateFormat('HH:mm').format(messageTime);
      }
      return DateFormat('dd/MM/yy').format(messageTime);
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // AppBar berisi kolom pencarian
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Cari pesan di semua obrolan...',
            border: InputBorder.none,
          ),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          if (state is SearchInitial) {
            return const Center(
              child: Text('Mulai ketik untuk mencari pesan.'),
            );
          }
          if (state is SearchLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SearchError) {
            return Center(child: Text('Error: ${state.message}'));
          }
          if (state is SearchLoaded) {
            if (state.results.isEmpty) {
              return const Center(child: Text('Tidak ada hasil ditemukan.'));
            }
            return _buildResultsList(state.results);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildResultsList(List<SearchResultEntity> results) {
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        final isPersonal = result.type == 'personal';

        IconData iconData;
        if (isPersonal) {
          iconData = Icons.person_outline;
        } else {
          switch (result.groupType) {
            case 'fakultas': iconData = Icons.school_outlined; break;
            case 'prodi': iconData = Icons.groups_outlined; break;
            case 'role': iconData = Icons.badge_outlined; break;
            case 'kelas': iconData = Icons.class_outlined; break;
            default: iconData = Icons.public;
          }
        }

        return ListTile(
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: DefaultColors.buttonColor.withOpacity(0.15),
            child: Icon(iconData, color: DefaultColors.darkText),
          ),
          title: Text(result.name, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
          subtitle: Text(
            result.lastMessage ?? '',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: DefaultColors.greyText),
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            _formatTimestamp(result.lastMessageTime),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: DefaultColors.greyText),
          ),
          onTap: () {
            if (isPersonal) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatPage(
                    conversationId: result.id,
                    mate: result.name,
                  ),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupChatPage(
                    groupId: result.id,
                    groupName: result.name,
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
}
