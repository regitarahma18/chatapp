import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_chatapp/core/theme.dart';
import 'package:new_chatapp/features/academic/domain/entities/fakultas_entity.dart';
import 'package:new_chatapp/features/academic/domain/entities/prodi_entity.dart';
import 'package:new_chatapp/features/academic/presentation/bloc/academic_bloc.dart';
import 'package:new_chatapp/features/academic/presentation/bloc/academic_event.dart';
import 'package:new_chatapp/features/academic/presentation/bloc/academic_state.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_event.dart';
import 'package:new_chatapp/features/auth/presentation/bloc/auth_state.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/auth_button.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/auth_input_field.dart';
import 'package:new_chatapp/features/auth/presentation/widgets/login_prompt.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  FakultasEntity? _selectedFakultas;
  ProdiEntity? _selectedProdi;
  String? _selectedRole;
  final List<String> _roleOptions = ['mahasiswa', 'dosen', 'tendik'];

  @override
  void initState() {
    super.initState();
    context.read<AcademicBloc>().add(LoadFakultas());
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRegister() {
    if (_selectedProdi == null || _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fakultas, Prodi, dan Role harus diisi')),
      );
      return;
    }

    context.read<AuthBloc>().add(
      RegisterEvent(
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        prodiId: _selectedProdi!.id,
        role: _selectedRole!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthInputField(hint: 'Username',
                    icon: Icons.person_outline,
                    controller: _usernameController),
                const SizedBox(height: 20,),
                AuthInputField(hint: 'Email',
                    icon: Icons.email_outlined,
                    controller: _emailController),
                const SizedBox(height: 20,),
                AuthInputField(hint: 'Password',
                  icon: Icons.lock_outline,
                  controller: _passwordController,
                  isPassword: true,),
                const SizedBox(height: 20,),

                BlocBuilder<AcademicBloc, AcademicState>(
                  builder: (context, state) {
                    if (state is AcademicLoading && _selectedFakultas == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is FakultasLoaded) {
                      return Column(
                        children: [
                          _buildFakultasDropdown(state.fakultas),
                          const SizedBox(height: 20),
                          _buildProdiDropdown(state),
                        ],
                      );
                    }
                    if (state is AcademicError) {
                      return Text(state.message,
                          style: const TextStyle(color: Colors.red));
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 20),
                _buildRoleDropdown(),
                const SizedBox(height: 30),

                BlocConsumer<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return AuthButton(text: 'Register', onPressed: _onRegister);
                  },
                  listener: (context, state) {
                    if (state is AuthSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Registrasi berhasil! Silakan login.')),
                      );
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/login', (route) => false);
                    } else if (state is AuthFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.error)),
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),
                LoginPrompt(
                  title: 'Already have an account? ',
                  subtitle: 'Click here to login',
                  onTap: () => Navigator.pushNamed(context, '/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFakultasDropdown(List<FakultasEntity> fakultas) {
    return DropdownButtonFormField<FakultasEntity>(
      isExpanded: true,
      value: _selectedFakultas,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: const InputDecoration(
        hintText: 'Pilih Fakultas',
        prefixIcon: Icon(Icons.school_outlined, color: DefaultColors.greyText),
      ),
      items: fakultas.map((f) {
        return DropdownMenuItem(value: f, child: Text(f.namaFakultas, overflow: TextOverflow.ellipsis));
      }).toList(),
      onChanged: (fakultas) {
        setState(() {
          _selectedFakultas = fakultas;
          _selectedProdi = null;
        });
        if (fakultas != null) {
          context.read<AcademicBloc>().add(SelectFakultas(fakultas.id));
        }
      },
    );
  }

  Widget _buildProdiDropdown(FakultasLoaded state) {
    final bool isLoading = state is ProdiLoading;
    final bool isLoaded = state is ProdiLoaded;
    final bool isEnabled = _selectedFakultas != null;

    List<ProdiEntity> prodiList = [];
    if (isLoaded) {
      prodiList = (state as ProdiLoaded).prodi;
    }

    return DropdownButtonFormField<ProdiEntity>(
      isExpanded: true,
      value: _selectedProdi,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Pilih Program Studi',
        prefixIcon: isLoading
            ? Container(
            padding: const EdgeInsets.all(12.0),
            child: const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
        )
            : const Icon(Icons.groups_outlined, color: DefaultColors.greyText),
        enabled: isEnabled,
      ),
      items: prodiList.map((p) {
        return DropdownMenuItem(value: p, child: Text(p.namaProdi, overflow: TextOverflow.ellipsis));
      }).toList(),
      onChanged: isEnabled && isLoaded ? (prodi) {
        setState(() {
          _selectedProdi = prodi;
        });
      } : null,
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _selectedRole,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: const InputDecoration(
        hintText: 'Pilih Peran',
        prefixIcon: Icon(Icons.badge_outlined, color: DefaultColors.greyText),
      ),
      items: _roleOptions.map((role) {
        return DropdownMenuItem(value: role, child: Text(role.toUpperCase()));
      }).toList(),
      onChanged: (role) {
        setState(() {
          _selectedRole = role;
        });
      },
    );
  }
}
