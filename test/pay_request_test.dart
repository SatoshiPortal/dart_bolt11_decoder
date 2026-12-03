import 'package:bolt11_decoder/src/tagged_field.dart';
import 'package:bolt11_decoder/src/pay_request.dart';
import 'package:convert/convert.dart';

import 'package:test/test.dart';

import 'data/test_data.dart';

void main() {
  group('Test Library PayRequest', () {
    test('should initialize with proper bech32 prefix', () {
      testData.forEach((data) {
        var req = Bolt11PaymentRequest(data['request']);
        expect(req.prefix, data['prefix']);
      });
    });

    test('should read an invoice carrying a second, empty feature field', () {
      var pay = Bolt11PaymentRequest(
          'lnbc10m1p45n5sqdq8w3jhxaqpp5wtxkappzcsrlkmgfs6g0zyct0hkhashh7hsaxz7e65slq9fkx7fssp5qurswpc8qurswpc8qurswpc8qurswpc8qurswpc8qurswpc8qurs9qrsgqcqzys9qq04n08puy7q2fyfr3v0ljycqmfl9t26a7h4vr4f43l6dj9v3vsc353dda548nxzxrs8w6jpd608e750e3hu5w5mryt84k2cl7upl9xwcq2ul4kx');

      expect(pay.amount.toString(), '0.01');
      expect(pay.tags.where((t) => t.type == 'feature_bits').length, 2);
      expect(
        pay.tags.firstWhere((t) => t.type == 'payment_hash').data,
        startsWith('72cd6e84'),
      );
    });

    test('should read the BOLT11 vector with fields which must be ignored', () {
      var pay = Bolt11PaymentRequest(
          'lnbc25m1pvjluezpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqdq5vdhkven9v5sxyetpdeessp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygs9q5sqqqqqqqqqqqqqqqqsgq2qrqqqfppnqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqcsenjd934c02h7v9deyju0t43ye2y38nd2h2wr0ykzlqs7v873jkvvg36kfwwmp9lftrn8a3gp4ax52zpvyc7quffgjjj7avx7we9zcp3dce9d');

      expect(pay.amount.toString(), '0.025');
      expect(pay.tags.where((t) => t.type == 'unknown tag: 10').length, 1);
    });

    test('should fail the BOLT11 vectors a reader must fail', () {
      const invalid = {
        'n field of invalid length':
            'lnbc25m1pvjluezpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqdq5vdhkven9v5sxyetpdeessp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygs9q5sqqqqqqqqqqqqqqqqsgqnp5qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqf9dt6rzhc3ynq3u7axf4xc3zaw3fy2kyqal6n86nh5j3lhgcutdjzhvswudd5l8ay9acgrrpd2e6vw9sdqxq6dzq983sgt7dpxk5wacqacdc2y',
        'missing required p field':
            'lnbc25m1pvjluezdq5vdhkven9v5sxyetpdeessp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygs9q5sqqqqqqqqqqqqqqqqsgqjy08jd52dtj25pefkh0enc54lxtjtr8wnum2msrq2d8uztp9vhhpccq93ljpff0kkjgzkzcp2czlyenjphf6upazjlc8uxw7za0ynusqrfhg8u',
        'two distinct p fields':
            'lnbc1pvjluezpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqpp5lllllllllllllllllllllllllllllllllllllllllllllllllllsdpyv36hqmrfvdshgefqwpshjmt9de6zq6rpwd5qsp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygs9g3f93cqturay6zk2fyfcmeflphlzew9wfq0n5nf9hqnlwxthtzqcljcuurljyd2vngkya5hndakf33ghly97qm5nc3umj7jep22nfsq3nr0w8',
        'the same p field twice':
            'lnbc1pvjluezpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqdpyv36hqmrfvdshgefqwpshjmt9de6zq6rpwd5qsp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygs29wywgsx0wpv9t045f683nj97nnjk55wt0exe3eassl6smx60nk9hlaae8vhe0hwv25s6fthcwqkxsw2hpjeptxz7xujtexa3l8jrkcqyn037r',
        'two distinct s fields':
            'lnbc25m1pvjluezpp5qqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqqqsyqcyq5rqwzqfqypqdq5vdhkven9v5sxyetpdeessp5zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zygssp5yg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3zyg3q9q5sqqqqqqqqqqqqqqqqsgqy23f0q2mhf0mnhfesz2lt3j9n8negrgr2a7wd554fppeqnvwz9749j2zmp2jd2sfvn3lzlajhalyxlv2h6ccs6p3yg7wg43y22cazccp5vkkte',
      };

      invalid.forEach((defect, request) {
        expect(
          () => Bolt11PaymentRequest(request),
          throwsFormatException,
          reason: defect,
        );
      });
    });

    test('should initialize with proper payment amount', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        expect(pay.amount.toDouble(), data['amount']);
      });
    });

    test('should initialize with proper timestamp', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        expect(pay.timestamp, data['timestamp']);
      });
    });

    test('should initialize to proper tagged data count', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        expect(pay.tags.length.toInt(), data['tagged'].length);
      });
    });

    test('should initialize with proper signature', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        expect(hex.encode(pay.signature), data['signature']);
      });
    });

    test('should get payment hash from tagged field', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        String? testHash = _getTestItem(data, 'payment_hash');
        String? payHash = _getPayData(pay, 'payment_hash');
        expect(payHash, testHash);
      });
    });

    test('should get description from tagged field', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        String? testDesc = _getTestItem(data, 'description');
        String? payDesc = _getPayData(pay, 'description');
        expect(payDesc, testDesc);
      });
    });

    test('properly calculates expiry', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        int? testExpiry = _getTestItem(data, 'expiry');
        int? payExpiry = _getPayData(pay, 'expiry');
        expect(payExpiry, testExpiry);
      });
    });

    test('properly calculates payee_pubkey', () {
      testData.forEach((data) {
        // TODO: no test data
      });
    });

    test('properly calculates purpose_hash', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        String? testHash = _getTestItem(data, 'purpose_hash');
        String? payHash = _getPayData(pay, 'purpose_hash');
        expect(payHash, testHash);
      });
    });

    test('properly calculates min_final_cltv_expiry', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        int? testCLTV = _getTestItem(data, 'min_final_cltv_expiry');
        int? payCLTV = _getPayData(pay, 'min_final_cltv_expiry');
        expect(payCLTV, testCLTV);
      });
    });

    test('properly processes fallback_address', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        String? testAddr = _getTestItem(data, 'fallback_address');
        String? payAddr = _getPayData(pay, 'fallback_address');
        expect(payAddr, testAddr);
      });
    });

    test('properly processes routing info', () {
      testData.forEach((data) {
        var pay = Bolt11PaymentRequest(data['request']);
        dynamic testRoute = _getTestItem(data, 'routing');
        dynamic payRoute = _getPayData(pay, 'routing');
        expect(testRoute, payRoute);
        if (testRoute != null) {
          Map tr = testRoute[0];
          Map? pr = payRoute[0];
          tr.forEach((key, value) {
            expect(pr!.containsKey(key), true);
            expect(pr[key], tr[key]);
          });
        }
      });
    });
  });
}

dynamic _getPayData(Bolt11PaymentRequest pay, String type) {
  try {
    return pay.tags.firstWhere((TaggedField tag) => tag.type == type).data;
  } catch (e) {
    if (e is! StateError) {
      rethrow;
    }
    return null;
  }
}

dynamic _getTestItem(data, String type) {
  try {
    return data['tagged'].firstWhere(
      (tag) => tag['type'] == type,
    )['data'];
  } catch (e) {
    if (e is! StateError) {
      rethrow;
    }
    return null;
  }
}
