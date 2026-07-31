import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/preferences_service.dart';
import '../../../data/models/election_model.dart';
import '../bloc/voter_home_cubit.dart';
import '../bloc/voter_home_state.dart';
import '../theme/voter_theme.dart';
import 'ballot_page.dart';
import 'qr_pass_page.dart';

class VoterHomePage extends StatelessWidget {
  const VoterHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VoterHomeCubit()..loadElections(),
      child: const VoterHomeView(),
    );
  }
}

/// Exposed for widget tests — body without creating a new Cubit.
class VoterHomeView extends StatefulWidget {
  const VoterHomeView({super.key});

  @override
  State<VoterHomeView> createState() => _VoterHomeViewState();
}

class _VoterHomeViewState extends State<VoterHomeView> {
  String? _lastReceipt;
  bool _compactHome = false;

  @override
  void initState() {
    super.initState();
    _loadLocalPrefs();
  }

  Future<void> _loadLocalPrefs() async {
    final prefs = PreferencesService.instance;
    final receipt = await prefs.getLastReceiptHash();
    final compact = await prefs.getCompactHome();
    if (!mounted) return;
    setState(() {
      _lastReceipt = receipt;
      _compactHome = compact;
    });
  }

  Future<void> _openPreferences() async {
    final prefs = PreferencesService.instance;
    var remember = await prefs.getRememberEmail();
    var saveReceipts = await prefs.getSaveReceiptsLocally();
    var compact = await prefs.getCompactHome();

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VoterTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Voter preferences', style: VoterTheme.cardTitle),
                    const SizedBox(height: 8),
                    const Text(
                      'Saved on this device with SharedPreferences.',
                      style: VoterTheme.body,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Remember email',
                        style: VoterTheme.cardTitle,
                      ),
                      subtitle: const Text(
                        'Prefill login email after restart',
                        style: VoterTheme.muted,
                      ),
                      value: remember,
                      activeThumbColor: VoterTheme.primary,
                      onChanged: (v) async {
                        await prefs.setRememberEmail(v);
                        setModalState(() => remember = v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Save receipts locally',
                        style: VoterTheme.cardTitle,
                      ),
                      subtitle: const Text(
                        'Keep last receipt hash on device',
                        style: VoterTheme.muted,
                      ),
                      value: saveReceipts,
                      activeThumbColor: VoterTheme.primary,
                      onChanged: (v) async {
                        await prefs.setSaveReceiptsLocally(v);
                        setModalState(() => saveReceipts = v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Compact election list',
                        style: VoterTheme.cardTitle,
                      ),
                      subtitle: const Text(
                        'Tighter spacing on home',
                        style: VoterTheme.muted,
                      ),
                      value: compact,
                      activeThumbColor: VoterTheme.primary,
                      onChanged: (v) async {
                        await prefs.setCompactHome(v);
                        setModalState(() => compact = v);
                        setState(() => _compactHome = v);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    await _loadLocalPrefs();
  }

  String get _greetingName {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'Voter';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VoterTheme.background,
      body: SafeArea(
        child: BlocBuilder<VoterHomeCubit, VoterHomeState>(
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: VoterTheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: VoterTheme.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: VoterTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('VoteChain', style: VoterTheme.cardTitle),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Preferences',
                        onPressed: _openPreferences,
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Voter ID Pass',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const QrPassPage(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.qr_code_2,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: () =>
                            context.read<VoterHomeCubit>().loadElections(),
                        icon: const Icon(
                          Icons.refresh,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(
                          Icons.logout,
                          color: VoterTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, VoterHomeState state) {
    if (state is VoterHomeLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is VoterHomeError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: VoterTheme.danger,
              ),
              const SizedBox(height: 12),
              const Text(
                'Could not load elections',
                style: VoterTheme.sectionTitle,
              ),
              const SizedBox(height: 8),
              Text(
                state.message,
                style: VoterTheme.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: VoterTheme.primary,
                ),
                onPressed: () => context.read<VoterHomeCubit>().loadElections(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is VoterHomeLoaded) {
      final spacing = _compactHome ? 8.0 : 12.0;
      return RefreshIndicator(
        color: VoterTheme.primary,
        onRefresh: () => context.read<VoterHomeCubit>().loadElections(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Hello $_greetingName', style: VoterTheme.pageTitle),
            const SizedBox(height: 8),
            const Text(
              'Cast your secure ballot in live campus elections.',
              style: VoterTheme.body,
            ),
            if (_lastReceipt != null && _lastReceipt!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: VoterTheme.surface,
                  borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
                  border: Border.all(color: VoterTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('LAST SAVED RECEIPT', style: VoterTheme.muted),
                    const SizedBox(height: 6),
                    Text(
                      _lastReceipt!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: VoterTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text('Available Elections', style: VoterTheme.sectionTitle),
            SizedBox(height: spacing),
            if (state.elections.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VoterTheme.surface,
                  borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
                  border: Border.all(color: VoterTheme.border),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.how_to_vote_outlined,
                      size: 40,
                      color: VoterTheme.textMuted,
                    ),
                    SizedBox(height: 12),
                    Text('No elections yet', style: VoterTheme.cardTitle),
                    SizedBox(height: 6),
                    Text(
                      'When an admin publishes a live election, it will appear here.',
                      style: VoterTheme.body,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...state.elections.map(
                (election) => Padding(
                  padding: EdgeInsets.only(bottom: spacing),
                  child: _ElectionCard(
                    election: election,
                    alreadyVoted: state.votedElectionIds.contains(
                      election.electionId,
                    ),
                    compact: _compactHome,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _ElectionCard extends StatelessWidget {
  const _ElectionCard({
    required this.election,
    required this.alreadyVoted,
    this.compact = false,
  });

  final ElectionModel election;
  final bool alreadyVoted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: VoterTheme.surface,
      borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BallotPage(
                electionId: election.electionId,
                electionTitle: election.title,
              ),
            ),
          );
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(compact ? 12 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(VoterTheme.cardRadius),
            border: Border.all(color: VoterTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(election.title, style: VoterTheme.cardTitle),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (alreadyVoted
                                  ? VoterTheme.accent
                                  : VoterTheme.primary)
                              .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alreadyVoted ? 'VOTED' : 'LIVE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: alreadyVoted
                            ? VoterTheme.accent
                            : VoterTheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (!compact && election.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  election.description,
                  style: VoterTheme.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              SizedBox(height: compact ? 8 : 12),
              Text(
                'Ends ${_formatDate(election.endDate)}',
                style: VoterTheme.muted,
              ),
              SizedBox(height: compact ? 10 : 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: VoterTheme.primary,
                    foregroundColor: VoterTheme.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BallotPage(
                          electionId: election.electionId,
                          electionTitle: election.title,
                        ),
                      ),
                    );
                  },
                  child: Text(alreadyVoted ? 'View ballot' : 'Vote now'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
}
