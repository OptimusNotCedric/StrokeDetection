//to distinguishe different screens during the study

enum StudyStepType { instruction, measuring }

class StudyStep {
  final StudyStepType type;
  final String heading;
  final String pathToImage;
  final String description;
  final String practiceText;
  final int repetitions;
  final List<int> measuringTimes;
  final List<String> measuringInstructions;
  final bool debugMode;
  final bool secondaryDescription;
  final String secondaryDescriptionString;

  StudyStep({
    required this.type,
    this.heading = "",
    this.pathToImage = "",
    this.description = "",
    this.practiceText = "",
    this.repetitions = 1,
    this.measuringTimes = const [0, 0],
    this.measuringInstructions = const [""],
    this.debugMode = false,
    this.secondaryDescription = false,
    this.secondaryDescriptionString = "",
  });
}