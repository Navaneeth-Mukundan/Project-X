import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _socket.connect();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _socket.connect();
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _socket.disconnect();
      default:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
