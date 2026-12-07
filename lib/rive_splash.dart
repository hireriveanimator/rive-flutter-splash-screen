import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// A Rive splash screen that plays an intro, loops while [initApp] runs,
/// and plays its outro once the app is ready.
///
/// The .riv needs a View Model "Splash" with:
/// - progress (Number, 0 to 100), written by the app
/// - phase (Enum: loading, ready, done). The app sets "ready"; Rive sets "done".
class RiveSplash extends StatefulWidget {
  const RiveSplash({
    super.key,
    required this.initApp,
    required this.nextScreen,
  });

  /// Your startup work. Call reportProgress with values from 0.0 to 1.0.
  final Future<void> Function(void Function(double) reportProgress) initApp;
  final WidgetBuilder nextScreen;

  @override
  State<RiveSplash> createState() => _RiveSplashState();
}

class _RiveSplashState extends State<RiveSplash> {
  File? _file;
  RiveWidgetController? _controller;
  ViewModelInstance? _vmi;
  ViewModelInstanceNumber? _progress;
  ViewModelInstanceEnum? _phase;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // 1. Load the splash file first so the animation appears quickly.
    try {
      _file = await File.asset('assets/splash.riv', riveFactory: Factory.rive);
    } catch (_) {
      _file = null; // Never block startup because of the animation.
    }
    if (!mounted) return;

    if (_file != null) {
      _controller = RiveWidgetController(_file!);
      // rive 0.15+: use `_controller!.viewModelInstance` instead and drop _vmi?.dispose().
      _vmi = _controller!.dataBind(DataBind.auto());
      _progress = _vmi!.number('progress');
      _phase = _vmi!.enumerator('phase');
      _phase?.addListener(_onPhaseChanged);
      setState(() {});
    }

    // 2. Run the real startup work while the loop plays.
    await widget.initApp(
      (p) => _progress?.value = (p * 100).clamp(0, 100).toDouble(),
    );

    // 3. Tell Rive we're ready. The outro plays, then Rive sets phase to "done".
    if (_phase == null) {
      _goNext();
    } else {
      _phase!.value = 'ready';
      // Safety net in case the outro never reports back.
      Future.delayed(const Duration(seconds: 3), _goNext);
    }
  }

  void _onPhaseChanged(String value) {
    if (value == 'done') _goNext();
  }

  void _goNext() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, _, __) => widget.nextScreen(context),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _phase?.removeListener(_onPhaseChanged);
    _phase?.dispose();
    _progress?.dispose();
    _vmi?.dispose();
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return ColoredBox(
      // Match your native launch screen color.
      color: const Color(0xFF101418),
      child: controller == null
          ? const SizedBox.expand()
          : RiveWidget(controller: controller, fit: Fit.contain),
    );
  }
}
