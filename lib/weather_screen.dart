import 'package:flutter/material.dart';
import 'weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  Map<String, dynamic>? _weatherData;
  bool _isLoading = false;
  String _errorMessage = '';

  void _searchWeather() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _weatherData = null;
    });

    try {
      final data = await _weatherService.fetchWeather(city);
      setState(() {
        _weatherData = data;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Previsão do Tempo'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Interface de Busca
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Digite o nome da cidade',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.location_city),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _searchWeather,
              icon: const Icon(Icons.search),
              label: const Text('Buscar Clima'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 30),

            // 2. Gerenciamento de Estados (Interface Dinâmica)
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: centerText, // Ajustado internamente para consistência
              )
            else if (_weatherData != null)
              _buildWeatherInfo()
          ],
        ),
      ),
    );
  }

  // Helper para centralizar texto no tratamento de erros
  TextAlign get centerText => TextAlign.center;

  // 3. Exibição dos Dados Climáticos
  Widget _buildWeatherInfo() {
    final name = _weatherData!['name'];
    final temp = _weatherData!['main']['temp'].toStringAsFixed(1);
    final humidity = _weatherData!['main']['humidity'];
    final description = _weatherData!['weather'][0]['description'];
    final iconCode = _weatherData!['weather'][0]['icon'];
    
    // URL oficial da OpenWeather para buscar os ícones
    final iconUrl = 'https://openweathermap.org/img/wn/$iconCode@2x.png';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Image.network(
              iconUrl,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.wb_sunny, size: 50),
            ),
            Text(
              '$temp°C',
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
            ),
            Text(
              description.toString().toUpperCase(),
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.water_drop, color: Colors.blue),
                const SizedBox(width: 5),
                Text(
                  'Umidade: $humidity%',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}