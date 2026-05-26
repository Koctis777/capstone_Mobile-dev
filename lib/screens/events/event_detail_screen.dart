import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/loading_button.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isRegistering = false;
  bool _alreadyRegistered = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final eventProvider = context.watch<EventProvider>();
    final event = widget.event;
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.primaryBlue,
            flexibleSpace: FlexibleSpaceBar(
              background: event.posterUrl != null
                  ? Image.network(event.posterUrl!, fit: BoxFit.cover)
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppTheme.darkBlue, AppTheme.lightBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.event, size: 80, color: Colors.white30),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Chip
                  if (event.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.accentGold),
                      ),
                      child: Text(
                        event.category!,
                        style: const TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Organized by ${event.organizerName}',
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 20),
                  // Info Cards
                  _infoRow(Icons.calendar_today_outlined,
                      DateFormat('EEEE, MMMM d, yyyy').format(event.eventDate)),
                  const SizedBox(height: 10),
                  _infoRow(Icons.access_time_outlined,
                      '${event.startTime} – ${event.endTime}'),
                  const SizedBox(height: 10),
                  _infoRow(Icons.location_on_outlined, event.venue),
                  const SizedBox(height: 10),
                  _infoRow(
                    Icons.people_outline,
                    '${event.registeredCount} / ${event.capacity} registered',
                    color: event.isFull ? AppTheme.errorColor : null,
                  ),
                  const SizedBox(height: 20),
                  // Capacity Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: event.capacity > 0
                          ? event.registeredCount / event.capacity
                          : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        event.isFull ? AppTheme.errorColor : AppTheme.primaryBlue,
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (event.description.isNotEmpty) ...[
                    const Text(
                      'About this Event',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkBlue),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      event.description,
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.6),
                    ),
                    const SizedBox(height: 24),
                  ],
                  // Register Button
                  if (user != null && user.role == 'student') ...[
                    if (event.isFull && !_alreadyRegistered)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.errorColor.withOpacity(0.3)),
                        ),
                        child: const Text(
                          'This event is full. Registration is closed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      LoadingButton(
                        label: _alreadyRegistered
                            ? 'Already Registered ✓'
                            : 'Register for this Event',
                        isLoading: _isRegistering,
                        onPressed: _alreadyRegistered
                            ? null
                            : () => _register(eventProvider, user.uid),
                      ),
                  ],
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color ?? AppTheme.primaryBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: color ?? Colors.grey[800],
              fontWeight: color != null ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _register(EventProvider eventProvider, String userId) async {
    setState(() => _isRegistering = true);

    final success = await eventProvider.registerForEvent(
      eventId: widget.event.id,
      eventTitle: widget.event.title,
      userId: userId,
    );

    if (!mounted) return;
    setState(() => _isRegistering = false);

    if (success) {
      setState(() => _alreadyRegistered = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully registered! Check My Events for your QR code.'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(eventProvider.errorMessage ?? 'Registration failed.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      eventProvider.clearError();
    }
  }
}
