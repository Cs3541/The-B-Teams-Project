import '../models/sleep_log_model.dart';

class AnalyticsPresenter {

  String getAverageSleep(List<SleepLog> data) {
    double totalSleep = 0;
  
    for (int i = 0; i < data.length; i++){
      SleepLog temp = data.elementAt(i);
      totalSleep += temp.duration.inMinutes / 60; // Convert duration to hours
    }
    double avgSleep = totalSleep/data.length;
    double minutes = (avgSleep - avgSleep.toInt()) * 60;
    return "${avgSleep.toInt()} hours and ${minutes.round()} minutes";
}
}
