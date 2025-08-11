import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:new_chatapp/core/socket_service.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/auth_button.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/auth_input_field.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/login_prompt.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _storage = FlutterSecureStorage();



  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin(){
    BlocProvider.of<AuthBloc>(context).add(
      LoginEvent(
          email: _emailController.text,
          password: _passwordController.text
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthInputField(hint: 'Email', icon: Icons.email, controller: _emailController),
              SizedBox(height: 20,),
              AuthInputField(hint: 'Password', icon: Icons.lock, controller: _passwordController, isPassword: true),
              SizedBox(height: 20,),
              BlocConsumer<AuthBloc, AuthState>(
                  builder: (context, state){
                    if(state is AuthLoading) {
                      return Center(child: CircularProgressIndicator(),);
                    }
                    return AuthButton(
                        text: 'Login',
                        onPressed: _onLogin
                    );
                  },
                  listener: (context, state) async {
                    if(state is AuthSuccess){
                      final userId = await _storage.read(key: 'userId');
                      if (userId != null) {
                        SocketService().socket.emit('joinAllGroups', {'userId': userId});
                      }
                      Navigator.pushNamedAndRemoveUntil(context, '/conversationPage', (route) => false);
                    } else if (state is AuthFailure){
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.error)),
                      );
                    }
                  }
              ),
              SizedBox(height: 20,),
              LoginPrompt(
                  title: "Don't have an account?",
                  subtitle: 'Click here to register',
                  onTap: (){
                    Navigator.pushNamed(context, '/register');
                  }
              )
            ],
          ),
        ),
      ),
    );
  }

}
