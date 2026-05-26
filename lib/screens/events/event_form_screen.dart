import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';

class EventFormScreen extends StatefulWidget {
  final EventModel? event; // null = create, non-null = edit
  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _selectedCategory;
  bool _isLoading = false;

  final List<String> _categories = [
    'Academic', 'Sports', 'Cultural', 'Technology', 'Community', 'Other'
  ];

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.event!;
      _titleCtrl.text = e.title;
      _descriptionCtrl.text = e.description;
      _venueCtrl.text = e.venue;
      _capacityCtrl.text = e.capacity.toString();
      _selectedDate = e.eventDate;
      _selectedCategory = e.category;
      if (e.startTime.isNotEmpty) {
        final parts = e.startTime.split(':');
        _startTime = TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
      if (e.endTime.isNotEmpty) {
        final parts = e.endTime.split(':');
        _endTime = TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _venueCtrl.dispose();
    _capacityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: (isStart ? _startTime : _endTime) ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  String _formatTime(TimeOfDay? t) {
    if (t == null) return 'Select time';
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      _showError('Please select an event date.');
      return;
    }
    if (_startTime == null || _endTime == null) {
      _showError('Please select start and end times.');
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final eventProvider = context.read<EventProvider>();
    final user = authProvider.user!;

    bool success;
    if (_isEditing) {
      success = await eventProvider.updateEvent(
        eventId: widget.event!.id,
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        venue: _venueCtrl.text.trim(),
        eventDate: _selectedDate!,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        capacity: int.tryParse(_capacityCtrl.text) ?? 0,
        category: _selectedCategory,
      );
    } else {
      success = await eventProvider.createEvent(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        venue: _venueCtrl.text.trim(),
        eventDate: _selectedDate!,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        capacity: int.tryParse(_capacityCtrl.text) ?? 0,
        organizerId: user.uid,
        organizerName: user.name,
        category: _selectedCategory,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Event updated successfully!'
              : 'Event created successfully!'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      Navigator.of(context).pop();
    } else {
      _showError(eventProvider.errorMessage ?? 'Failed to save event.');
      eventProvider.clearError();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.errorColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Event' : 'Create New Event'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel('Event Details'),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _titleCtrl,
                label: 'Event Title',
                hint: 'e.g. IT Summit 2025',
                prefixIcon: Icons.event,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Title is required';
                  if (val.trim().length < 5) return 'Title must be at least 5 characters';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _descriptionCtrl,
                label: 'Description',
                hint: 'Describe the event...',
                prefixIcon: Icons.description_outlined,
                maxLines: 4,
                validator: (val) => null,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _venueCtrl,
                label: 'Venue',
                hint: 'e.g. NU Clark Gymnasium',
                prefixIcon: Icons.location_on_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Venue is required';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _capacityCtrl,
                label: 'Capacity',
                hint: 'Maximum attendees',
                prefixIcon: Icons.people_outline,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Capacity is required';
                  final n = int.tryParse(val.trim());
                  if (n == null || n < 1) return 'Enter a valid capacity (minimum 1)';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _sectionLabel('Date & Time'),
              const SizedBox(height: 12),
              // Date Picker
              _pickerTile(
                icon: Icons.calendar_today_outlined,
                label: 'Event Date',
                value: _selectedDate != null
                    ? DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate!)
                    : 'Select a date',
                onTap: _pickDate,
                isSet: _selectedDate != null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _pickerTile(
                      icon: Icons.access_time,
                      label: 'Start Time',
                      value: _formatTime(_startTime),
                      onTap: () => _pickTime(isStart: true),
                      isSet: _startTime != null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _pickerTile(
                      icon: Icons.access_time_filled,
                      label: 'End Time',
                      value: _formatTime(_endTime),
                      onTap: () => _pickTime(isStart: false),
                      isSet: _endTime != null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _sectionLabel('Category'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(
                        () => _selectedCategory = isSelected ? null : cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              LoadingButton(
                label: _isEditing ? 'Save Changes' : 'Create Event',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) => Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryBlue,
        ),
      );

  Widget _pickerTile({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    required bool isSet,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSet ? AppTheme.primaryBlue : const Color(0xFFCDD5E0),
            width: isSet ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 18,
                color: isSet ? AppTheme.primaryBlue : Colors.grey),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF64748B))),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSet
                          ? AppTheme.darkBlue
                          : const Color(0xFF94A3B8),
                      fontWeight:
                          isSet ? FontWeight.w500 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
