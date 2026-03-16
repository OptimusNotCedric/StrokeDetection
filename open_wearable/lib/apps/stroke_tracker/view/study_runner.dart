import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:open_earable_flutter/open_earable_flutter.dart';
import 'package:open_wearable/apps/stroke_tracker/controller/manager.dart';
import 'package:open_wearable/apps/stroke_tracker/model/config.dart';
import 'package:open_wearable/apps/stroke_tracker/model/study_protocol.dart';
import 'package:open_wearable/view_models/sensor_configuration_provider.dart';



class StudyRunner extends StatefulWidget {
  final StudyProtocol protocol;

  final Wearable leftWearable;
  final Wearable rightWearable;
  final SensorConfigurationProvider leftConfigProvider;
  final SensorConfigurationProvider rightConfigProvider;

  const StudyRunner({
    super.key, 
    required this.protocol,
    required this.leftWearable,
    required this.rightWearable,
    required this.leftConfigProvider,
    required this.rightConfigProvider,
  });

  @override
  State<StudyRunner> createState() => _StudyRunnerState();
}

class _StudyRunnerState extends State<StudyRunner> {
  
String _currentRecordingId = "";

late final ExperimentManager _manager;
late final ExperimentConfig _expConfig;

  late final Future<void> _loadingFuture;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _loadConfigAndInitManager();
  }

  Future<void> _loadConfigAndInitManager() async {

    final sensorConfigs = [
      SensorConfig(sensor: "imu", sampleRate: 50),
      SensorConfig(sensor: "pressure", sampleRate: 50),
      SensorConfig(sensor: "microphone", sampleRate: 48000),
      SensorConfig(sensor: "ppg", sampleRate: 50),
      SensorConfig(sensor: "bone_conduction", sampleRate: 1600),
      SensorConfig(sensor: "temperature", sampleRate: 8),
    ];

    _expConfig = ExperimentConfig(globalSensorConfigs: sensorConfigs);
    _manager = ExperimentManager(
      expConfig: _expConfig,
      leftWearable: widget.leftWearable,
      leftSensorCfgProvider: widget.leftConfigProvider,
      rightWearable: widget.rightWearable,
      rightSensorCfgProvider: widget.rightConfigProvider,
    );
  }

  Future<void> _startMeasuring(String taskName) async {
    //await _manager.deactivateSensors(); // <-- wichtig

    
    final date = DateTime.now().toIso8601String().replaceAll(':', '-');
    
    await _manager.setSensorLogFilePrefix(recordingId);
    await _manager.configureSensors();

    print("Sensoren gestartet");
  }

  Future<void> _leaveStudy(bool needToSave) async {
    await _manager.deactivateSensors();
  }


  

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loadingFuture,
      builder: (context, snapshot) {
       
        final date = DateTime.now().toIso8601String().replaceAll(':', '-');

        return MeasuringScreen(
          duration: step.duration,
          actionButton: step.actionButton,
          debugMode: step.debugMode,
          logger: _logger,
          recordingId: _currentRecordingId,
          stepHeading: step.heading,
          measuringStepCounter: _measuringStepCounter,
          onStart: _startMeasuring,
          onNext: _stopAndConfirm,
          onLeaveStudy: () => _leaveStudy(true),
          signalFrame: step.signalFrame,
          measuringTimes: step.measuringTimes,
          measuringInstructions: step.measuringInstructions,
          counterMode: step.counterMode,
          onActionButtonPressed: () {
            _logger.logOtherEvent(
              _measuringStepCounter + 1,
              step.heading,
              step.heading,
              "ActionButton_Pressed",
            );
          },
          onActionButtonReleased: () {
            _logger.logOtherEvent(
              _measuringStepCounter + 1,
              step.heading,
              step.heading,
              "ActionButton_Released",
            );
          },
          onSignalFrameChanged: (bool isGreen) {
            _logger.logOtherEvent(
              _measuringStepCounter + 1,
              step.heading,
              step.heading,
              isGreen ? "SignalFrame_Start" : "SignalFrame_Stop",
            );
          },
        );
      },
    );
  }
}
