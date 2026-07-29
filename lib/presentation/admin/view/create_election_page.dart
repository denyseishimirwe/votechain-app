import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/create_election_cubit.dart';
import '../bloc/create_election_state.dart';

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
        appBar: AppBar(title: const Text('Create Election')),
        body: BlocConsumer<CreateElectionCubit, CreateElectionState>(
          listener: (context, state) {
            if (state is CreateElectionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Election published!')),
              );
              Navigator.pop(context);
            }
            if (state is CreateElectionFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    decoration:
                        const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    title: Text(_startDate == null
                        ? 'Pick start date'
                        : 'Start: ${_startDate.toString().split(' ')[0]}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(true),
                  ),
                  ListTile(
                    title: Text(_endDate == null
                        ? 'Pick end date'
                        : 'End: ${_endDate.toString().split(' ')[0]}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () => _pickDate(false),
                  ),
                  const SizedBox(height: 12),
                  const Text('Candidates',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ..._candidateControllers.map((c) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: TextField(
                          controller: c,
                          decoration:
                              const InputDecoration(labelText: 'Candidate name'),
                        ),
                      )),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _candidateControllers.add(TextEditingController());
                      });
                    },
                    child: const Text('+ Add another candidate'),
                  ),
                  const SizedBox(height: 20),
                  state is CreateElectionSubmitting
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: () {
                            context.read<CreateElectionCubit>().submitElection(
                                  title: _titleController.text,
                                  description: _descriptionController.text,
                                  startDate: _startDate ?? DateTime.now(),
                                  endDate: _endDate ??
                                      DateTime.now().add(const Duration(days: 7)),
                                  candidateNames: _candidateControllers
                                      .map((c) => c.text)
                                      .toList(),
                                );
                          },
                          child: const Text('Publish Election'),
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