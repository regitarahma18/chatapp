import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/features/academic/data/datasources/academic_remote_data_source.dart';
import 'package:new_chatapp/features/academic/data/repositories/academic_repository_impl.dart';
import 'package:new_chatapp/features/academic/domain/usecases/fetch_fakultas_use_case.dart';
import 'package:new_chatapp/features/academic/domain/usecases/fetch_prodi_use_case.dart';
import 'package:new_chatapp/features/academic/presentation/bloc/academic_bloc.dart';
import 'package:new_chatapp/features/chat/data/datasources/messages_remote_data_source.dart';
import 'package:new_chatapp/features/chat/data/repositories/message_repository_impl.dart';
import 'package:new_chatapp/features/chat/domain/repositories/message_repository.dart';
import 'package:new_chatapp/features/chat/domain/usecases/fetch_messages_use_case.dart';
import 'package:new_chatapp/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:new_chatapp/features/chat/presentation/pages/chat_page.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:new_chatapp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:new_chatapp/features/auth/domain/usecases/login_use_case.dart';
import 'package:new_chatapp/features/auth/domain/usecases/register_use_case.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_chatapp/features/auth/presentation/pages/login_page.dart';
import 'package:new_chatapp/features/contacts/data/datasources/contacts_remote_data_source.dart';
import 'package:new_chatapp/features/contacts/domain/repositories/contacts_repository_impl.dart';
import 'package:new_chatapp/features/contacts/domain/usecases/add_contact_usecase.dart';
import 'package:new_chatapp/features/contacts/domain/usecases/fetch_contacts_usecase.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_bloc.dart';
import 'package:new_chatapp/features/conversation/data/datasources/conversation_remote_data_source.dart';
import 'package:new_chatapp/features/conversation/data/repositories/conversations_repository_ipml.dart';
import 'package:new_chatapp/features/conversation/domain/usecases/fetch_conversations_use_case.dart';
import 'package:new_chatapp/features/conversation/presentation/bloc/conversations_bloc.dart';
import 'package:new_chatapp/features/conversation/presentation/pages/conversations_page.dart';
import 'package:new_chatapp/features/auth/presentation/pages/register_page.dart';
import 'package:new_chatapp/features/contacts/presentation/bloc/contacts_bloc.dart';
import 'package:new_chatapp/features/group/data/datasources/group_remote_data_source.dart';
import 'package:new_chatapp/features/group/data/repositories/group_repository_impl.dart';
import 'package:new_chatapp/features/group/domain/usecases/fetch_groups_use_case.dart';
import 'package:new_chatapp/features/group_chat/data/datasources/group_chat_remote_data_source.dart';
import 'package:new_chatapp/features/group_chat/data/repositories/group_chat_repository_impl.dart';
import 'package:new_chatapp/features/group_chat/domain/usecases/fetch_group_messages_use_case.dart';
import 'package:new_chatapp/features/group_members/data/datasources/group_members_remote_data_source.dart';
import 'features/contacts/domain/usecases/find_or_create_conversation_use_case.dart';
import 'features/group_chat/domain/presentation/bloc/group_chat_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'features/group_members/data/repositories/group_members_repository_impl.dart';
import 'features/group_members/domain/usecases/fetch_group_members_use_case.dart';
import 'features/group_members/presentation/bloc/group_members_bloc.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null); // Initialize for Indonesian date formatting

  final socketService = SocketService();
  await socketService.initSocket();

  // Initialize all repositories
  final authRepository = AuthRepositoryImpl(authRemoteDataSource: AuthRemoteDataSource());
  final academicRepository = AcademicRepositoryImpl(remoteDataSource: AcademicRemoteDataSource());
  final contactsRepository = ContactsRepositoryImpl(remoteDatasource: ContactsRemoteDataSource());
  final conversationsRepository = ConversationsRepositoryImpl(conversationRemoteDataSource: ConversationsRemoteDataSource());
  final messagesRepository = MessagesRepositoryImpl(remoteDataSource: MessagesRemoteDataSource());
  final groupRepository = GroupRepositoryImpl(remoteDataSource: GroupRemoteDataSource());
  final groupChatRepository = GroupChatRepositoryImpl(remoteDataSource: GroupChatRemoteDataSource());
  final groupMembersRepository = GroupMembersRepositoryImpl(remoteDataSource: GroupMembersRemoteDataSource());

  runApp(MyApp(
    authRepository: authRepository,
    academicRepository: academicRepository,
    contactsRepository: contactsRepository,
    conversationsRepository: conversationsRepository,
    messagesRepository: messagesRepository,
    groupRepository: groupRepository,
    groupChatRepository: groupChatRepository,
    groupMembersRepository: groupMembersRepository,
  ));
}

class MyApp extends StatelessWidget {
  final AuthRepositoryImpl authRepository;
  final AcademicRepositoryImpl academicRepository;
  final ContactsRepositoryImpl contactsRepository;
  final ConversationsRepositoryImpl conversationsRepository;
  final MessagesRepositoryImpl messagesRepository;
  final GroupRepositoryImpl groupRepository;
  final GroupChatRepositoryImpl groupChatRepository;
  final GroupMembersRepositoryImpl groupMembersRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.academicRepository,
    required this.contactsRepository,
    required this.conversationsRepository,
    required this.messagesRepository,
    required this.groupRepository,
    required this.groupChatRepository,
    required this.groupMembersRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthBloc(
                registerUseCase: RegisterUseCase(repository: authRepository),
                loginUseCase: LoginUseCase(repository: authRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              AcademicBloc(
                fetchFakultasUseCase: FetchFakultasUseCase(academicRepository),
                fetchProdiUseCase: FetchProdiUseCase(academicRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              ContactsBloc(
                fetchContactsUseCase: FetchContactUseCase(
                    contactsRepository: contactsRepository),
                addContactUseCase: AddContactUseCase(
                    contactsRepository: contactsRepository),
                findOrCreateConversationUseCase: FindOrCreateConversationUseCase(
                    contactsRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              ConversationsBloc(
                fetchConversationsUseCase: FetchConversationsUseCase(
                    conversationsRepository),
                fetchGroupsUseCase: FetchGroupsUseCase(groupRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              ChatBloc(
                fetchMessagesUseCase: FetchMessagesUseCase(
                    messagesRepository: messagesRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              GroupChatBloc(
                fetchGroupMessagesUseCase: FetchGroupMessagesUseCase(
                    groupChatRepository),
              ),
        ),
        BlocProvider(
          create: (_) =>
              GroupMembersBloc(
                fetchGroupMembersUseCase: FetchGroupMembersUseCase(
                    groupMembersRepository),
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const LoginPage(),
        routes: {
          '/login': (_) => const LoginPage(),
          '/register': (_) => const RegisterPage(),
          '/conversationPage': (_) => const ConversationsPage(),
        },
      ),
    );
  }
}