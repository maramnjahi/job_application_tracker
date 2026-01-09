import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../controllers/job_controller.dart';
import '../../models/job_application.dart';
import '../widgets/job_form_sheet.dart';

class JobDetailsScreen extends StatelessWidget {
  const JobDetailsScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JobController>();
    final fmt = DateFormat.yMMMd();

    return Scaffold(
      body: Obx(() {
        final job = controller.jobs.firstWhereOrNull((j) => j.id == jobId);

        if (job == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pop(context);
          });
          return const Center(child: CircularProgressIndicator());
        }

        final initial = job.company.isEmpty ? '?' : job.company[0].toUpperCase();
        final color = AppColors.colorFromString(job.company);
        final daysLeft = job.deadline?.difference(DateTime.now()).inDays;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Back button
              Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: const Icon(Icons.arrow_back, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildHeader(context, job, initial, color),
              const SizedBox(height: 20),
              _buildDates(context, job, fmt, daysLeft),
              const SizedBox(height: 20),
              if (job.notes != null && job.notes!.isNotEmpty)
                _buildNotes(context, job),
              const SizedBox(height: 20),
              // Edit button
              ElevatedButton.icon(
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => JobFormSheet(initial: job),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: job.status.color,
                ),
                icon: const Icon(Icons.edit, size: 18),
                label: const Text('Edit Application'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    JobApplication job,
    String initial,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          // Colorful avatar with gradient
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.6)],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            job.company,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            job.position,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: job.status.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              job.status.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: job.status.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDates(
    BuildContext context,
    JobApplication job,
    DateFormat fmt,
    int? daysLeft,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          _dateRow(
            Icons.calendar_today,
            'Applied',
            fmt.format(job.createdAt),
            context,
            color: Colors.blue,
          ),
          if (job.deadline != null) ...[
            const Divider(height: 20),
            _dateRow(
              Icons.flag,
              'Deadline',
              fmt.format(job.deadline!),
              context,
              color: Colors.amber,
              subtitle: daysLeft != null && daysLeft > 0
                  ? '$daysLeft days left'
                  : null,
            ),
          ],
          if (job.interviewDate != null) ...[
            const Divider(height: 20),
            _dateRow(
              Icons.event,
              'Interview',
              fmt.format(job.interviewDate!),
              context,
              color: Colors.green,
            ),
          ],
        ],
      ),
    );
  }

  Widget _dateRow(
    IconData icon,
    String label,
    String date,
    BuildContext context, {
    Color? color,
    String? subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (color ?? Colors.grey).withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color ?? Colors.grey),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              date,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildNotes(BuildContext context, JobApplication job) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.notes, size: 18, color: Colors.purple),
              ),
              const SizedBox(width: 10),
              const Text(
                'Notes',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            job.notes!,
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }
}
