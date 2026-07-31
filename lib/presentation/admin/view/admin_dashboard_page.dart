import 'package:firebase_auth/firebase_auth.dart';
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

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  int _navIndex = 0;

  Future<void> _openCreateElection() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateElectionPage()),
    );
    if (mounted) {
      context.read<DashboardCubit>().loadElections();
    }
  }

  Future<void> _openResultsPicker() async {
    final dashState = context.read<DashboardCubit>().state;
    if (dashState is! DashboardLoaded || dashState.elections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No elections yet. Create one from Home or Vote.'),
        ),
      );
      return;
    }

    final elections = dashState.elections;
    final selected = await showModalBottomSheet<ElectionModel>(
      context: context,
      backgroundColor: AdminTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text('Select election', style: AdminTheme.cardTitle),
              ),
              ...elections.map(
                (e) => ListTile(
                  title: Text(e.title, style: AdminTheme.body),
                  subtitle: Text(
                    e.status,
                    style: AdminTheme.mutedBody.copyWith(fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AdminTheme.textSecondary,
                  ),
                  onTap: () => Navigator.pop(ctx, e),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ElectionResultsPage(
          electionId: selected.electionId,
          electionTitle: selected.title,
        ),
      ),
    );
  }

  void _openProfile() {
    final user = FirebaseAuth.instance.currentUser;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AdminTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin profile', style: AdminTheme.cardTitle),
                const SizedBox(height: 16),
                Text(
                  user?.displayName?.isNotEmpty == true
                      ? user!.displayName!
                      : 'Admin',
                  style: AdminTheme.body,
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'No email',
                  style: AdminTheme.mutedBody,
                ),
                const SizedBox(height: 4),
                Text(
                  'Role: admin',
                  style: AdminTheme.mutedBody.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: AdminPrimaryButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      FirebaseAuth.instance.signOut();
                    },
                    child: const Text('Sign out'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onNavTap(int index) {
    if (index == 0) {
      setState(() => _navIndex = 0);
      return;
    }

    if (index == 1) {
      setState(() => _navIndex = 1);
      _openCreateElection().then((_) {
        if (mounted) setState(() => _navIndex = 0);
      });
      return;
    }

    if (index == 2) {
      setState(() => _navIndex = 2);
      _openResultsPicker().then((_) {
        if (mounted) setState(() => _navIndex = 0);
      });
      return;
    }

    if (index == 3) {
      setState(() => _navIndex = 3);
      _openProfile();
      setState(() => _navIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: SafeArea(
        child: BlocBuilder<AdminAccessCubit, AdminAccessState>(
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

            return Column(
              children: [
                const _DashboardHeader(),
                Expanded(
                  child: BlocBuilder<DashboardCubit, DashboardState>(
                    builder: (context, state) {
                      if (state is DashboardLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is DashboardError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Failed to load dashboard: ${state.message}',
                                  style: AdminTheme.mutedBody,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                AdminSecondaryButton(
                                  onPressed: () => context
                                      .read<DashboardCubit>()
                                      .loadElections(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (state is DashboardLoaded) {
                        return RefreshIndicator(
                          onRefresh: () =>
                              context.read<DashboardCubit>().loadElections(),
                          color: AdminTheme.primary,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                            children: [
                              const Text(
                                'Welcome Admin',
                                style: AdminTheme.pageTitle,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Institutional monitoring and blockchain governance dashboard.',
                                style: AdminTheme.pageSubtitle,
                              ),
                              const SizedBox(height: 20),
                              _StatsRow(state: state),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  const Text(
                                    'Active Elections',
                                    style: AdminTheme.cardTitle,
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: _openCreateElection,
                                    child: const Text(
                                      '+ Create New',
                                      style: TextStyle(
                                        color: AdminTheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (state.elections.isEmpty)
                                AdminCard(
                                  child: Text(
                                    'No elections yet. Tap "+ Create New" to initialize your first election.',
                                    style: AdminTheme.mutedBody,
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              else
                                ...state.elections.map(
                                  (election) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _ElectionCard(election: election),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              const _SystemLogsCard(),
                              const SizedBox(height: 12),
                              const _NodeStatusCard(),
                            ],
                          ),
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
      ),
      bottomNavigationBar: _AdminBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 16, 0),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AdminTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AdminTheme.primary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 18,
              color: AdminTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          const Text('VoteChain', style: AdminTheme.cardTitle),
          const Spacer(),
          IconButton(
            onPressed: () => context.read<DashboardCubit>().loadElections(),
            icon: const Icon(Icons.refresh, color: AdminTheme.textSecondary),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: AdminTheme.textSecondary,
            ),
          ),
          const CircleAvatar(
            radius: 18,
            backgroundColor: AdminTheme.primary,
            child: Text(
              'AD',
              style: TextStyle(
                color: AdminTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final DashboardLoaded state;

  const _StatsRow({required this.state});

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final votersLabel = state.totalVoters != null
        ? _formatNumber(state.totalVoters!)
        : '—';
    final turnout = state.turnoutPercent;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _StatCard(
            label: 'Total Voters',
            value: votersLabel,
            trailing: state.totalVoters != null
                ? const Text(
                    '+4.2%',
                    style: TextStyle(
                      color: AdminTheme.accentOrange,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Votes Cast',
            value: _formatNumber(state.votesCast),
            trailing: const Text(
              'VERIFIED',
              style: TextStyle(
                color: AdminTheme.statusLive,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          _StatCard(
            label: 'Turnout %',
            value: turnout != null ? '${turnout.toStringAsFixed(1)}%' : '—',
            progress: turnout != null ? (turnout / 100).clamp(0.0, 1.0) : null,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  final double? progress;

  const _StatCard({
    required this.label,
    required this.value,
    this.trailing,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.cardRadius),
        border: Border.all(color: AdminTheme.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AdminTheme.mutedBody.copyWith(fontSize: 11),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textPrimary,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: AdminTheme.surfaceAlt,
                color: AdminTheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ElectionCard extends StatelessWidget {
  final ElectionModel election;

  const _ElectionCard({required this.election});

  String _dateLine() {
    final normalized = election.status.toLowerCase();

    if (normalized == 'live') {
      return 'Ends: ${_formatDate(election.endDate)}';
    }
    if (normalized == 'closed') {
      return 'Finalized: ${_formatDate(election.endDate)}';
    }
    return 'Starts: ${_formatDate(election.startDate)}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }

  bool get _isLive => election.status.toLowerCase() == 'live';
  bool get _isClosed => election.status.toLowerCase() == 'closed';

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(election.title, style: AdminTheme.cardTitle),
              ),
              AdminStatusBadge(status: election.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(_dateLine(), style: AdminTheme.mutedBody),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AdminSecondaryButton(
                  onPressed: _isLive
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Edit coming soon')),
                          );
                        }
                      : null,
                  child: Text(_isClosed ? 'Archive' : 'Edit'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminPrimaryButton(
                  onPressed: (_isLive || _isClosed)
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ElectionResultsPage(
                                electionId: election.electionId,
                                electionTitle: election.title,
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Text(
                    _isClosed ? 'View Analytics' : 'View Results',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SystemLogsCard extends StatelessWidget {
  const _SystemLogsCard();

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.schedule, size: 18, color: AdminTheme.primary),
              SizedBox(width: 8),
              Text('System Logs', style: AdminTheme.cardTitle),
            ],
          ),
          const SizedBox(height: 14),
          _LogRow(text: 'Block #482,910 validated', time: '2 mins ago'),
          const SizedBox(height: 10),
          _LogRow(
            text: 'New admin user added: @sarah_dean',
            time: '15 mins ago',
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final String text;
  final String time;

  const _LogRow({required this.text, required this.time});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text, style: AdminTheme.body)),
        Text(time, style: AdminTheme.mutedBody.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _NodeStatusCard extends StatelessWidget {
  const _NodeStatusCard();

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AdminTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  color: AdminTheme.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Secure Node Status', style: AdminTheme.cardTitle),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'All 12 decentralized nodes are currently synchronized and verified.',
            style: AdminTheme.mutedBody,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              4,
              (i) => Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == 0 ? AdminTheme.primary : AdminTheme.textMuted,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AdminBottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.how_to_vote_outlined, 'Vote'),
      (Icons.bar_chart_outlined, 'Results'),
      (Icons.person_outline, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AdminTheme.surface,
        border: Border(top: BorderSide(color: AdminTheme.surfaceBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final (icon, label) = items[index];
              final isActive = index == currentIndex;

              return InkWell(
                onTap: () => onTap(index),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: isActive
                            ? const BoxDecoration(
                                color: AdminTheme.primary,
                                shape: BoxShape.circle,
                              )
                            : null,
                        child: Icon(
                          icon,
                          size: 22,
                          color: isActive
                              ? AdminTheme.textPrimary
                              : AdminTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          color: isActive
                              ? AdminTheme.primary
                              : AdminTheme.textSecondary,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
