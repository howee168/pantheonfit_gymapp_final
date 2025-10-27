// lib/widgets/notification_status_widget.dart
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationStatusWidget extends StatefulWidget {
  final bool showIcon;
  final bool showText;
  final VoidCallback? onTap;

  const NotificationStatusWidget({
    Key? key,
    this.showIcon = true,
    this.showText = true,
    this.onTap,
  }) : super(key: key);

  @override
  _NotificationStatusWidgetState createState() => _NotificationStatusWidgetState();
}

class _NotificationStatusWidgetState extends State<NotificationStatusWidget> {
  final NotificationService _notificationService = NotificationService();
  bool _notificationsEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkNotificationStatus();
  }

  Future<void> _checkNotificationStatus() async {
    try {
      final enabled = await _notificationService.areNotificationsEnabled();
      setState(() {
        _notificationsEnabled = enabled;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _notificationsEnabled = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _notificationsEnabled 
            ? Colors.green.withOpacity(0.1)
            : Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _notificationsEnabled 
              ? Colors.green.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.showIcon) ...[
              Icon(
                _notificationsEnabled ? Icons.notifications_active : Icons.notifications_off,
                size: 16,
                color: _notificationsEnabled ? Colors.green : Colors.orange,
              ),
              SizedBox(width: 4),
            ],
            if (widget.showText) ...[
              Text(
                _notificationsEnabled ? 'On' : 'Off',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _notificationsEnabled ? Colors.green : Colors.orange,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
