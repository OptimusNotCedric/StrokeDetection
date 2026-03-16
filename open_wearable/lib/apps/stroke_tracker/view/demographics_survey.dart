import 'package:flutter/material.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:open_earable_flutter/open_earable_flutter.dart';
import 'package:open_wearable/apps/stroke_tracker/controller/logger.dart';
import 'package:open_wearable/apps/stroke_tracker/model/study_protocol.dart';
import 'package:open_wearable/view_models/sensor_configuration_provider.dart';
import 'study_runner.dart';

typedef SurveyResults = Map<String, dynamic>;

/// ---------------------------------------------------------------------------
/// DATA MODEL
/// ---------------------------------------------------------------------------
enum Gender {
  male,
  female,
}

/// ---------------------------------------------------------------------------
/// MAIN SCREEN
/// ---------------------------------------------------------------------------
class SymptomSurveyScreen extends StatefulWidget {
  final StudyProtocol protocol;
  final String experimentId;
  final Wearable leftWearable;
  final Wearable rightWearable;
  final SensorConfigurationProvider leftConfigProvider;
  final SensorConfigurationProvider rightConfigProvider;

  const SymptomSurveyScreen({
    super.key,
    required this.protocol,
    required this.experimentId,
    required this.leftWearable,
    required this.rightWearable,
    required this.leftConfigProvider,
    required this.rightConfigProvider,
  });

  @override
  State<SymptomSurveyScreen> createState() => _SymptomSurveyScreenState();
}

class _SymptomSurveyScreenState extends State<SymptomSurveyScreen> {
  
  TextEditingController ageInputController = TextEditingController();
  TextEditingController predispotionsController = TextEditingController();

  int age = -1;
  Gender? genderChoice;
  
  @override
  Widget build(BuildContext context){
    return PlatformScaffold(
      appBar: PlatformAppBar(title: PlatformText("Fill out the Survey"),),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(10),
        child: Column(
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "How old are you?",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Please enter your age in years",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: ageInputController,
                    keyboardType: TextInputType.number,
                    onChanged: (value) => setState(() {
                      age = int.parse(value);
                    }),
                    decoration: InputDecoration(
                      labelText: "Age",
                      suffixText: "years",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: RadioGroup<Gender>(
              groupValue: genderChoice,
              onChanged: (Gender? value) {
                setState(() {
                  genderChoice = value;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What is your biological gender?",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 12),
                    RadioListTile<Gender>(
                      title: Text("Male"),
                      value: Gender.male,
                    ),
                    RadioListTile<Gender>(
                      title: Text("Female"),
                      value: Gender.female,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Do you have any predispositions that could impede this study?",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: predispotionsController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(padding: EdgeInsetsGeometry.fromLTRB(5, 10, 5, 10),
          child: ElevatedButton(onPressed: _isFilledOut()?_continueButtonPressed:null, child: const Text("Continue")),)
        ],
        
      ),
      )
    );
  }

  void _continueButtonPressed(){
      if(_isFilledOut()){
        _finishSurvey();
      }
  }

  bool _isFilledOut(){
    return age > 0 && !(genderChoice != null);
  }



  Future<void> _finishSurvey() async {
    final results = <String, dynamic>{};

    results["age"] = age;
    results["gender"] = genderChoice.toString().split(".")[1];
    results["predispositions"] = predispotionsController.text;

    final logger = ExperimentLogger();
    final prefix = "${widget.protocol.sessionId}_survey_${DateTime.now()}_";
    await logger.startLogging(prefix, false);

    for (var entry in results.entries) {
      logger.logOtherEvent(
        0,
        "SurveyResults",
        entry.key,
        entry.value.toString(),
      );
    }

    await logger.stopAndWriteLogging(false);

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        platformPageRoute(
          context: context,
          builder: (_) => StudyRunner(
            protocol: widget.protocol,
            leftWearable: widget.leftWearable,
            rightWearable: widget.rightWearable,
            leftConfigProvider: widget.leftConfigProvider,
            rightConfigProvider: widget.rightConfigProvider,
          ),
        ),
      );
    }
  }
}