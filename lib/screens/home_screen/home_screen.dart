import 'package:bus_tracker/data/bus_route_services.dart';
import 'package:bus_tracker/data/bus_services.dart';
import 'package:bus_tracker/screens/bus_list_screen/bus_list_screen.dart';
import 'package:bus_tracker/screens/home_screen/option_choosing_screen.dart';
import 'package:bus_tracker/utils/navigation_helper.dart';
import 'package:flutter/material.dart';
import '../../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final fromFocusNode = FocusNode();
  final toFocusNode = FocusNode();
  final fromTextCtrl = TextEditingController();
  final toTextCtrl = TextEditingController();
  bool enableButton = false;

  void checkIfChose() {
    if (fromTextCtrl.text.isNotEmpty && toTextCtrl.text.isNotEmpty) {
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ModalRoute? modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    super.didPopNext();
    checkIfChose();
  }

  @override
  Widget build(BuildContext context) {
    checkIfChose();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.lightBlueAccent,
        centerTitle: true,
        title: const Text(
          'Where is my bus',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => NavigationHelper.navigateTo(
                  context,
                  OptionChoosingScreen(
                    isFrom: true,
                    txtCtrl: fromTextCtrl,
                    focusNode: fromFocusNode,
                  )),
              child: TextField(
                enabled: false,
                style: const TextStyle(color: Colors.black),
                controller: fromTextCtrl,
                decoration: InputDecoration(
                    labelText: 'From',
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey)),
                    disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey))),
              ),
            ),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () => NavigationHelper.navigateTo(
                  context,
                  OptionChoosingScreen(
                    isFrom: false,
                    txtCtrl: toTextCtrl,
                    focusNode: toFocusNode,
                  )),
              child: TextField(
                enabled: false,
                style: const TextStyle(color: Colors.black),
                controller: toTextCtrl,
                decoration: InputDecoration(
                    labelText: 'To',
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey)),
                    disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Colors.grey))),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                if (fromTextCtrl.text.isNotEmpty &&
                    toTextCtrl.text.isNotEmpty) {
                  NavigationHelper.navigateTo(
                      context,
                      BusListScreen(
                          fromStop: fromTextCtrl.text,
                          toStop: toTextCtrl.text));
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                    color: (fromTextCtrl.text.isNotEmpty &&
                            toTextCtrl.text.isNotEmpty)
                        ? Colors.lightBlueAccent.shade100
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(6)),
                child: const Text(
                  "Search...",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
