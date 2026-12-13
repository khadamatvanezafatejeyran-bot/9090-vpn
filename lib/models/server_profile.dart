enum VpnEngine { xray, wireguard }

class ServerProfile {
  const ServerProfile({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.engine,
    required this.protocol,
    this.config,
  });

  final String id;
  final String name;
  final String countryCode;
  final VpnEngine engine;
  final String protocol;
  final String? config;

  factory ServerProfile.fromJson(
    Map<String, dynamic> json, {
    bool withConfig = false,
  }) {
    final engineValue = json['engine'];
    final engine = switch (engineValue) {
      'xray' => VpnEngine.xray,
      'wireguard' => VpnEngine.wireguard,
      _ => throw const FormatException('Unknown VPN engine'),
    };
    final id = json['id'];
    final name = json['name'];
    final countryCode = json['countryCode'];
    final protocol = json['protocol'];
    final config = json['config'];

    if (id is! String ||
        id.isEmpty ||
        name is! String ||
        name.isEmpty ||
        countryCode is! String ||
        !RegExp(r'^[A-Z]{2}$').hasMatch(countryCode) ||
        protocol is! String ||
        protocol.isEmpty) {
      throw const FormatException('Invalid server details');
    }
    if (withConfig && (config is! String || config.isEmpty)) {
      throw const FormatException('Server profile is missing');
    }

    return ServerProfile(
      id: id,
      name: name,
      countryCode: countryCode,
      engine: engine,
      protocol: protocol,
      config: withConfig ? config as String : null,
    );
  }
}
