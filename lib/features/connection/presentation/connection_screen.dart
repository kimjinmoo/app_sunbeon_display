import 'package:material_ui/material_ui.dart';

/// Placeholder BLE (GMP-1) / Server / Demo connection screen.
class ConnectionScreen extends StatelessWidget {
  const ConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('관리자 허브 연결')),
      body: const Center(child: Text('BLE (GMP-1) / Server SSE / Demo 연결 준비')),
    );
  }
}
