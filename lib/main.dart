import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Stripe.publishableKey =
  'pk_test_51QN06FG19Ph4QwWEVkt2CRF07E9FnhtCDE7tk65r5gqw7C7XY7dpUCEy0X0Yb3pNij2i8QzTag1q1UMCw0BbUjXH00oedVeoDa';
  await Stripe.instance.applySettings();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: PaymentPage());
  }
}

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  bool loading = false;
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:4242'));

  Future makePayment() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await dio.post('/create-payment-intent', data: {
        'amount': 1000, 'currency': 'usd'
      });

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.data}');
      }

      final clientSecret = response.data['clientSecret'];

      await Stripe.instance.initPaymentSheet(
          paymentSheetParameters: SetupPaymentSheetParameters(
              paymentIntentClientSecret: clientSecret
          ));

      await Stripe.instance.presentPaymentSheet();

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Success')));
    }
    catch (e){
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e}')));
    }
    finally{
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: loading ? CircularProgressIndicator() : ElevatedButton(onPressed: makePayment, child: Text('Pay \$10')),
      ),
    );
  }
}
