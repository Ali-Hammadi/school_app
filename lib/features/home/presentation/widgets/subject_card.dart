import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tfouki/core/utils/consts/app_consts.dart';

class SubjectCard extends StatefulWidget {
  final String subjectName;
  final IconData icon;
  final VoidCallback onTap;

  const SubjectCard({
    super.key,
    required this.subjectName,
    required this.icon,
    required this.onTap,
  });

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _tiltXAnimation;
  late Animation<double> _tiltYAnimation;

  double _tiltX = 0;
  double _tiltY = 0;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _tiltXAnimation = const AlwaysStoppedAnimation(0);
    _tiltYAnimation = const AlwaysStoppedAnimation(0);

    _controller.addListener(() {
      setState(() {
        _tiltX = _tiltXAnimation.value;
        _tiltY = _tiltYAnimation.value;
      });
    });
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    _controller.stop();
    setState(() {
      _tiltX =
          (details.localPosition.dy - (size.height / 2)) / (size.height / 2);
      _tiltY =
          -(details.localPosition.dx - (size.width / 2)) / (size.width / 2);
    });
  }

  void _startResetAnimation() {
    final easeOutCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _tiltXAnimation = Tween<double>(
      begin: _tiltX,
      end: 0.0,
    ).animate(easeOutCurve);
    _tiltYAnimation = Tween<double>(
      begin: _tiltY,
      end: 0.0,
    ).animate(easeOutCurve);

    _controller.forward(from: 0.0);
    setState(() => _pressed = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final yRotation = _tiltY;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return GestureDetector(
          onPanUpdate: (details) => _onPanUpdate(details, size),
          onPanEnd: (_) => _startResetAnimation(),
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            _startResetAnimation();
            widget.onTap();
          },
          onTapCancel: () => _startResetAnimation(),
          child: Transform(
            alignment: FractionalOffset.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(0.4 * _tiltX)
              ..rotateY(0.4 * yRotation)
              ..scaleByDouble(
                _pressed ? 0.95 : 1.0,
                _pressed ? 0.95 : 1.0,
                _pressed ? 0.95 : 1.0,
                _pressed ? 0.95 : 1.0,
              ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConsts.radius),
                color: theme.cardColor,
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withAlpha(60),
                    blurRadius: 15,
                    spreadRadius: -5,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    size: min(size.width, size.height) * 0.4,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.subjectName,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 22,
                      fontFamily: 'ReemKuffi',
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
