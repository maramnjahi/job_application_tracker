import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../controllers/job_controller.dart';
import '../../models/job_application.dart';

class JobFormSheet extends StatefulWidget {
  const JobFormSheet({this.initial, super.key});

  final JobApplication? initial;

  @override
  State<JobFormSheet> createState() => _JobFormSheetState();
}

class _JobFormSheetState extends State<JobFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _companyCtrl, _positionCtrl, _notesCtrl;
  late JobStatus _status;
  DateTime? _deadline, _interview;
  final _dateFmt = DateFormat.yMMMd();

  @override
  void initState() {
    super.initState();
    _companyCtrl = TextEditingController(text: widget.initial?.company);
    _positionCtrl = TextEditingController(text: widget.initial?.position);
    _notesCtrl = TextEditingController(text: widget.initial?.notes);
    _status = widget.initial?.status ?? JobStatus.applied;
    _deadline = widget.initial?.deadline;
    _interview = widget.initial?.interviewDate;
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _positionCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 20),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Title and subtitle
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEdit ? 'Edit Application' : 'New Application',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEdit ? 'Update job application details' : 'Add a new job application',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
                _textField('Company', _companyCtrl,
                  validator: (v) =>
                      v?.trim().isEmpty ?? true ? 'Required' : null),
              const SizedBox(height: 12),
                _textField('Position', _positionCtrl,
                  validator: (v) =>
                      v?.trim().isEmpty ?? true ? 'Required' : null),
              const SizedBox(height: 12),
              DropdownButtonFormField<JobStatus>(
                value: _status,
                decoration: _inputDeco('Status'),
                items: JobStatus.values
                    .map((s) => DropdownMenuItem(
                        value: s, child: Text(s.label)))
                    .toList(),
                onChanged: (s) => setState(() => _status = s!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                    Expanded(child: _datePickerField('Deadline', _deadline,
                      (d) => setState(() => _deadline = d))),
                  const SizedBox(width: 12),
                    Expanded(child: _datePickerField('Interview', _interview,
                      (d) => setState(() => _interview = d))),
                ],
              ),
              const SizedBox(height: 12),
                  _textField('Notes', _notesCtrl, maxLines: 3, required: false),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveJob,
                      child: Text(isEdit ? 'Save' : 'Add'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(
    String label,
    TextEditingController ctrl, {
    FormFieldValidator<String>? validator,
    int maxLines = 1,
    bool required = true,
  }) {
    return TextFormField(
      controller: ctrl,
      decoration: _inputDeco(label),
      maxLines: maxLines,
      validator: required ? validator : null,
    );
  }

  Widget _datePickerField(
    String label,
    DateTime? date,
    Function(DateTime?) onPick,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        onPick(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                date == null ? label : _dateFmt.format(date),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (date != null)
              GestureDetector(
                onTap: () => onPick(null),
                child: const Icon(Icons.close, size: 18),
              )
            else
              const Icon(Icons.calendar_today, size: 18),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    filled: true,
    fillColor: Theme.of(context).cardColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  );

  void _saveJob() {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = Get.find<JobController>();
    final job = JobApplication(
      id: widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      company: _companyCtrl.text.trim(),
      position: _positionCtrl.text.trim(),
      status: _status,
      deadline: _deadline,
      interviewDate: _interview,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: widget.initial?.createdAt,
    );
    if (widget.initial == null) {
      ctrl.addJob(job);
    } else {
      ctrl.updateJob(job);
    }
    Navigator.pop(context);
  }
}
