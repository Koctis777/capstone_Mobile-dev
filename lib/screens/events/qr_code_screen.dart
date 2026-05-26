import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/registration_model.dart';
import '../../utils/app_theme.dart';

class QrCodeScreen extends StatelessWidget {
  final RegistrationModel registration;
  const QrCodeScreen({super.key, required this.registration});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surfaceColor,
      appBar: AppBar(title: const Text('My QR Code')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                registration.eventTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkBlue,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Show this QR code at the event entrance',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 32),
              // QR Code Display
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withOpacity(0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // QR Visual Representation
                    // In production: use qr_flutter package — `QrImageView(data: registration.qrCode!)`
                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                            color: AppTheme.primaryBlue.withOpacity(0.2),
                            width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Simulated QR pattern using grid
                          GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 10,
                              mainAxisSpacing: 2,
                              crossAxisSpacing: 2,
                            ),
                            itemCount: 100,
                            itemBuilder: (ctx, i) {
                              final code = registration.qrCode ?? '';
                              final byte = code.isNotEmpty
                                  ? code.codeUnitAt(i % code.length) % 3
                                  : i % 3;
                              return Container(
                                decoration: BoxDecoration(
                                  color: byte == 0
                                      ? AppTheme.darkBlue
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(1),
                                ),
                              );
                            },
                          ),
                          // Center logo overlay
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.event_note,
                                color: Colors.white, size: 24),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // QR Code ID
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.qr_code,
                              size: 16, color: AppTheme.primaryBlue),
                          const SizedBox(width: 8),
                          Text(
                            registration.qrCode?.substring(0, 16) ?? '—',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              color: AppTheme.darkBlue,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              if (registration.qrCode != null) {
                                Clipboard.setData(ClipboardData(
                                    text: registration.qrCode!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('QR code ID copied to clipboard')),
                                );
                              }
                            },
                            child: const Icon(Icons.copy,
                                size: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Status Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                      color: AppTheme.successColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle,
                        color: AppTheme.successColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Registration Confirmed',
                      style: TextStyle(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppTheme.accentGold.withOpacity(0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: Color(0xFF92400E), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Keep this QR code accessible on the day of the event. The organizer will scan it to mark your attendance.',
                        style: TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
