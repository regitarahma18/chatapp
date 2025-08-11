import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/theme.dart'; // <-- Tambahkan import ini
import '../bloc/group_members_bloc.dart';
import '../bloc/group_members_event.dart';
import '../bloc/group_members_state.dart';

class GroupMembersPage extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupMembersPage({
    Key? key,
    required this.groupId,
    required this.groupName,
  }) : super(key: key);

  @override
  State<GroupMembersPage> createState() => _GroupMembersPageState();
}

class _GroupMembersPageState extends State<GroupMembersPage> {
  @override
  void initState() {
    super.initState();
    context.read<GroupMembersBloc>().add(LoadGroupMembers(widget.groupId));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitleStyle = textTheme.bodyMedium?.copyWith(color: DefaultColors.greyText);

    return Scaffold(
      appBar: AppBar(
        title: Text('Anggota Grup', style: textTheme.titleLarge),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocBuilder<GroupMembersBloc, GroupMembersState>(
        builder: (context, state) {
          if (state is GroupMembersLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is GroupMembersLoaded) {
            // Menambahkan judul grup di atas daftar anggota
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    widget.groupName,
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: state.members.length,
                    itemBuilder: (context, index) {
                      final member = state.members[index];
                      IconData roleIcon;
                      switch (member.role) {
                        case 'dosen':
                          roleIcon = Icons.school_outlined;
                          break;
                        case 'tendik':
                          roleIcon = Icons.work_outline;
                          break;
                        default:
                          roleIcon = Icons.person_outline;
                      }
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: DefaultColors.buttonColor.withOpacity(0.15),
                          child: Icon(roleIcon, color: DefaultColors.darkText),
                        ),
                        title: Text(member.username, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                        subtitle: Text(member.role.toUpperCase(), style: subtitleStyle),
                      );
                    },
                  ),
                ),
              ],
            );
          }
          if (state is GroupMembersError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}