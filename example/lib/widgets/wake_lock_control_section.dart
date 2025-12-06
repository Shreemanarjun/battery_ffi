import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:battery_ffi/battery_ffi.dart';

class WakeLockControlSection extends StatefulWidget {
  final BatteryFFI battery;

  const WakeLockControlSection({super.key, required this.battery});

  @override
  State<WakeLockControlSection> createState() => _WakeLockControlSectionState();
}

class _WakeLockControlSectionState extends State<WakeLockControlSection> {
  bool _isWakeLockHeld = false;
  bool _isLoading = false;
  bool _autoAcquireEnabled = false;

  @override
  void initState() {
    super.initState();
    _updateWakeLockStatus();
  }

  Future<void> _updateWakeLockStatus() async {
    if (mounted) {
      setState(() {
        _isWakeLockHeld = widget.battery.isWakeLockHeld;
      });
    }
  }

  Future<void> _acquireWakeLock() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      widget.battery.acquireWakeLock();
      await Future.delayed(
        const Duration(milliseconds: 100),
      ); // Small delay for status update
      await _updateWakeLockStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to acquire wake lock: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _releaseWakeLock() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      widget.battery.releaseWakeLock();
      await Future.delayed(
        const Duration(milliseconds: 100),
      ); // Small delay for status update
      await _updateWakeLockStatus();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to release wake lock: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wake Lock Status
            Row(
              children: [
                Icon(
                  _isWakeLockHeld ? Icons.lock : Icons.lock_open,
                  color: _isWakeLockHeld ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wake Lock Status',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        _isWakeLockHeld
                            ? 'Active - Continuous monitoring enabled'
                            : 'Inactive - Standard monitoring only',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _isWakeLockHeld ? Colors.green : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Auto-acquire toggle
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    _autoAcquireEnabled
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: _autoAcquireEnabled
                        ? Colors.green.shade700
                        : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto-acquire Wake Lock',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w500,
                                color: Colors.green.shade800,
                              ),
                        ),
                        Text(
                          'Automatically acquire wake lock when battery monitoring starts',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.green.shade600),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _autoAcquireEnabled,
                    onChanged: (value) async {
                      setState(() => _autoAcquireEnabled = value);
                      if (value && !_isWakeLockHeld) {
                        await _acquireWakeLock();
                      } else if (!value && _isWakeLockHeld) {
                        await _releaseWakeLock();
                      }
                    },
                    activeTrackColor: Colors.green.shade200,
                    thumbColor: WidgetStateProperty.resolveWith<Color>((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected)) {
                        return Colors.green;
                      }
                      return Colors.grey;
                    }),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Control Buttons - Single column layout for better mobile experience
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShadButton(
                  onPressed: _isLoading || _isWakeLockHeld
                      ? null
                      : _acquireWakeLock,
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Acquire Wake Lock'),
                ),
                const SizedBox(height: 8),
                ShadButton(
                  onPressed: _isLoading || !_isWakeLockHeld
                      ? null
                      : _releaseWakeLock,
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Release Wake Lock'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Information Text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue.shade700, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Background Monitoring',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Wake locks prevent Android from killing battery monitoring when the app is in background or screen is off. Use sparingly to avoid battery drain.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue.shade600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Warning Text
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange.shade700, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Always release wake locks when not needed to save battery.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
