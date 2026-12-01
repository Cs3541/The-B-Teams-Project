import 'package:flutter/material.dart';
import 'app_top_bar.dart';
import '../presenters/analytics_presenter.dart';
import '../models/sleep_log_model.dart';
import '../presenters/sleep_log_presenter.dart';


import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_core/theme.dart';

class AnalyticsListScreen extends StatefulWidget {
  const AnalyticsListScreen({super.key});

  @override
  State<AnalyticsListScreen> createState() => _AnalyticsListScreenState();
}

class _AnalyticsListScreenState extends State<AnalyticsListScreen> {
  final AnalyticsPresenter _presenter = AnalyticsPresenter();
  final SleepLogPresenter _sleepLogPresenter = SleepLogPresenter();
  List<SleepLog> _logs = [];
    bool _isLoading = true;

  Future<void> _loadLogs() async {
    try {
      final logs = await _sleepLogPresenter.loadLogs();

      if (!mounted) return;

      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      
      setState(() => _isLoading = false);
      _showMessage(error.toString());
    }
  }
    void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    _loadLogs();
    return Scaffold(
      appBar: const AppTopBar(
        title: 'Analytics Tab',
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? const Center(
                  child: Text(
                    'No sleep logs available.',
                    style: TextStyle(fontSize: 18),
                  ),
                )
      :Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context)
                  .colorScheme
                  .tertiaryContainer,
                borderRadius: BorderRadius.circular(15),
              ), 
              child: Column(
                children: [
                  Text(
                    'Average Amount of Sleep:\n ${_presenter.getAverageSleep(_logs)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SfChartTheme(
                  data: SfChartThemeData(
                    // Sets the default text color for both X and Y axis labels
                    axisLabelColor: Theme.of(context).colorScheme.primary, 
                    ),
                    child: SfCartesianChart(
                      primaryXAxis: NumericAxis(
                        majorGridLines: const MajorGridLines(width: 0),
                        minorGridLines: const MinorGridLines(width: 0),
                      ),
                      series: <CartesianSeries<SleepLog, int>>[
                        ColumnSeries<SleepLog, int>(
                          dataSource: _logs,

                          xValueMapper: (SleepLog data, int index) => index,
                          yValueMapper: (SleepLog data, _) => data.duration.inMinutes / 60, // Convert to hours

                          width: .99,
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
