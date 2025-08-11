import 'package:new_chatapp/features/contacts/domain/entities/contact_entity.dart';

abstract class ContactsRepository {
  Future<List<ContactEntity>> fetchContacts();
  Future<void> addContact({required String email});
  // Tambahkan method baru
  Future<String> findOrCreateConversation(String contactId);
}