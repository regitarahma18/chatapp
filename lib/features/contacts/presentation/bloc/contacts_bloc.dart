import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/features/contacts/domain/usecases/add_contact_usecase.dart';
import 'package:new_chatapp/features/contacts/domain/usecases/fetch_contacts_usecase.dart';
import 'package:new_chatapp/features/contacts/domain/usecases/find_or_create_conversation_use_case.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_event.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_state.dart';


class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final FetchContactUseCase fetchContactsUseCase;
  final AddContactUseCase addContactUseCase;
  final FindOrCreateConversationUseCase findOrCreateConversationUseCase;

  ContactsBloc({
    required this.fetchContactsUseCase,
    required this.addContactUseCase,
    required this.findOrCreateConversationUseCase
  }) : super(ContactsInitial()){
    on<FetchContacts>(_onFetchContacts);
    on<AddContact>(_onAddContacts);
    on<OpenChatWithContact>(_onOpenChatWithContact);
  }

  Future<void> _onFetchContacts(FetchContacts event, Emitter<ContactsState> emit) async{
    emit(ContactsLoading());
    try{
      final contacts = await fetchContactsUseCase();
      emit(ContactsLoaded(contacts));
    } catch(error) {
      emit(ContactsError('Failed to fetch contacts'));
    }
  }

  Future<void> _onAddContacts(AddContact event, Emitter<ContactsState> emit) async{
    emit(ContactsLoading());
    try{
      await addContactUseCase(email: event.email);
      emit(ContactAdded());
      add(FetchContacts());
    } catch(error) {
      emit(ContactsError('Failed to fetch contacts'));
    }
  }

  Future<void> _onOpenChatWithContact(OpenChatWithContact event, Emitter<ContactsState> emit) async {
    try {
      final conversationId = await findOrCreateConversationUseCase(event.contactId);
      emit(NavigateToChatRoom(conversationId, event.contactName));
    } catch (e) {
      emit(ContactsError('Failed to open chat'));
    }
  }
}