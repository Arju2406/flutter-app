import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:thought_leadership_mobile/core/models/models.dart';
import 'package:thought_leadership_mobile/core/utils/formatters.dart';

void main() {
  group('Thought Leadership mobile domain helpers', () {
    test('cleans an ID-prefixed title', () {
      expect(cleanTitle('IDEA-2001 · KYC Copilot'), 'KYC Copilot');
      expect(cleanTitle('A normal title'), 'A normal title');
    });

    test('formats compact money', () {
      expect(formatMoney(439680, compact: true), '\$440K');
      expect(formatMoney(1200), '\$1,200');
    });

    test('maps lifecycle statuses to tones', () {
      expect(statusColor('Conquered'), const Color(0xFF059669));
      expect(statusColor('Rejected'), const Color(0xFFDC2626));
    });

    test('formats list and boolean field values', () {
      expect(formatFieldValue(null, ['AI', 'RAG']), 'AI, RAG');
      expect(formatFieldValue(null, true), 'Yes');
    });
  });
}
