import 'package:bolt11_decoder/src/tagged_field_decoder.dart';
import 'package:test/test.dart';

void main() {
  var decoder = TaggedFieldDecoder();
  group('Test decoder', () {
    test('decoder should decode a payment hash', () {
      var hex =
          '0001020304050607080900010203040506070809000102030405060708090102';

      var result = decoder.decode(1, _getb32PaymentHash());
      expect(result.type, 'payment_hash');
      expect(result.data, hex);
    });

    test('decoder should decode a description', () {
      var desc = '1 cup coffee';

      // xysxxatsyp3k7enxv4js
      var result = decoder.decode(13, _getb32Description());
      expect(result.type, 'description');
      expect(result.data, desc);
    });

    test('decoder should decode an empty feature field', () {
      var result = decoder.decode(5, <int>[]);
      expect(result.type, 'feature_bits');
      expect(result.data['word_length'], 0);
      expect(result.data['payment_secret'],
          {'required': false, 'supported': false});
    });

    test('decoder should fail a fixed-length field of the wrong length', () {
      for (final tag in [1, 16, 19, 23]) {
        expect(
          () => decoder.decode(tag, _getb32PaymentHash().sublist(1)),
          throwsFormatException,
        );
      }
    });

    test('decoder should skip a fallback address with no version', () {
      expect(decoder.decode(9, <int>[]).type, 'unknown tag: 9');
    });

    test('decoder should fail a description that is not UTF-8', () {
      expect(() => decoder.decode(13, <int>[31, 31]), throwsFormatException);
    });

    test('decoder should decode expiry', () {
      // pu
      var b32 = <int>[1, 28];
      var exp = 60;

      var result = decoder.decode(6, b32);
      expect(result.type, 'expiry');
      expect(result.data, exp);
    });
  });
}

List<int> _getb32PaymentHash() => const [
      0,
      0,
      0,
      16,
      4,
      0,
      24,
      4,
      0,
      20,
      3,
      0,
      14,
      2,
      0,
      9,
      0,
      0,
      0,
      16,
      4,
      0,
      24,
      4,
      0,
      20,
      3,
      0,
      14,
      2,
      0,
      9,
      0,
      0,
      0,
      16,
      4,
      0,
      24,
      4,
      0,
      20,
      3,
      0,
      14,
      2,
      0,
      9,
      0,
      4,
      1,
      0
    ];

List<int> _getb32Description() => const [
      6,
      4,
      16,
      6,
      6,
      29,
      11,
      16,
      4,
      1,
      17,
      22,
      30,
      25,
      19,
      6,
      12,
      21,
      18,
      16
    ];
