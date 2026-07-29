import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/admin_access_cubit.dart';
import '../bloc/admin_access_state.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminAccessCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: BlocBuilder<AdminAccessCubit, AdminAccessState>(
          builder: (context, state) {
            if (state is AdminAccessLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is AdminAccessDenied) {
              return const Center(
                child: Text('You are not authorized to view this page.'),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      // TODO: navigate to Create Election screen
                    },
                    child: const Text('Create Election'),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: Text('Elections list will go here'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}