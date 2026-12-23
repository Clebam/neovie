import 'dart:convert';
import 'dart:typed_data';

/// A zip archive of [files] (name → bytes), stored without compression (the
/// screenshots are already compressed PNGs). Names are UTF-8; [at] is the
/// modification time written for every entry.
Uint8List zipStore(Map<String, List<int>> files, DateTime at) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  final time = (at.hour << 11) | (at.minute << 5) | (at.second ~/ 2);
  final date = ((at.year - 1980) << 9) | (at.month << 5) | at.day;
  for (final MapEntry(key: name, value: data) in files.entries) {
    final nameBytes = utf8.encode(name);
    final crc = crc32(data);
    final offset = out.length;
    // Local file header.
    out.add(_u32(0x04034b50));
    out.add(_u16(20)); // version needed
    out.add(_u16(0x0800)); // UTF-8 names
    out.add(_u16(0)); // stored
    out.add(_u16(time));
    out.add(_u16(date));
    out.add(_u32(crc));
    out.add(_u32(data.length));
    out.add(_u32(data.length));
    out.add(_u16(nameBytes.length));
    out.add(_u16(0));
    out.add(nameBytes);
    out.add(data);
    // Central directory entry.
    central.add(_u32(0x02014b50));
    central.add(_u16(20)); // version made by
    central.add(_u16(20));
    central.add(_u16(0x0800));
    central.add(_u16(0));
    central.add(_u16(time));
    central.add(_u16(date));
    central.add(_u32(crc));
    central.add(_u32(data.length));
    central.add(_u32(data.length));
    central.add(_u16(nameBytes.length));
    central.add(_u16(0)); // extra
    central.add(_u16(0)); // comment
    central.add(_u16(0)); // disk
    central.add(_u16(0)); // internal attributes
    central.add(_u32(0)); // external attributes
    central.add(_u32(offset));
    central.add(nameBytes);
  }
  final centralOffset = out.length;
  final centralBytes = central.takeBytes();
  out.add(centralBytes);
  // End of central directory.
  out.add(_u32(0x06054b50));
  out.add(_u16(0));
  out.add(_u16(0));
  out.add(_u16(files.length));
  out.add(_u16(files.length));
  out.add(_u32(centralBytes.length));
  out.add(_u32(centralOffset));
  out.add(_u16(0));
  return out.takeBytes();
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

/// CRC-32 (IEEE), as zip expects.
int crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

Uint8List _u16(int v) =>
    Uint8List(2)..buffer.asByteData().setUint16(0, v, Endian.little);

Uint8List _u32(int v) =>
    Uint8List(4)..buffer.asByteData().setUint32(0, v, Endian.little);
