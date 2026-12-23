import 'package:flutter_test/flutter_test.dart';
import 'package:lokara/features/checkout/payment_repository.dart';

void main() {
  group('PaymentInitiation', () {
    test('parses initiate-payment response', () {
      final json = {
        'paymentId': 'pay-1',
        'paymentReference': 'PAY-order-1',
        'snapToken': 'snap-token',
        'redirectUrl': 'https://example.com/redirect',
      };

      final payment = PaymentInitiation.fromJson(
        Map<String, dynamic>.from(json),
      );

      expect(payment.paymentId, 'pay-1');
      expect(payment.paymentReference, 'PAY-order-1');
      expect(payment.snapToken, 'snap-token');
      expect(payment.redirectUrl, 'https://example.com/redirect');
    });

    test('parses optional fields as null when missing', () {
      final json = {'paymentId': 'pay-2', 'paymentReference': 'PAY-2'};

      final payment = PaymentInitiation.fromJson(json);

      expect(payment.snapToken, isNull);
      expect(payment.redirectUrl, isNull);
    });
  });
}
