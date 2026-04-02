import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../utils/app_constants.dart';

class TwelveDataSocketService {
  WebSocketChannel? _channel;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get stream => _controller.stream;

  void connect(List<String> symbols) {
    disconnect();

    final wsUrl = '${AppConstants.twelveWsUrl}?apikey=${AppConstants.twelveApiKey}';

    print('Connecting WS: $wsUrl');

    _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    _channel!.stream.listen(
      (message) {
        print('WS RAW => $message');

        try {
          final decoded = jsonDecode(message);
          if (decoded is Map<String, dynamic>) {
            _controller.add(decoded);
          }
        } catch (e) {
          print('WS Parse Error: $e');
        }
      },
      onDone: () {
        print('WS disconnected');
      },
      onError: (e) {
        print('WS error: $e');
      },
    );

    subscribe(symbols);
  }

  void subscribe(List<String> symbols) {
    final payload = {
      "action": "subscribe",
      "params": {"symbols": symbols.join(",")},
    };

    print('WS SUBSCRIBE => ${jsonEncode(payload)}');
    _channel?.sink.add(jsonEncode(payload));
  }

  void unsubscribe(List<String> symbols) {
    final payload = {
      "action": "unsubscribe",
      "params": {"symbols": symbols.join(",")},
    };

    _channel?.sink.add(jsonEncode(payload));
  }

  void heartbeat() {
    final payload = {"action": "heartbeat"};
    _channel?.sink.add(jsonEncode(payload));
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _controller.close();
  }
}
