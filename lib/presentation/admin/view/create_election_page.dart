import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/create_election_cubit.dart';
import '../bloc/create_election_state.dart';
import '../theme/admin_theme.dart';

class CreateElectionPage extends StatefulWidget {
  const CreateElectionPage({super.key});

  @override
  State<CreateElectionPage> createState() => _CreateElectionPageState();
}

class _CreateElectionPageState extends State<CreateElectionPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<TextEditingController> _candidateControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final controller in _candidateControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) return 'mm/dd/yyyy, --:-- --';
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final year = value.year.toString();
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour >= 12 ? 'PM' : 'AM';
    return '$month/$day/$year, $hour:$minute $period';
  }

  Future<void> _pickDateTime(bool isStart) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now())
        : (_endDate ?? DateTime.now().add(const Duration(days: 7)));

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AdminTheme.primary,
              surface: AdminTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AdminTheme.primary,
              surface: AdminTheme.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedTime == null) return;

    setState(() {
      final combined = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      if (isStart) {
        _startDate = combined;
      } else {
        _endDate = combined;
      }
    });
  }

  void _addCandidate() {
    setState(() {
      _candidateControllers.add(TextEditingController());
    });
  }

  void _removeCandidate(int index) {
    if (_candidateControllers.length <= 1) return;
    setState(() {
      _candidateControllers.removeAt(index).dispose();
    });
  }

  void _submit(BuildContext context) {
    context.read<CreateElectionCubit>().submitElection(
      title: _titleController.text,
      description: _descriptionController.text,
      startDate: _startDate ?? DateTime.now(),
      endDate: _endDate ?? DateTime.now().add(const Duration(days: 7)),
      candidateNames: _candidateControllers.map((c) => c.text).toList(),
      ballotType: 'single',
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateElectionCubit(),
      child: Scaffold(
        backgroundColor: AdminTheme.background,
        body: SafeArea(
          child: BlocConsumer<CreateElectionCubit, CreateElectionState>(
            listener: (context, state) {
              if (state is CreateElectionSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Election published!')),
                );
                Navigator.pop(context);
              }
              if (state is CreateElectionFailure) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            builder: (context, state) {
              final isSubmitting = state is CreateElectionSubmitting;

              return Column(
                children: [
                  _PageHeader(onBack: () => Navigator.pop(context)),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        const Text(
                          'Create Election',
                          style: AdminTheme.pageEyebrow,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Initialize Election',
                          style: AdminTheme.pageTitle,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Configure the cryptographic parameters for your new democratic event.',
                          style: AdminTheme.pageSubtitle,
                        ),
                        const SizedBox(height: 24),
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AdminSectionHeader(
                                icon: Icons.description_outlined,
                                title: 'Metadata',
                              ),
                              const SizedBox(height: 16),
                              AdminLabeledField(
                                label: 'Election Title',
                                child: TextField(
                                  controller: _titleController,
                                  style: AdminTheme.body,
                                  decoration: adminFieldDecoration(
                                    hintText: 'e.g. Student Council 2024',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              AdminLabeledField(
                                label: 'Detailed Description',
                                child: TextField(
                                  controller: _descriptionController,
                                  style: AdminTheme.body,
                                  maxLines: 4,
                                  decoration: adminFieldDecoration(
                                    hintText:
                                        'Provide context and rules for the voters...',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AdminSectionHeader(
                                icon: Icons.calendar_month_outlined,
                                title: 'Schedule',
                              ),
                              const SizedBox(height: 16),
                              AdminLabeledField(
                                label: 'Start Window',
                                child: _DateTimeField(
                                  value: _formatDateTime(_startDate),
                                  onTap: () => _pickDateTime(true),
                                ),
                              ),
                              const SizedBox(height: 16),
                              AdminLabeledField(
                                label: 'Conclusion Window',
                                child: _DateTimeField(
                                  value: _formatDateTime(_endDate),
                                  onTap: () => _pickDateTime(false),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AdminSectionHeader(
                                icon: Icons.tune,
                                title: 'Ballot Logic',
                              ),
                              const SizedBox(height: 16),
                              AdminLabeledField(
                                label: 'Voting Protocol',
                                child: DropdownButtonFormField<String>(
                                  initialValue: 'single',
                                  dropdownColor: AdminTheme.surface,
                                  style: AdminTheme.body,
                                  decoration: adminFieldDecoration(),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'single',
                                      child: Text('Single Choice'),
                                    ),
                                  ],
                                  onChanged: isSubmitting ? null : (_) {},
                                ),
                              ),
                              const SizedBox(height: 12),
                              const AdminInfoBanner(
                                message:
                                    'Crypto-signatures will be enforced based on selection.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        AdminCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AdminSectionHeader(
                                icon: Icons.groups_outlined,
                                title: 'Candidates',
                                trailing: OutlinedButton(
                                  onPressed: isSubmitting
                                      ? null
                                      : _addCandidate,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AdminTheme.primary,
                                    side: const BorderSide(
                                      color: AdminTheme.primary,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('+ Add New'),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ..._candidateControllers.asMap().entries.map(
                                (entry) => Padding(
                                  padding: EdgeInsets.only(
                                    bottom:
                                        entry.key ==
                                            _candidateControllers.length - 1
                                        ? 0
                                        : 12,
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 18,
                                        backgroundColor: AdminTheme.surfaceAlt,
                                        child: const Icon(
                                          Icons.person_outline,
                                          size: 18,
                                          color: AdminTheme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: entry.value,
                                          style: AdminTheme.body,
                                          decoration: adminFieldDecoration(
                                            hintText: 'Candidate Name or ID',
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed:
                                            isSubmitting ||
                                                _candidateControllers.length <=
                                                    1
                                            ? null
                                            : () => _removeCandidate(entry.key),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color:
                                              _candidateControllers.length <= 1
                                              ? AdminTheme.textMuted
                                              : AdminTheme.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _FooterBar(
                    isSubmitting: isSubmitting,
                    onDraft: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Draft saving is not available yet'),
                        ),
                      );
                    },
                    onPublish: isSubmitting ? null : () => _submit(context),
                    onCancel: isSubmitting
                        ? null
                        : () => Navigator.pop(context),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _PageHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AdminTheme.textPrimary),
          ),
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
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: AdminTheme.textSecondary,
            ),
          ),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AdminTheme.surfaceAlt,
            child: Icon(
              Icons.person_outline,
              size: 18,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  final String value;
  final VoidCallback onTap;

  const _DateTimeField({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPlaceholder = value.startsWith('mm/');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AdminTheme.inputFill,
          borderRadius: BorderRadius.circular(AdminTheme.inputRadius),
          border: Border.all(color: AdminTheme.surfaceBorder),
        ),
        child: Text(
          value,
          style: isPlaceholder ? AdminTheme.mutedBody : AdminTheme.body,
        ),
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  final bool isSubmitting;
  final VoidCallback? onDraft;
  final VoidCallback? onPublish;
  final VoidCallback? onCancel;

  const _FooterBar({
    required this.isSubmitting,
    required this.onDraft,
    required this.onPublish,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AdminTheme.background,
        border: Border(top: BorderSide(color: AdminTheme.surfaceBorder)),
      ),
      child: Row(
        children: [
          _FooterAction(
            icon: Icons.save_outlined,
            label: 'Draft',
            onPressed: onDraft,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: isSubmitting
                ? const Center(child: CircularProgressIndicator())
                : AdminPrimaryButton(
                    onPressed: onPublish,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Publish to Blockchain',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.rocket_launch_outlined, size: 18),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          _FooterAction(
            icon: Icons.close,
            label: 'Cancel',
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _FooterAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AdminTheme.textSecondary),
            const SizedBox(height: 4),
            Text(label, style: AdminTheme.mutedBody.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
