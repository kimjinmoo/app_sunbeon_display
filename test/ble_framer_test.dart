import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:sunbeon_display/core/ble/ble_packet_framer.dart';
import 'package:sunbeon_display/features/display_board/domain/queue_display_snapshot.dart';

void main() {
  test('BlePacketFramer reassembles chunked QueueDisplaySnapshot', () {
    final snapshot = QueueDisplaySnapshot(
      sequenceDate: '2026-12-17',
      currentCalledNumber: 12,
      currentFormattedNumber: '012',
      currentCounterName: '2번 창구',
      lastIssuedNumber: 20,
      lastIssuedFormattedNumber: '020',
      waitingCount: 8,
      holdCount: 1,
      callEventId: 'evt-12',
      isRecall: true,
      nextWaiting: const <String>['013', '014'],
      updatedAt: DateTime.utc(2026, 12, 17, 7, 0),
    );
    final bytes = Uint8List.fromList(
      utf8.encode(jsonEncode(snapshot.toJson())),
    );
    final chunks = BlePacketFramer.chunk(bytes, maxChunkSize: 20);

    final framer = BlePacketFramer();
    final frames = <Uint8List>[];
    for (final c in chunks) {
      frames.addAll(framer.feed(c));
    }

    expect(frames.length, 1);
    final decoded = QueueDisplaySnapshot.fromJson(
      jsonDecode(utf8.decode(frames.first)) as Map<String, dynamic>,
    );
    expect(decoded.currentFormattedNumber, '012');
    expect(decoded.isRecall, true);
    expect(decoded.lastIssuedFormattedNumber, '020');
  });
}
