abstract class ContactsEvent{}

class FetchContacts extends ContactsEvent {

}

class AddContact extends ContactsEvent {
  final String email;

  AddContact(this.email);
}

class OpenChatWithContact extends ContactsEvent {
  final String contactId;
  final String contactName;
  OpenChatWithContact(this.contactId, this.contactName);
}