import 'dart:typed_data';

/// Splits outbound payloads into MTU-safe chunks and reassembles inbound
/// chunks delimited by [eotByte] (`0x04`).
class BlePacketFramer {
  static const int eotByte = 0x04;
  static const int maxFrameBytes = 16 * 1024;

  final List<int> _buffer = <int>[];
  bool _discardingUntilEot = false;

  static List<Uint8List> chunk(Uint8List payload, {int maxChunkSize = 20}) {
    final chunkSize = maxChunkSize < 1 ? 1 : maxChunkSize;
    final framed = Uint8List(payload.length + 1)
      ..setRange(0, payload.length, payload)
      ..[payload.length] = eotByte;

    final chunks = <Uint8List>[];
    for (var offset = 0; offset < framed.length; offset += chunkSize) {
      final end = (offset + chunkSize > framed.length)
          ? framed.length
          : offset + chunkSize;
      chunks.add(Uint8List.sublistView(framed, offset, end));
    }
    return chunks;
  }

  List<Uint8List> feed(List<int> chunk) {
    final completedFrames = <Uint8List>[];
    for (final byte in chunk) {
      if (byte == eotByte) {
        if (_discardingUntilEot) {
          _discardingUntilEot = false;
          _buffer.clear();
          continue;
        }
        if (_buffer.isNotEmpty) {
          completedFrames.add(Uint8List.fromList(_buffer));
          _buffer.clear();
        }
      } else {
        if (_discardingUntilEot) continue;
        if (_buffer.length >= maxFrameBytes) {
          _buffer.clear();
          _discardingUntilEot = true;
          continue;
        }
        _buffer.add(byte);
      }
    }
    return completedFrames;
  }

  void clear() {
    _buffer.clear();
    _discardingUntilEot = false;
  }
}
