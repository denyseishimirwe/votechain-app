import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/election_model.dart';
import '../bloc/admin_access_cubit.dart';
import '../bloc/admin_access_state.dart';
import '../bloc/dashboard_cubit.dart';
import '../bloc/dashboard_state.dart';
import 'create_election_page.dart';
import 'election_results_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminAccessCubit()),
        BlocProvider(create: (_) => DashboardCubit()),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () => context.read<DashboardCubit>().loadElections(),
          ),
        ],
      ),
      body: BlocBuilder<AdminAccessCubit, AdminAccessState>(
        builder: (context, accessState) {
          if (accessState is AdminAccessLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (accessState is AdminAccessDenied) {
            return const Center(
              child: Text('You are not authorized to view this page.'),
            );
          }

          // AdminAccessGranted — show dashboard content
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Create Election'),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateElectionPage(),
                      ),
                    );
                    // Refresh the list when returning from Create Election
                    if (context.mounted) {
                      context.read<DashboardCubit>().loadElections();
                    }
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  'Elections',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: BlocBuilder<DashboardCubit, DashboardState>(
                  builder: (context, state) {
                    if (state is DashboardLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is DashboardError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Failed to load elections: ${state.message}'),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () =>
                                  context.read<DashboardCubit>().loadElections(),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is DashboardLoaded) {
                      if (state.elections.isEmpty) {
                        return const Center(
                          child: Text(
                            'No elections yet.\nTap "Create Election" to get started.',
                            textAlign: TextAlign.center,
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: state.elections.length,
                        separatorBuilder: (_, i) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          return _ElectionCard(election: state.elections[i]);
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  final ElectionModel election;

  const _ElectionCard({required this.election});

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (election.status) {
      'live' => Colors.green,
      'closed' => Colors.grey,
      _ => Colors.orange, // draft
    };

    return Card(
      child: ListTile(
        title: Text(
          election.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Ends: ${election.endDate.toString().split(' ')[0]}',
        ),
        trailing: Chip(
          label: Text(
            election.status.toUpperCase(),
            style: const TextStyle(fontSize: 11, color: Colors.white),
          ),
          backgroundColor: statusColor,
          padding: EdgeInsets.zero,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ElectionResultsPage(
                electionId: election.electionId,
                electionTitle: election.title,
              ),
            ),
          );
        },
      ),
    );
  }
}
