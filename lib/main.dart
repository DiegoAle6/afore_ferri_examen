import 'package:flutter/material.dart';

void main() {
  runApp(const AforoFerryApp());
}

class AforoFerryApp extends StatelessWidget {
  const AforoFerryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo – Ferry Cozumel',
      debugShowCheckedModeBanner: false,
      home: const PantallaAforo(),
    );
  }
}

class PantallaAforo extends StatefulWidget {
  const PantallaAforo({super.key});

  @override
  State<PantallaAforo> createState() => _PantallaAforoState();
}

class _PantallaAforoState extends State<PantallaAforo> {
  int capacidadMaxima = 800;
  int aforo = 0;

  final TextEditingController _capacidadController = TextEditingController();
  final List<String> _historial = [];
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _capacidadController.text = capacidadMaxima.toString();
  }

  @override
  void dispose() {
    _capacidadController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Porcentaje de ocupación
  double get _porcentaje => capacidadMaxima > 0 ? (aforo / capacidadMaxima) : 0;

  // Color del semáforo según porcentaje
  String get _colorActivo {
    if (_porcentaje < 0.6) return "verde";
    if (_porcentaje < 0.9) return "amarillo";
    return "rojo";
  }

  // Agregar evento al historial
  void _agregarHistorial(String accion) {
    setState(() {
      _historial.insert(0, accion);
      if (_historial.length > 5) {
        _historial.removeLast();
      }
    });
  }

  // Incrementar aforo
  void _incrementarAforo(int cantidad) {
    setState(() {
      if (aforo + cantidad <= capacidadMaxima) {
        aforo += cantidad;
        _agregarHistorial("+$cantidad Aforo: $aforo/$capacidadMaxima");
      }
    });
  }

  // Decrementar aforo
  void _decrementarAforo(int cantidad) {
    setState(() {
      if (aforo >= cantidad) {
        aforo -= cantidad;
        _agregarHistorial("-$cantidad Aforo: $aforo/$capacidadMaxima");
      }
    });
  }

  // Reiniciar aforo
  void _reiniciar() {
    setState(() {
      aforo = 0;
      _agregarHistorial("Reset Aforo: $aforo/$capacidadMaxima");
    });
  }

  // Aplicar capacidad máxima
  void _aplicarCapacidad() {
    final nuevaCapacidad = int.tryParse(_capacidadController.text);
    if (nuevaCapacidad != null && nuevaCapacidad > 0) {
      setState(() {
        capacidadMaxima = nuevaCapacidad;
        if (aforo > capacidadMaxima) {
          aforo = capacidadMaxima;
        }
        _agregarHistorial("Capacidad: $capacidadMaxima");
      });
    }
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Aforo – Ferry Cozumel'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          
          // Imagen ilustrativa
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/14/fd/0d/68/disfruta-de-los-colores.jpg?w=1200&h=-1&s=1', // Reemplaza con una URL válida
              height: 50,
              width: 50,
              fit: BoxFit.cover,
            ),
          ),

          // Campo de capacidad + botón aplicar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _capacidadController,
                    focusNode: _focusNode,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Capacidad máxima',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _aplicarCapacidad,
                  child: const Text('Aplicar'),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 10),

          // Panel de estado (aforo, barra, semáforo)
          // Aforo actual
          Text(
            'Aforo: $aforo / $capacidadMaxima',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          
          // Porcentaje
          Text(
            '${(_porcentaje * 100).toStringAsFixed(1)}%',
            style: const TextStyle(fontSize: 22),
          ),

          const SizedBox(height: 20),

          // Barra de progreso
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: LinearProgressIndicator(
              value: _porcentaje,
              minHeight: 15,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _colorActivo == "verde" 
                    ? Colors.green 
                    : _colorActivo == "amarillo" 
                        ? Colors.yellow[700]! 
                        : Colors.red,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Semáforo
          _buildLuz(Colors.red, _colorActivo == "rojo"),
          _buildLuz(Colors.yellow, _colorActivo == "amarillo"),
          _buildLuz(Colors.green, _colorActivo == "verde"),

          const SizedBox(height: 10),

          // Botones de control
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => _incrementarAforo(1),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("+1"),
              ),
              ElevatedButton(
                onPressed: () => _incrementarAforo(2),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("+2"),
              ),
              ElevatedButton(
                onPressed: () => _incrementarAforo(5),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("+5"),
              ),
              ElevatedButton(
                onPressed: () => _decrementarAforo(1),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text("-1"),
              ),
              ElevatedButton(
                onPressed: () => _decrementarAforo(5),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text("-5"),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Botones de control (+/-)
          // Botón reiniciar
          ElevatedButton(
            onPressed: _reiniciar,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text("Reiniciar"),
          ),

          const SizedBox(height: 20),

          // Historial de eventos (Expanded + ListView)
          // Lista de historial
          Expanded(
            child: ListView.builder(
              itemCount: _historial.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      border: Border.all(color: Colors.blue[200]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history,
                          color: Colors.blue[700],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _historial[index],
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Método luz del semáforo
  Widget _buildLuz(Color color, bool encendida) {
    return Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: encendida ? color : color.withOpacity(0.3),
        border: Border.all(color: Colors.black, width: 2),
      ),
    );
  }
}