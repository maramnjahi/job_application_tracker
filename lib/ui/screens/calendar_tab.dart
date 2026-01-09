import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../controllers/job_controller.dart';
import '../../models/job_application.dart';
import '../widgets/job_card.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({required this.controller, required this.onTap, super.key});

  final JobController controller;
  final void Function(JobApplication) onTap;

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late CalendarFormat _format;
  double _sheetHeight = 0.3;

  @override
  void initState() {
    super.initState();
    _format = CalendarFormat.month;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Obx(() {
      final selectedDay = widget.controller.selectedDay.value;
      final focusedDay = widget.controller.focusedDay.value;
      final events = widget.controller.eventsForDay(selectedDay);

      return Stack(
        children: [
          // Calendar (will be hidden when sheet expands)
          TableCalendar<JobApplication>(
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2035),
            focusedDay: focusedDay,
            calendarFormat: _format,
            onFormatChanged: (format) => setState(() => _format = format),
            selectedDayPredicate: (day) => isSameDay(selectedDay, day),
            eventLoader: widget.controller.eventsForDay,
            onDaySelected: (day, focus) =>
                widget.controller.setCalendarDay(day, focus),
            onPageChanged: (focus) => widget.controller.focusedDay.value = focus,
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Color(0xFF38BDF8),
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Custom draggable sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                setState(() {
                  _sheetHeight -= details.delta.dy / screenHeight;
                  _sheetHeight = _sheetHeight.clamp(0.3, 1.0);
                });
              },
              onVerticalDragEnd: (details) {
                setState(() {
                  if (_sheetHeight < 0.4) {
                    _sheetHeight = 0.3;
                  } else if (_sheetHeight < 0.75) {
                    _sheetHeight = 0.6;
                  } else {
                    _sheetHeight = 1.0;
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: screenHeight * _sheetHeight,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Drag handle
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                    // Content
                    Expanded(
                      child: events.isEmpty
                          ? Center(
                              child: Text('No events',
                                  style: Theme.of(context).textTheme.bodyMedium),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              itemCount: events.length,
                              itemBuilder: (_, i) => JobCard(
                                job: events[i],
                                onTap: () => widget.onTap(events[i]),
                                onEdit: () => {},
                                onDelete: () =>
                                    widget.controller.deleteJob(events[i].id),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
