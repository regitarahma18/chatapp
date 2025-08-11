import 'package:new_chatapp/features/contacts/domain/entities/contact_entity.dart';

abstract class ContactsState {}

class ContactsInitial extends ContactsState {}

class ContactsLoading extends ContactsState {}

class ContactsLoaded extends ContactsState {
  final List<ContactEntity> contacts;

  ContactsLoaded(this.contacts);

}

class ContactsError extends ContactsState {
  final String message;

  ContactsError(this.message);
}

class ContactAdded extends ContactsState {}

class NavigateToChatRoom extends ContactsState {
  final String conversationId;
  final String contactName;
  NavigateToChatRoom(this.conversationId, this.contactName);
}