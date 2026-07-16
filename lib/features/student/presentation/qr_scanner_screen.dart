import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/glass_card.dart';
import 'package:edu_link/shared/widgets/user_avatar.dart';
import 'package:edu_link/shared/widgets/gradient_button.dart';
import 'package:edu_link/shared/widgets/status_chip.dart';
import 'package:edu_link/features/auth/presentation/auth_provider.dart';
import 'package:edu_link/core/supabase/supabase_client.dart';

// ═══════════════════════════════════════════════
// QR SCANNER FLOATING BUTTON (for attendance screens)
// ═══════════════════════════════════════════════

class QrScannerFab extends StatelessWidget {
  final VoidCallback onPressed;

  const QrScannerFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.surface,
      icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
      label: const Text(
        'Scan QR',
        style: TextStyle(
          fontFamily: 'NunitoSans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      elevation: 4,
    );
  }
}

// ═══════════════════════════════════════════════
// QR SCANNER SCREEN
// ═══════════════════════════════════════════════

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  MobileScannerController? _cameraController;
  bool _isProcessing = false;
  bool _hasPermission = true;

  @override
  void initState() {
    super.initState();
    _cameraController = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final studentId = barcode!.rawValue!;
    setState(() => _isProcessing = true);
    _lookupStudent(studentId);
  }

  Future<void> _lookupStudent(String studentId) async {
    try {
      // Get student profile
      final studentData = await supabase
          .from('profiles')
          .select('id, full_name, avatar_url, phone')
          .eq('id', studentId)
          .eq('role', 'student')
          .maybeSingle();

      if (studentData == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Student not found'),
              backgroundColor: AppColors.error,
            ),
          );
          setState(() => _isProcessing = false);
        }
        return;
      }

      // Find active session for this teacher
      final teacherId = ref.read(currentUserIdProvider);
      if (teacherId == null) return;

      final activeSession = await supabase.rpc('find_active_session', params: {
        'p_teacher_id': teacherId,
      });

      if (activeSession == null) {
        if (mounted) {
          _showNoSessionDialog(studentData);
        }
        return;
      }

      // Check if student is member of a group in this session
      final sessionDetails = await supabase
          .from('class_sessions')
          .select('*, class_groups!inner(teacher_id, name)')
          .eq('id', activeSession)
          .single();

      final isMember = await supabase
          .from('group_members')
          .select('id')
          .eq('group_id', sessionDetails['group_id'])
          .eq('student_id', studentId)
          .eq('status', 'active')
          .maybeSingle();

      if (isMember == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${studentData['full_name']} is not a member of ${sessionDetails['class_groups']['name']}'),
              backgroundColor: AppColors.error,
            ),
          );
          setState(() => _isProcessing = false);
        }
        return;
      }

      // Check if already marked
      final existing = await supabase
          .from('attendance_records')
          .select('id')
          .eq('session_id', activeSession)
          .eq('student_id', studentId)
          .maybeSingle();

      if (mounted) {
        _showPaymentDialog(
          student: studentData,
          sessionId: activeSession,
          groupName: sessionDetails['class_groups']['name'],
          alreadyMarked: existing != null,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showNoSessionDialog(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.event_busy_rounded,
                  color: AppColors.warning, size: 36),
            ),
            const SizedBox(height: 16),
            Text('No Active Session',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              '${student['full_name']} was scanned but there is no active session right now. Create a session first.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isProcessing = false);
            },
            child: const Text('OK', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog({
    required Map<String, dynamic> student,
    required String sessionId,
    required String groupName,
    required bool alreadyMarked,
  }) {
    String paymentStatus = 'will_pay';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceLight,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Student info
                UserAvatar(
                  url: student['avatar_url'],
                  radius: 32,
                  initials: _getInitials(student['full_name']),
                ),
                const SizedBox(height: 12),
                Text(student['full_name'],
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  groupName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),

                if (alreadyMarked) ...[
                  const SizedBox(height: 16),
                  StatusChip(
                    label: 'Already marked today',
                    type: StatusType.info,
                  ),
                ],

                const SizedBox(height: 24),
                Text('Payment Status',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),

                // Payment options
                _PaymentOption(
                  icon: Icons.check_circle_rounded,
                  label: 'Paid',
                  subtitle: 'Student paid for this session',
                  color: AppColors.success,
                  isSelected: paymentStatus == 'paid',
                  onTap: () => setDialogState(() => paymentStatus = 'paid'),
                ),
                const SizedBox(height: 8),
                _PaymentOption(
                  icon: Icons.schedule_rounded,
                  label: 'Will Pay Later',
                  subtitle: 'Student will pay in this session',
                  color: AppColors.warning,
                  isSelected: paymentStatus == 'will_pay',
                  onTap: () => setDialogState(() => paymentStatus = 'will_pay'),
                ),
                const SizedBox(height: 8),
                _PaymentOption(
                  icon: Icons.cancel_rounded,
                  label: 'Unpaid',
                  subtitle: 'Mark attendance only',
                  color: AppColors.error,
                  isSelected: paymentStatus == 'unpaid',
                  onTap: () => setDialogState(() => paymentStatus = 'unpaid'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _isProcessing = false);
              },
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.onSurfaceVariant)),
            ),
            GradientButton(
              label: alreadyMarked ? 'Update' : 'Mark Present',
              isExpanded: false,
              onPressed: () async {
                Navigator.pop(ctx);
                await _markAttendance(
                  studentId: student['id'],
                  sessionId: sessionId,
                  paymentStatus: paymentStatus,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markAttendance({
    required String studentId,
    required String sessionId,
    required String paymentStatus,
  }) async {
    try {
      // Upsert attendance
      await supabase.from('attendance_records').upsert({
        'session_id': sessionId,
        'student_id': studentId,
        'status': 'present',
        'payment_status': paymentStatus,
        'recorded_by': ref.read(currentUserIdProvider),
      }, onConflict: 'session_id,student_id');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Attendance marked! Payment: $paymentStatus'),
            backgroundColor: AppColors.success,
          ),
        );
        // Resume scanning
        setState(() => _isProcessing = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error marking attendance: $e')),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Scan Student QR'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Camera
          MobileScanner(
            controller: _cameraController,
            onDetect: _onDetect,
          ),

          // Overlay with scan region
          CustomPaint(
            painter: _ScanOverlayPainter(),
            size: Size.infinite,
          ),

          // Instructions
          Positioned(
            top: MediaQuery.of(context).padding.top + 80,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isProcessing ? 'Processing...' : 'Point camera at student QR code',
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'NunitoSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // Loading overlay
          if (_isProcessing)
            Container(
              color: Colors.black45,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text(
                      'Looking up student...',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'NunitoSans',
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// SCAN OVERLAY PAINTER
// ═══════════════════════════════════════════════

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    final scanAreaSize = size.width * 0.7;
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanAreaSize,
      height: scanAreaSize,
    );

    // Draw overlay with cutout
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(scanRect, const Radius.circular(20)))
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);

    // Draw scan frame border
    final borderPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(scanRect, const Radius.circular(20)),
      borderPaint,
    );

    // Draw corner accents
    final cornerPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final cornerLength = scanAreaSize * 0.12;

    // Top-left
    canvas.drawLine(
      scanRect.topLeft,
      scanRect.topLeft + Offset(cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanRect.topLeft,
      scanRect.topLeft + Offset(0, cornerLength),
      cornerPaint,
    );

    // Top-right
    canvas.drawLine(
      scanRect.topRight,
      scanRect.topRight + Offset(-cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanRect.topRight,
      scanRect.topRight + Offset(0, cornerLength),
      cornerPaint,
    );

    // Bottom-left
    canvas.drawLine(
      scanRect.bottomLeft,
      scanRect.bottomLeft + Offset(cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanRect.bottomLeft,
      scanRect.bottomLeft + Offset(0, -cornerLength),
      cornerPaint,
    );

    // Bottom-right
    canvas.drawLine(
      scanRect.bottomRight,
      scanRect.bottomRight + Offset(-cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanRect.bottomRight,
      scanRect.bottomRight + Offset(0, -cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════
// PAYMENT OPTION WIDGET
// ═══════════════════════════════════════════════

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'NunitoSans',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : AppColors.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: color, size: 22),
          ],
        ),
      ),
    );
  }
}
