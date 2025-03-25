import 'package:bus_tracker/data/bus_route_services.dart';
import 'package:bus_tracker/models/stop_model.dart';
import 'package:flutter/material.dart';

class OptionChoosingScreen extends StatefulWidget {
  const OptionChoosingScreen(
      {super.key,
      required this.isFrom,
      required this.txtCtrl,
      required this.focusNode});

  final bool isFrom;
  final TextEditingController txtCtrl;
  final FocusNode focusNode;

  @override
  State<OptionChoosingScreen> createState() => _OptionChoosingScreenState();
}

class _OptionChoosingScreenState extends State<OptionChoosingScreen> {
  final busRoteServices = BusRoutesService();
  late List<Stop> stops = [];
  late List<Stop> filteredData = [];
  String? selectedValue;

  _fetchStops() async {
    final data = await busRoteServices.fetchUniqueStops();
    setState(() {
      stops = data;
    });
    _searchData('');
  }

  _searchData(String query) {
    if (query != '') {
      filteredData = stops
          .where((e) => e.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } else {
      filteredData = stops;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              focusNode: widget.focusNode,
              onChanged: (value) => _searchData(value),
              controller: widget.txtCtrl,
              decoration: InputDecoration(
                  labelText: widget.isFrom ? 'From' : 'To',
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
            stops.isEmpty
                ? const SizedBox(
                    height: 30, width: 30, child: CircularProgressIndicator())
                : Expanded(
                    child: ListView.builder(
                        itemCount: filteredData.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            onTap: () {
                              setState(() {
                                selectedValue = filteredData[index].name;
                                widget.txtCtrl.text = selectedValue ?? '';
                                Navigator.pop(context);
                              });
                            },
                            title: Text(filteredData[index].name),
                          );
                        }))
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.focusNode.requestFocus());
    _fetchStops();
  }
}
