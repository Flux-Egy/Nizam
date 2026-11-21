import 'package:nizam/core/platform/health_platform.dart';

/// A phone with Health Connect (or a step sensor) and canned data.
class FakeHealthPlatform implements HealthPlatform {
  FakeHealthPlatform({
    this.healthStatus = HealthConnectStatus.available,
    this.grantOnRequest = const {'steps', 'distance', 'sleep', 'weight'},
    this.days = const [],
    this.sleeps = const [],
    this.weights = const [],
    this.hasSensor = true,
  });

  HealthConnectStatus healthStatus;
  Set<String> grantOnRequest;
  Set<String> granted = {};
  List<HealthDayData> days;
  List<SleepData> sleeps;
  List<WeightData> weights;
  bool hasSensor;

  /// The step counter's next reading.
  int? sensorTotal;

  int permissionRequests = 0;
  int opened = 0;

  @override
  Future<HealthConnectStatus> status() async => healthStatus;

  @override
  Future<Set<String>> requestPermissions() async {
    permissionRequests++;
    return granted = {...grantOnRequest};
  }

  @override
  Future<Set<String>> grantedPermissions() async => granted;

  @override
  Future<List<HealthDayData>> readDays(int days) async => this.days;

  @override
  Future<List<SleepData>> readSleep(int days) async => sleeps;

  @override
  Future<List<WeightData>> readWeights(int days) async => weights;

  @override
  Future<void> openHealthConnect() async => opened++;

  @override
  Future<bool> sensorAvailable() async => hasSensor;

  @override
  Future<bool> requestActivityRecognition() async => true;

  @override
  Future<int?> sensorSteps() async => sensorTotal;
}
