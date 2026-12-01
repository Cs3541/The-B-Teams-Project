
import 'package:flutter/material.dart';
import 'app_top_bar.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  bool _firstChecked = false;
  bool _secondChecked = false;
  bool _thirdChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Daily Check List'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CheckboxListTile(
              title: const Text('Log Sleep'),
              value: _firstChecked,
              onChanged: (value) {
                setState(() {
                  _firstChecked = value!;
                });
              },
            ),

            CheckboxListTile(
              title: const Text('Write Journal'),
              value: _secondChecked,
              onChanged: (value) {
                setState(() {
                  _secondChecked = value!;
                });
              },
            ),

            CheckboxListTile(
              title: const Text('Write Sleep Data'),
              value: _thirdChecked,
              onChanged: (value) {
                setState(() {
                  _thirdChecked = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
