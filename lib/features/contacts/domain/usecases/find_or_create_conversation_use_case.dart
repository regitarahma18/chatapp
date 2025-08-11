import 'package:new_chatapp/features/contacts/domain/repositories/contacts_repository.dart';

class FindOrCreateConversationUseCase {
  final ContactsRepository repository;

  FindOrCreateConversationUseCase(this.repository);

  Future<String> call(String contactId) async {
    return repository.findOrCreateConversation(contactId);
  }
}
