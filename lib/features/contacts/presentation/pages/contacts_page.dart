import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/chat/presentation/pages/chat_page.dart';
import 'package:new_chatapp/features/contacts/domain/entities/contact_entity.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_bloc.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_event.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_state.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<ContactEntity> _allContacts = [];
  List<ContactEntity> _filteredContacts = [];

  @override
  void initState() {
    super.initState();
    BlocProvider.of<ContactsBloc>(context).add(FetchContacts());
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterContacts);
    _searchController.dispose();
    super.dispose();
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = _allContacts.where((contact) {
        return contact.username.toLowerCase().contains(query) ||
            contact.email.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitleStyle = textTheme.bodyMedium?.copyWith(color: DefaultColors.greyText);

    return Scaffold(
      appBar: AppBar(
        title: Text('Kontak', style: textTheme.titleLarge),
      ),
      body: BlocListener<ContactsBloc, ContactsState>(
        listener: (context, state) {
          if (state is NavigateToChatRoom) {
            // Pop halaman kontak, lalu push halaman chat
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatPage(
                  conversationId: state.conversationId,
                  mate: state.contactName,
                ),
              ),
            );
          } else if (state is ContactsLoaded) {
            setState(() {
              _allContacts = state.contacts;
              _filteredContacts = state.contacts;
            });
          } else if (state is ContactAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kontak berhasil ditambahkan!'), backgroundColor: DefaultColors.buttonColor)
            );
            BlocProvider.of<ContactsBloc>(context).add(FetchContacts());
          } else if (state is ContactsError) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: Colors.redAccent)
            );
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari kontak...',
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
              child: BlocBuilder<ContactsBloc, ContactsState>(
                builder: (context, state) {
                  if (state is ContactsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_filteredContacts.isEmpty) {
                    return Center(
                      child: Text(
                        _searchController.text.isNotEmpty
                            ? 'Kontak tidak ditemukan.'
                            : 'Anda belum memiliki kontak.',
                        style: subtitleStyle,
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _filteredContacts.length,
                    separatorBuilder: (context, index) => Divider(height: 1, indent: 80, endIndent: 16, color: DefaultColors.buttonColor.withOpacity(0.2)),
                    itemBuilder: (context, index) {
                      final contact = _filteredContacts[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                        leading: CircleAvatar(
                          radius: 28,
                          backgroundColor: DefaultColors.buttonColor.withOpacity(0.25),
                          backgroundImage: NetworkImage("https://picsum.photos/seed/${contact.id}/200"),
                          child: Text(
                            contact.username.isNotEmpty ? contact.username[0].toUpperCase() : '?',
                            style: textTheme.titleMedium?.copyWith(
                              color: DefaultColors.darkText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        title: Text(contact.username, style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                        subtitle: Text(contact.email, style: subtitleStyle),
                        onTap: () {
                          context.read<ContactsBloc>().add(
                            OpenChatWithContact(contact.id, contact.username),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddContactDialog(context),
        backgroundColor: DefaultColors.buttonColor,
        child: const Icon(Icons.add, color: DefaultColors.whiteText),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    final emailController = TextEditingController();
    final textTheme = Theme.of(context).textTheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Tambah Kontak Baru', style: textTheme.titleMedium),
        content: TextField(
          controller: emailController,
          decoration: const InputDecoration(
            hintText: 'Masukkan email kontak',
          ),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Batal', style: TextStyle(color: DefaultColors.greyText)),
          ),
          ElevatedButton(
            onPressed: () {
              final email = emailController.text.trim();
              if (email.isNotEmpty) {
                BlocProvider.of<ContactsBloc>(context).add(AddContact(email));
                Navigator.pop(context);
              }
            },
            child: const Text('Tambah'),
          )
        ],
      ),
    );
  }
}