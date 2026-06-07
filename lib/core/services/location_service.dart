import 'package:geolocator/geolocator.dart';

class LocationService {
  /// Obtém a posição atual do dispositivo lidando com permissões e GPS desligado.
  Future<Position> obterPosicaoAtual() async {
    bool servicoAtivo;
    LocationPermission permissao;

    // 1. Verificar se o serviço de GPS está ativo no celular
    servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      throw Exception('O serviço de localização (GPS) está desativado no celular. Por favor, ative-o nas configurações.');
    }

    // 2. Verificar o status da permissão
    permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      // Solicitar permissão de forma interativa
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        throw Exception('A permissão de localização foi negada.');
      }
    }

    // 3. Tratar se a permissão foi permanentemente negada
    if (permissao == LocationPermission.deniedForever) {
      throw Exception('A permissão de localização está permanentemente negada. Ative-a manualmente nas configurações do seu aplicativo.');
    }

    // 4. Se tudo estiver ok, capturar as coordenadas reais de alta precisão
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
}
