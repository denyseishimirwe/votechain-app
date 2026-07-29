import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/election_model.dart';
import '../theme/admin_theme.dart';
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
      backgroundColor: AdminTheme.background,
      appBar: adminAppBar(
        title: 'Admin Dashboard',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AdminTheme.textPrimary),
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
              child: Text(
                'You are not authorized to view this page.',
                style: AdminTheme.body,
              ),
            );
          }

          // AdminAccessGranted — show dashboard content
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: AdminPrimaryButton(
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
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 18),
                      SizedBox(width: 8),
                      Text('Create Election'),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('ELECTIONS', style: AdminTheme.sectionLabel),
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
                            Text(
                              'Failed to load elections: ${state.message}',
                              style: AdminTheme.mutedBody,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            AdminSecondaryButton(
                              onPressed: () => context
                                  .read<DashboardCubit>()
                                  .loadElections(),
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
                            style: AdminTheme.mutedBody,
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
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
    return AdminCard(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AdminTheme.cardRadius),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AdminTheme.surfaceAlt,
                    borderRadius: BorderRadius.circular(AdminTheme.badgeRadius),
                    border: Border.all(color: AdminTheme.surfaceBorder),
                  ),
                  child: const Icon(
                    Icons.how_to_vote_outlined,
                    size: 18,
                    color: AdminTheme.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(election.title, style: AdminTheme.cardTitle),
                ),
                AdminStatusBadge(status: election.status),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Ends: ${election.endDate.toString().split(' ')[0]}',
              style: AdminTheme.mutedBody,
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: AdminPrimaryButton(
                onPressed: () {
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
                child: const Text('View Results'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
