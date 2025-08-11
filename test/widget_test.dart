// test/widget_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:new_chatapp/features/contacts/domain/repositories/contacts_repository_impl.dart';
import 'package:new_chatapp/main.dart';

// Import semua repository dan data source yang dibutuhkan
import 'package:new_chatapp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:new_chatapp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:new_chatapp/features/academic/data/datasources/academic_remote_data_source.dart';
import 'package:new_chatapp/features/academic/data/repositories/academic_repository_impl.dart';
import 'package:new_chatapp/features/contacts/data/datasources/contacts_remote_data_source.dart';
//import 'package:new_chatapp/features/contacts/data/repositories/contacts_repository_impl.dart';
import 'package:new_chatapp/features/conversation/data/datasources/conversation_remote_data_source.dart';
import 'package:new_chatapp/features/conversation/data/repositories/conversations_repository_ipml.dart';
import 'package:new_chatapp/features/group/data/datasources/group_remote_data_source.dart';
import 'package:new_chatapp/features/group/data/repositories/group_repository_impl.dart';
import 'package:new_chatapp/features/group_chat/data/datasources/group_chat_remote_data_source.dart';
import 'package:new_chatapp/features/group_chat/data/repositories/group_chat_repository_impl.dart';
import 'package:new_chatapp/features/chat/data/datasources/messages_remote_data_source.dart';
import 'package:new_chatapp/features/chat/data/repositories/message_repository_impl.dart';


void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // 1. Buat instance dari semua repository yang dibutuhkan oleh MyApp
    final authRepository = AuthRepositoryImpl(authRemoteDataSource: AuthRemoteDataSource());
    final academicRepository = AcademicRepositoryImpl(remoteDataSource: AcademicRemoteDataSource());
    final contactsRepository = ContactsRepositoryImpl(remoteDatasource: ContactsRemoteDataSource());
    final conversationsRepository = ConversationsRepositoryImpl(conversationRemoteDataSource: ConversationsRemoteDataSource());
    final groupRepository = GroupRepositoryImpl(remoteDataSource: GroupRemoteDataSource());
    final groupChatRepository = GroupChatRepositoryImpl(remoteDataSource: GroupChatRemoteDataSource());
    final messagesRepository = MessagesRepositoryImpl(remoteDataSource: MessagesRemoteDataSource());

    // 2. Build aplikasi kita dengan menyediakan semua repository tersebut
    await tester.pumpWidget(MyApp(
      authRepository: authRepository,
      academicRepository: academicRepository,
      contactsRepository: contactsRepository,
      conversationsRepository: conversationsRepository,
      groupRepository: groupRepository,
      groupChatRepository: groupChatRepository,
      messagesRepository: messagesRepository,
    ));

    // 3. Tes ini hanya memastikan aplikasi bisa berjalan dan menampilkan halaman login
    // tanpa error. Anda bisa menambahkan ekspektasi yang lebih spesifik jika perlu.
    // Contoh: expect(find.text('Login'), findsOneWidget);

    // Karena tes default mencari '0' dan '1' yang sudah tidak ada, kita hapus saja.
    // Tes ini sekarang hanya berfungsi sebagai "smoke test" untuk memastikan aplikasi
    // tidak crash saat startup.
  });
}
