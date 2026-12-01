/// Uma linha de dados de um CSV, com o número da linha no arquivo (o cabeçalho é a linha 1).
class CsvRow {
  const CsvRow(this.line, this._values);

  final int line;
  final Map<String, String> _values;

  String operator [](String column) => _values[column]!;
}

/// Resultado da leitura de um CSV: as linhas lidas e os erros de formato encontrados.
class CsvTable {
  const CsvTable(this.rows, this.errors);

  final List<CsvRow> rows;
  final List<String> errors;
}

/// Lê um CSV (RFC 4180: vírgula, campos entre aspas, `""` para aspas dentro do campo).
///
/// As colunas do cabeçalho precisam ser exatamente [columns], nesta ordem. Linhas vazias são
/// ignoradas. Os valores voltam sem espaços nas pontas.
CsvTable parseCsv(String fileName, String text, List<String> columns) {
  final records = _splitRecords(fileName, text);
  final errors = [...records.errors];
  if (records.records.isEmpty) {
    return CsvTable(const [], [
      ...errors,
      '$fileName: arquivo vazio, sem cabeçalho',
    ]);
  }
  final header = records.records.first;
  final headerFields = header.fields.map((field) => field.trim()).toList();
  if (headerFields.join('\u0000') != columns.join('\u0000')) {
    final expected = columns.join(',');
    final found = header.fields.join(',');
    return CsvTable(const [], [
      ...errors,
      '$fileName:1: cabeçalho deve ser "$expected", veio "$found"',
    ]);
  }
  final rows = <CsvRow>[];
  for (final record in records.records.skip(1)) {
    if (record.fields.every((field) => field.trim().isEmpty)) continue;
    if (record.fields.length != columns.length) {
      errors.add(
        '$fileName:${record.line}: ${record.fields.length} colunas, esperado ${columns.length}',
      );
      continue;
    }
    rows.add(
      CsvRow(record.line, {
        for (var i = 0; i < columns.length; i++)
          columns[i]: record.fields[i].trim(),
      }),
    );
  }
  return CsvTable(rows, errors);
}

class _CsvRecord {
  const _CsvRecord(this.line, this.fields);

  final int line;
  final List<String> fields;
}

class _CsvRecords {
  const _CsvRecords(this.records, this.errors);

  final List<_CsvRecord> records;
  final List<String> errors;
}

// Máquina de estados do CSV (aspas, quebras de linha): dividir só espalharia a lógica.
_CsvRecords _splitRecords(String fileName, String text) {
  final records = <_CsvRecord>[];
  final errors = <String>[];
  final fields = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var line = 1;
  var recordLine = 1;
  var i = text.startsWith('﻿') ? 1 : 0;

  void endRecord() {
    fields.add(field.toString());
    field.clear();
    records.add(_CsvRecord(recordLine, List.of(fields)));
    fields.clear();
  }

  while (i < text.length) {
    final c = text[i];
    if (inQuotes) {
      if (c == '"' && i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else if (c == '"') {
        inQuotes = false;
      } else {
        if (c == '\n') line++;
        field.write(c);
      }
    } else {
      switch (c) {
        case '"':
          inQuotes = true;
        case ',':
          fields.add(field.toString());
          field.clear();
        case '\r':
          break;
        case '\n':
          endRecord();
          line++;
          recordLine = line;
        default:
          field.write(c);
      }
    }
    i++;
  }
  if (inQuotes) errors.add('$fileName:$recordLine: aspas abertas sem fechar');
  if (field.isNotEmpty || fields.isNotEmpty) endRecord();
  return _CsvRecords(records, errors);
}
