import 'package:bus_tracker/screens/home_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../utils/navigation_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Future<String> _versionNumberFuture;

  final double splashAppImageSize = 0.8;
  final double versionTextSize = 14;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();

    _versionNumberFuture = _fetchVersionNumber();

    _navigateAfterDelay();
  }

  Future<String> _fetchVersionNumber() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));

    NavigationHelper.pushReplacement(context, const HomeScreen());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.lightBlue.shade100, Colors.white],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildAnimatedLogo(context),
              const SizedBox(height: 24),
              _buildAnimatedProgressIndicator(),
              const SizedBox(height: 32),
              _buildVersionText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: FadeTransition(
        opacity: _animation,
        child: Image.asset(
          'assets/images/app_logo.png',
          width: MediaQuery.of(context).size.width * splashAppImageSize,
        ),
      ),
    );
  }

  Widget _buildAnimatedProgressIndicator() {
    return ScaleTransition(
      scale: _animation,
      child: FadeTransition(
        opacity: _animation,
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildVersionText() {
    return ScaleTransition(
      scale: _animation,
      child: FadeTransition(
        opacity: _animation,
        child: FutureBuilder<String>(
          future: _versionNumberFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Text(
                'Loading version...',
                style: TextStyle(fontSize: versionTextSize, color: Colors.grey),
              );
            }

            if (snapshot.hasError) {
              return Text(
                'Version not available',
                style: TextStyle(fontSize: versionTextSize, color: Colors.grey),
              );
            }

            return Text(
              'Version ${snapshot.data}',
              style: TextStyle(
                fontSize: versionTextSize,
                color: Colors.grey[600],
                letterSpacing: 0.5,
              ),
            );
          },
        ),
      ),
    );
  }
}
