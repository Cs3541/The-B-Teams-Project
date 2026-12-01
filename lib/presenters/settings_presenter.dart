import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/settings_model.dart';

class SettingsPresenter extends ChangeNotifier {
  static const _storageKey = 'background_color';
  SettingsModel _theme = SettingsModel.purple;
  bool _changed = false;

  SettingsModel get theme => _theme;

  //Inital Color creation
  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    if (_changed) return;
    final saved = preferences.getString(_storageKey);
    _theme = SettingsModel.values.firstWhere(
      (option) => option.name == saved,
      orElse: () => SettingsModel.purple,
    );
    notifyListeners();
  }

  //Sets the background color
  Future<void> setBackground(SettingsModel background) async {
    _changed = true;
    _theme = background;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, background.name);
    if (!saved) throw Exception('Could not save the background color.');
  }
}
