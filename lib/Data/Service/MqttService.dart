import 'dart:convert';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  final client = MqttServerClient('broker.hivemq.com', '');

  Function(String, double, double)? onLocationUpdate;

  Future<void> connect() async {
    client.port = 1883;
    client.keepAlivePeriod = 20;
    client.clientIdentifier = 'flutter_client_${DateTime.now().millisecondsSinceEpoch}';

    await client.connect();

    client.subscribe('delivery/agent/location', MqttQos.atMostOnce);

    client.updates!.listen((events) {
      final recMess = events[0].payload as MqttPublishMessage;
      final payload =
          MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      final data = jsonDecode(payload);

      onLocationUpdate?.call(
        data['agentId'],
        data['lat'],
        data['lng'],
      );
    });
  }
}
