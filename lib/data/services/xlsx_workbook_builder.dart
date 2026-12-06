import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class XlsxCell {
  const XlsxCell.text(this.textValue, {this.bold = false})
      : numericValue = null;

  const XlsxCell.number(this.numericValue, {this.bold = false})
      : textValue = null;

  final String? textValue;
  final num? numericValue;
  final bool bold;
}

class XlsxWorkbookBuilder {
  static Uint8List build({
    required List<List<XlsxCell>> transactionsRows,
    required List<List<XlsxCell>> categoryRows,
    required List<List<XlsxCell>> overviewRows,
  }) {
    final entries = <_ZipEntry>[
      _ZipEntry('[Content_Types].xml', utf8.encode(_contentTypesXml)),
      _ZipEntry('_rels/.rels', utf8.encode(_rootRelsXml)),
      _ZipEntry('xl/workbook.xml', utf8.encode(_workbookXml)),
      _ZipEntry('xl/_rels/workbook.xml.rels', utf8.encode(_workbookRelsXml)),
      _ZipEntry('xl/styles.xml', utf8.encode(_stylesXml)),
      _ZipEntry('xl/worksheets/sheet1.xml', utf8.encode(_renderSheet(transactionsRows))),
      _ZipEntry('xl/worksheets/sheet2.xml', utf8.encode(_renderSheet(categoryRows))),
      _ZipEntry('xl/worksheets/sheet3.xml', utf8.encode(_renderSheet(overviewRows))),
    ];
    return _ZipArchiveBuilder.build(entries);
  }

  static String _renderSheet(List<List<XlsxCell>> rows) {
    final sb = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..writeln('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
      ..writeln('  <sheetData>');

    for (var r = 0; r < rows.length; r++) {
      final rowIndex = r + 1;
      sb.writeln('    <row r="$rowIndex">');
      final cells = rows[r];
      for (var c = 0; c < cells.length; c++) {
        final ref = '${_colLetters(c)}$rowIndex';
        final cell = cells[c];
        final s = cell.bold ? ' s="1"' : '';
        if (cell.numericValue != null) {
          sb.writeln('      <c r="$ref"$s><v>${cell.numericValue}</v></c>');
        } else {
          final esc = _escapeXml(cell.textValue ?? '');
          sb.writeln('      <c r="$ref" t="inlineStr"$s><is><t>$esc</t></is></c>');
        }
      }
      sb.writeln('    </row>');
    }
    sb
      ..writeln('  </sheetData>')
      ..writeln('</worksheet>');
    return sb.toString();
  }

  static String _colLetters(int zeroBased) {
    var n = zeroBased + 1;
    final chars = <String>[];
    while (n > 0) {
      final rem = (n - 1) % 26;
      chars.add(String.fromCharCode(65 + rem));
      n = (n - 1) ~/ 26;
    }
    return chars.reversed.join();
  }

  static String _escapeXml(String raw) => raw
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static const String _contentTypesXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
      '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '<Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '<Override PartName="/xl/worksheets/sheet3.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '</Types>';

  static const String _rootRelsXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>';

  static const String _workbookXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheets>'
      '<sheet name="Transactions" sheetId="1" r:id="rId1"/>'
      '<sheet name="Category Summary" sheetId="2" r:id="rId2"/>'
      '<sheet name="Monthly Overview" sheetId="3" r:id="rId3"/>'
      '</sheets></workbook>';

  static const String _workbookRelsXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/>'
      '<Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet3.xml"/>'
      '<Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>';

  static const String _stylesXml =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
      '<fills count="1"><fill><patternFill patternType="none"/></fill></fills>'
      '<borders count="1"><border/></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/><xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>'
      '</styleSheet>';
}

class _ZipEntry {
  const _ZipEntry(this.name, this.uncompressedBytes);
  final String name;
  final List<int> uncompressedBytes;
}

class _ZipArchiveBuilder {
  static final List<int> _crcTable = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xEDB88320 ^ (c >> 1)) : (c >> 1);
    }
    return c;
  }, growable: false);

  static int _crc32(List<int> data) {
    var crc = 0xFFFFFFFF;
    for (final byte in data) {
      crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }

  static Uint8List build(List<_ZipEntry> entries) {
    final out = BytesBuilder(copy: false);
    final centralDir = BytesBuilder(copy: false);
    final codec = ZLibCodec(raw: true);
    var offset = 0;

    for (final entry in entries) {
      final nameBytes = utf8.encode(entry.name);
      final raw = entry.uncompressedBytes;
      final compressed = codec.encode(raw);
      final crc = _crc32(raw);

      final lh = ByteData(30)
        ..setUint32(0, 0x04034b50, Endian.little)
        ..setUint16(4, 20, Endian.little)
        ..setUint16(6, 0x0800, Endian.little)
        ..setUint16(8, 8, Endian.little)
        ..setUint16(12, 0x0021, Endian.little)
        ..setUint32(14, crc, Endian.little)
        ..setUint32(18, compressed.length, Endian.little)
        ..setUint32(22, raw.length, Endian.little)
        ..setUint16(26, nameBytes.length, Endian.little);

      out
        ..add(lh.buffer.asUint8List())
        ..add(nameBytes)
        ..add(compressed);

      final cd = ByteData(46)
        ..setUint32(0, 0x02014b50, Endian.little)
        ..setUint16(4, 20, Endian.little)
        ..setUint16(6, 20, Endian.little)
        ..setUint16(8, 0x0800, Endian.little)
        ..setUint16(10, 8, Endian.little)
        ..setUint16(14, 0x0021, Endian.little)
        ..setUint32(16, crc, Endian.little)
        ..setUint32(20, compressed.length, Endian.little)
        ..setUint32(24, raw.length, Endian.little)
        ..setUint16(28, nameBytes.length, Endian.little)
        ..setUint32(42, offset, Endian.little);

      centralDir
        ..add(cd.buffer.asUint8List())
        ..add(nameBytes);

      offset += 30 + nameBytes.length + compressed.length;
    }

    final cdBytes = centralDir.toBytes();
    final eocd = ByteData(22)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, entries.length, Endian.little)
      ..setUint16(10, entries.length, Endian.little)
      ..setUint32(12, cdBytes.length, Endian.little)
      ..setUint32(16, offset, Endian.little);

    out
      ..add(cdBytes)
      ..add(eocd.buffer.asUint8List());
    return out.toBytes();
  }
}
