# Instrucciones para Configurar el Sistema de Scores

## Pasos a Seguir:

### 1. Ejecutar el Script SQL en Supabase

1. Ve a tu proyecto en Supabase: https://ppjsfszaqtreundeonsx.supabase.co
2. Abre el **SQL Editor**
3. Copia y pega el contenido del archivo `supabase_scores_table.sql`
4. Ejecuta el script para crear la tabla `game_scores` y las políticas necesarias

### 2. Verificar la API Key

**IMPORTANTE**: Verifica que la API Key en `lib/main.dart` coincida con tu proyecto Supabase.

- Ve a tu proyecto en Supabase
- Ve a **Settings** > **API**
- Copia la **anon/public** key
- Reemplázala en `lib/main.dart` línea 13

### 3. Instalar Dependencias

Ejecuta en la terminal:
```bash
flutter pub get
```

### 4. Archivos de Audio (Opcional)

Si aún no has agregado los archivos de audio, colócalos en:
- `assets/audio/background_music.mp3`
- `assets/audio/ball_hit_bat.mp3`
- `assets/audio/ball_hit_brick.mp3`
- `assets/audio/brick_break.mp3`

## Funcionalidades Implementadas:

✅ Tabla de scores en Supabase con top 5
✅ Sistema que verifica si un score entra en el top 5
✅ Diálogo para pedir nombre cuando se consigue un score alto
✅ Visualización del top 5 en tiempo real
✅ Reemplazo automático del score más bajo cuando hay 5 scores
✅ Layout responsive (móvil y desktop)

## Estructura de la Tabla:

La tabla `game_scores` tiene:
- `id`: UUID (generado automáticamente)
- `player_name`: TEXT (nombre del jugador)
- `score`: INTEGER (puntaje)
- `created_at`: TIMESTAMP (fecha de creación)

## Políticas de Seguridad:

Las políticas RLS permiten:
- Lectura pública de scores
- Inserción pública de scores
- Actualización pública (para reemplazar en top 5)
- Eliminación pública (para mantener solo top 5)

**Nota**: En producción, considera restringir estas políticas según tus necesidades de seguridad.


