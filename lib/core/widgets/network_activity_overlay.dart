import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/api_service.dart';

/// App-wide loading feedback, wrapped around every screen via
/// `MaterialApp.builder` in main.dart:
///  - a thin maroon loading bar at the top while any request is in flight
///    (only after [_showBarAfter], so instant loads don't flicker);
///  - a "Slow internet connection" notice at the bottom once a request has
///    been running longer than [_slowAfter], so a slow connection is clear
///    to the user instead of looking like a frozen app.
class NetworkActivityOverlay extends StatefulWidget {
  const NetworkActivityOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<NetworkActivityOverlay> createState() => _NetworkActivityOverlayState();
}

class _NetworkActivityOverlayState extends State<NetworkActivityOverlay> {
  static const _showBarAfter = Duration(milliseconds: 300);
  static const _slowAfter = Duration(seconds: 4);

  bool _loading = false;
  bool _showBar = false;
  bool _slow = false;
  Timer? _barTimer;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    ApiService.pendingRequests.addListener(_onActivity);
    _onActivity();
  }

  @override
  void dispose() {
    ApiService.pendingRequests.removeListener(_onActivity);
    _barTimer?.cancel();
    _slowTimer?.cancel();
    super.dispose();
  }

  void _onActivity() {
    final loading = ApiService.pendingRequests.value > 0;
    if (loading == _loading) return; // timers only restart on start/stop
    _loading = loading;
    _barTimer?.cancel();
    _slowTimer?.cancel();

    if (loading) {
      _barTimer = Timer(_showBarAfter, () {
        if (mounted) setState(() => _showBar = true);
      });
      _slowTimer = Timer(_slowAfter, () {
        if (mounted) setState(() => _slow = true);
      });
    } else if (mounted && (_showBar || _slow)) {
      setState(() {
        _showBar = false;
        _slow = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    return Stack(
      children: [
        widget.child,
        if (_showBar)
          Positioned(
            top: padding.top,
            left: 0,
            right: 0,
            child: const IgnorePointer(
              child: SizedBox(
                height: 3,
                child: LinearProgressIndicator(
                  color: AppColors.primaryMaroon,
                  backgroundColor: Color(0x267B1F1F),
                ),
              ),
            ),
          ),
        Positioned(
          left: 16,
          right: 16,
          bottom: padding.bottom + 24,
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _slow ? const _SlowNotice() : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _SlowNotice extends StatelessWidget {
  const _SlowNotice();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: const Color(0xFF1F2937),
        elevation: 6,
        borderRadius: BorderRadius.circular(12),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Slow internet connection — still loading, please wait…',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
