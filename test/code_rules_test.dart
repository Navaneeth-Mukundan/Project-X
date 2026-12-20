import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Rule 3 (APP_PLAN.md section 13): everything visual lives in lib/core/theme/.
/// Feature code may not contain hex colors, raw font sizes or font families,
/// or EdgeInsets / SizedBox sizes built from plain numbers. Use XColors, XText,
/// XSpace and XSize.
void main() {
  group('scanner (so a passing scan means something)', () {
    test('finds hex colors, font sizes and font families', () {
      expect(findViolations('c = Color(0xFF112233);'), isNotEmpty);
      expect(findViolations('TextStyle(fontSize: 14)'), isNotEmpty);
      expect(findViolations("TextStyle(fontFamily: 'Inter')"), isNotEmpty);
    });

    test('finds EdgeInsets with raw numbers, including multi-line and mixed', () {
      expect(findViolations('EdgeInsets.all(8)'), isNotEmpty);
      expect(findViolations('EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: 12)'), isNotEmpty);
      expect(findViolations('EdgeInsets.fromLTRB(\n  XSpace.screenPad,\n  8,\n  XSpace.screenPad,\n  XSpace.s32,\n)'), isNotEmpty);
      expect(findViolations('EdgeInsets.only(top: 2.5)'), isNotEmpty);
    });

    test('finds SizedBox with raw sizes, single- and multi-line', () {
      expect(findViolations('SizedBox(height: 12)'), isNotEmpty);
      expect(findViolations('const SizedBox(width: 8, child: Text("x"))'), isNotEmpty);
      expect(findViolations('SizedBox(\n  width: 156,\n  child: X(),\n)'), isNotEmpty);
      expect(findViolations('SizedBox(height: XSize.chartHeight + 12)'), isNotEmpty);
    });

    test('allows SizedBox tokens, infinity and nested numbers in the child', () {
      expect(findViolations('SizedBox(height: XSpace.s12)'), isEmpty);
      expect(findViolations('SizedBox(width: double.infinity, child: X())'), isEmpty);
      expect(findViolations('SizedBox(width: XSize.rankColumn, child: Opacity(opacity: 0.5, child: X()))'), isEmpty);
      expect(findViolations('SizedBox.shrink()'), isEmpty);
    });

    test('allows tokens, zero and EdgeInsets.zero', () {
      expect(findViolations('EdgeInsets.all(XSpace.s16)'), isEmpty);
      expect(findViolations('EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s12, XSpace.screenPad, 0)'), isEmpty);
      expect(findViolations('EdgeInsets.zero'), isEmpty);
      expect(findViolations('Padding(padding: EdgeInsets.symmetric(vertical: XSpace.s10))'), isEmpty);
    });
  });

  test('lib/features has no hard-coded colors, font sizes, raw padding or SizedBox numbers', () {
    final problems = <String>[];
    final files = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'));
    expect(files, isNotEmpty);
    for (final f in files) {
      for (final v in findViolations(f.readAsStringSync())) {
        problems.add('${f.path}: $v');
      }
    }
    expect(problems, isEmpty,
        reason: 'Move these into lib/core/theme/ (XColors / XText / XSpace):\n${problems.join('\n')}');
  });
}

/// Returns a short description of each violation in [source].
List<String> findViolations(String source) {
  // Comments may talk about these things; code may not.
  final code = source.replaceAll(RegExp(r'//.*'), '');
  final out = <String>[];
  if (RegExp(r'Color\(\s*0x', caseSensitive: false).hasMatch(code)) out.add('hex color Color(0x…)');
  if (RegExp(r'\bfontSize\s*:').hasMatch(code)) out.add('raw fontSize:');
  if (RegExp(r'\bfontFamily\s*:').hasMatch(code)) out.add('raw fontFamily:');

  for (final m in RegExp(r'EdgeInsets\.\w+\(').allMatches(code)) {
    var depth = 1, i = m.end;
    while (depth > 0 && i < code.length) {
      final c = code[i++];
      if (c == '(') depth++;
      if (c == ')') depth--;
    }
    final args = code.substring(m.end, i - 1);
    // Tokens are fine; whatever number is left over is a raw one (0 is allowed).
    if (_hasRawNumber(args)) out.add('raw number in ${m.group(0)}$args)');
  }

  // SizedBox(height: 12) → XSpace token. Only the height/width values count,
  // not numbers inside the child.
  for (final m in RegExp(r'SizedBox\(').allMatches(code)) {
    var depth = 1, i = m.end;
    final parts = <String>[];
    var start = i;
    while (depth > 0 && i < code.length) {
      final c = code[i++];
      if (c == '(' || c == '[' || c == '{') depth++;
      if (c == ')' || c == ']' || c == '}') depth--;
      if ((c == ',' && depth == 1) || depth == 0) {
        parts.add(code.substring(start, i - 1));
        start = i;
      }
    }
    for (final part in parts) {
      final t = part.trim();
      final v = RegExp(r'^(height|width)\s*:\s*([\s\S]*)$').firstMatch(t);
      if (v != null && _hasRawNumber(v.group(2)!)) out.add('raw size in SizedBox($t)');
    }
  }
  return out;
}

/// A number left over once tokens (XSpace.s8, XSize.x…) are removed. 0 is allowed.
bool _hasRawNumber(String args) {
  final rest = args.replaceAll(RegExp(r'X\w+\.\w+'), '');
  return RegExp(r'(?<![\w.])(?!0(?![\d.]))\d+(\.\d+)?').hasMatch(rest);
}
