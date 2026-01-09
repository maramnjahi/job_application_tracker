import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/job_controller.dart';
import '../../models/job_application.dart';
import '../widgets/job_card.dart';
import '../widgets/job_form_sheet.dart';

class ListTab extends StatefulWidget {
  const ListTab({required this.controller, required this.onTap, super.key});

  final JobController controller;
  final void Function(JobApplication) onTap;

  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  final _queryController = TextEditingController();
  final _query = ''.obs;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _queryController,
            onChanged: (v) => _query.value = v,
            decoration: InputDecoration(
              hintText: 'Search jobs...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _queryController.clear();
                        _query.value = '';
                      },
                      child: const Icon(Icons.close_rounded),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Theme.of(context).cardColor,
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            var jobs = widget.controller.filteredJobs;
            if (_query.isNotEmpty) {
              final q = _query.value.toLowerCase();
              jobs = jobs
                  .where((j) => j.company.toLowerCase().contains(q) || j.position.toLowerCase().contains(q))
                  .toList();
            }
            if (jobs.isEmpty) {
              return Center(
                child: Text('No jobs found',
                    style: Theme.of(context).textTheme.bodyMedium),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              physics: const BouncingScrollPhysics(),
              itemCount: jobs.length,
              itemBuilder: (_, i) => JobCard(
                job: jobs[i],
                onTap: () => widget.onTap(jobs[i]),
                onEdit: () => _openForm(jobs[i]),
                onDelete: () => widget.controller.deleteJob(jobs[i].id),
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _openForm(JobApplication job) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).cardTheme.color,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: JobFormSheet(initial: job),
      ),
    );
  }
}
