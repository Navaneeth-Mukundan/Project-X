import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import 'socket_service.dart';

/// Connects the socket while the app is open and drops it in the background.
class SocketLifecycle extends StatefulWidget {
  const SocketLifecycle({super.key, required this.child});
  final Widget child;

  @override
  State<SocketLifecycle> createState() => _SocketLifecycleState();
}

class _SocketLifecycleState extends State<SocketLifecycle> with WidgetsBindingObserver {
  late final SocketService _socket = context.read<SocketService>();
  late final AuthService _auth = context.read<AuthService>();
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _auth.addListener(_sync);
    _sync();
  }

  /// Connected only while the app is open and someone is signed in.
  void _sync() {
    if (_foreground && _auth.user != null) {
      _socket.connect();
    } else {
      _socket.disconnect();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _foreground = true;
        _sync();
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _foreground = false;
        _sync();
      default:
        break;
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_sync);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
