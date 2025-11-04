import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/widgets/game_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Supabase
  // NOTA: Verifica que la URL y API key coincidan con tu proyecto
  try {
    print('Inicializando Supabase...');
    print('URL: https://fhqkawzltegysrfcnbrt.supabase.co');
    
    await Supabase.initialize(
      url: 'https://fhqkawzltegysrfcnbrt.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZocWthd3psdGVneXNyZmNuYnJ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE3MDQ0MzQsImV4cCI6MjA3NzI4MDQzNH0.lO84El-97OrKojA38G0Fldp-lSzxShVzXZTQGZ5ldZs',
      debug: true, // Habilitar modo debug para ver más detalles
    );
    
    print('✅ Supabase inicializado correctamente');
  } catch (e, stackTrace) {
    print('❌ ERROR al inicializar Supabase:');
    print('   Error: $e');
    print('   Tipo: ${e.runtimeType}');
    print('   Stack: $stackTrace');
    
    // Si es error de API key, mostrar mensaje más claro
    if (e.toString().contains('Invalid API key') || 
        e.toString().contains('401') ||
        e.toString().contains('Unauthorized')) {
      print('');
      print('🔴 PROBLEMA: API Key inválida o URL incorrecta');
      print('   Verifica en Supabase:');
      print('   1. Settings → API → Project URL');
      print('   2. Settings → API → anon public key');
      print('   Asegúrate de que coincidan con las del código');
    }
    
    // Continuar aunque falle la inicialización de Supabase
  }

  runApp(const GameApp());
}