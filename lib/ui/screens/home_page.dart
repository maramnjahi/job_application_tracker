import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/job_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../models/job_application.dart';
import '../widgets/job_form_sheet.dart';
import 'calendar_tab.dart';
import 'job_details_screen.dart';
import 'list_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<JobController>();

    return Scaffold(
      appBar: _tab == 0 ? _buildAppBar() : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(),
      body: _tab == 0
          ? ListTab(
              controller: controller,
              onTap: (job) => _openDetails(context, job),
            )
          : CalendarTab(
              controller: controller,
              onTap: (job) => _openDetails(context, job),
            ),
    );
  }

  AppBar _buildAppBar() {
    final controller = Get.find<JobController>();
    return AppBar(
      title: const Text('Activity'),
      actions: [
        IconButton(
          icon: Obx(() {
            final theme = Get.find<ThemeController>();
            return Icon(theme.isDarkMode.value
                ? Icons.light_mode
                : Icons.dark_mode);
          }),
          onPressed: () =>
              Get.find<ThemeController>().toggleTheme(),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: Obx(() {
          final selectedStatus = controller.statusFilter.value;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _filterChip('All', selectedStatus == null, () {
                  controller.statusFilter.value = null;
                }),
                const SizedBox(width: 8),
                ...JobStatus.values.map((status) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _filterChip(
                    status.label,
                    selectedStatus == status,
                    () => controller.statusFilter.value = status,
                  ),
                )),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected 
              ? Theme.of(context).colorScheme.primary 
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected 
                ? Theme.of(context).colorScheme.primary 
                : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected 
                ? Colors.white 
                : Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }

  BottomAppBar _buildBottomBar() {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(_tab == 0 ? Icons.home : Icons.home_outlined),
            onPressed: () => setState(() => _tab = 0),
          ),
          IconButton(
            icon:
                Icon(_tab == 1 ? Icons.calendar_today : Icons.calendar_today_outlined),
            onPressed: () => setState(() => _tab = 1),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context,
      {JobApplication? initial}) async {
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
        child: JobFormSheet(initial: initial),
      ),
    );
  }

  void _openDetails(BuildContext context, JobApplication job) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JobDetailsScreen(jobId: job.id),
      ),
    );
  }
}
