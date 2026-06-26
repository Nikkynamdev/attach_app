import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorPayPayment extends GetxController {
  late Razorpay _razorpay;
  RxString paymentStatus = ''.obs;

  late Function(String paymentId) onPaymentSuccessCallback;

  RazorPayPayment() {
    _initializeRazorpay();
  }

  void _initializeRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> initiateOnlinePayment({
    required double amount,
    required Function(String paymentId) onPaymentSuccess,
    required Function onPaymentError,
  }) async {
    onPaymentSuccessCallback = onPaymentSuccess;

    try {
      var options = {
        'key': 'rzp_live_RU1cUpYyBGAjlX',
        'name': 'Attach',
        'amount': amount * 100,
        'description': 'Payment for services',
        'currency': 'INR',
        'theme': {'color': '#3399cc'},
      };

      _razorpay.open(options);
    } catch (e) {
      print("Error initializing Razorpay: $e");
      onPaymentError();
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    paymentStatus.value = 'success';
    print(
      "razorpay  response ========================================================== ",
    );
    print(response.paymentId);
    // Ensure the callback function is called
    onPaymentSuccessCallback(response.paymentId ?? '');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    paymentStatus.value = 'failed';
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    paymentStatus.value = 'external_wallet';
  }

  void clear() {
    _razorpay.clear();
  }

  @override
  void dispose() {
    clear();
    super.dispose();
  }
}
