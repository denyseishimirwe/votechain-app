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

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateElectionCubit(),
      child: Scaffold(
        backgroundColor: AdminTheme.background,
        appBar: adminAppBar(title: 'Create Election'),
        body: BlocConsumer<CreateElectionCubit, CreateElectionState>(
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
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  const Text('METADATA', style: AdminTheme.sectionLabel),
                  const SizedBox(height: 8),
                  AdminCard(
                    child: Column(
                      children: [
                        TextField(
                          controller: _titleController,
                          style: AdminTheme.body,
                          decoration: adminInputDecoration(labelText: 'Title'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _descriptionController,
                          style: AdminTheme.body,
                          decoration: adminInputDecoration(
                            labelText: 'Description',
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('SCHEDULE', style: AdminTheme.sectionLabel),
                  const SizedBox(height: 8),
                  AdminCard(
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AdminTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(
                              AdminTheme.inputRadius,
                            ),
                            border: Border.all(color: AdminTheme.surfaceBorder),
                          ),
                          child: ListTile(
                            title: Text(
                              _startDate == null
                                  ? 'Pick start date'
                                  : 'Start: ${_startDate.toString().split(' ')[0]}',
                              style: AdminTheme.body,
                            ),
                            trailing: const Icon(
                              Icons.calendar_today,
                              color: AdminTheme.textSecondary,
                            ),
                            onTap: () => _pickDate(true),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: AdminTheme.surfaceAlt,
                            borderRadius: BorderRadius.circular(
                              AdminTheme.inputRadius,
                            ),
                            border: Border.all(color: AdminTheme.surfaceBorder),
                          ),
                          child: ListTile(
                            title: Text(
                              _endDate == null
                                  ? 'Pick end date'
                                  : 'End: ${_endDate.toString().split(' ')[0]}',
                              style: AdminTheme.body,
                            ),
                            trailing: const Icon(
                              Icons.calendar_today,
                              color: AdminTheme.textSecondary,
                            ),
                            onTap: () => _pickDate(false),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('CANDIDATES', style: AdminTheme.sectionLabel),
                  const SizedBox(height: 8),
                  AdminCard(
                    child: Column(
                      children: [
                        ..._candidateControllers.asMap().entries.map(
                          (entry) => Padding(
                            padding: EdgeInsets.only(
                              bottom:
                                  entry.key == _candidateControllers.length - 1
                                  ? 0
                                  : 10,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AdminTheme.surfaceAlt,
                                  child: const Icon(
                                    Icons.person_outline,
                                    size: 16,
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: entry.value,
                                    style: AdminTheme.body,
                                    decoration: adminInputDecoration(
                                      labelText: 'Candidate name',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: AdminSecondaryButton(
                            onPressed: () {
                              setState(() {
                                _candidateControllers.add(
                                  TextEditingController(),
                                );
                              });
                            },
                            child: const Text('+ Add another candidate'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  state is CreateElectionSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: double.infinity,
                          child: AdminPrimaryButton(
                            onPressed: () {
                              context
                                  .read<CreateElectionCubit>()
                                  .submitElection(
                                    title: _titleController.text,
                                    description: _descriptionController.text,
                                    startDate: _startDate ?? DateTime.now(),
                                    endDate:
                                        _endDate ??
                                        DateTime.now().add(
                                          const Duration(days: 7),
                                        ),
                                    candidateNames: _candidateControllers
                                        .map((c) => c.text)
                                        .toList(),
                                  );
                            },
                            child: const Text('Publish Election'),
                          ),
                        ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
