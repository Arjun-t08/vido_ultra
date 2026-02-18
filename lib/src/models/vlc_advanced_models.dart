import 'package:flutter_vlc_player/flutter_vlc_player.dart';

class VlcTrackModel {
  final int id;
  final String name;

  VlcTrackModel({required this.id, required this.name});

  factory VlcTrackModel.fromVlc(int id, String name) {
    return VlcTrackModel(id: id, name: name);
  }
}

enum HardwareAcceleration { none, automatic, full }

extension HwAccExtension on HardwareAcceleration {
  HwAcc toVlc() {
    switch (this) {
      case HardwareAcceleration.none:
        return HwAcc.disabled;
      case HardwareAcceleration.automatic:
        return HwAcc.auto;
      case HardwareAcceleration.full:
        return HwAcc.decoding;
    }
  }
}
