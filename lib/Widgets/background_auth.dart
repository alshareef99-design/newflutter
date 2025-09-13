import 'package:flutter/material.dart';

class BackgroundAuth extends StatelessWidget {
  final Widget child ;
  const BackgroundAuth({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: Image.asset('assets/Images/background_auth.png',fit: BoxFit.fill,)),
        Positioned.fill(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20,vertical: 50
              ),
              child: Container(
                decoration: BoxDecoration(
                  //color: Colors.white,
                  borderRadius: BorderRadius.circular(20),

                ),
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
