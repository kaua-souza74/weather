import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  // Substitua pela chave real fornecida pelo seu instrutor
  final String apiKey = "bbe5ce0920ba0b320574fb14bbee1789"; 

  Future<Map<String, dynamic>> fetchWeather(String cityName) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric&lang=pt_br'
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw Exception("Cidade não encontrada. Verifique a grafia!");
      } else {
        throw Exception("Erro no servidor. Tente novamente mais tarde.");
      }
    } catch (e) {
      // Captura falta de internet ou problemas de rede
      throw Exception("Sem conexão com a internet ou erro inesperado.");
    }
  }
}