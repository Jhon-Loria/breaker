-- Script para corregir las políticas RLS en Supabase
-- Ejecuta este script en el SQL Editor de Supabase si tienes problemas al guardar scores

-- 1. Asegurar que RLS esté habilitado
ALTER TABLE game_scores ENABLE ROW LEVEL SECURITY;

-- 2. Eliminar políticas existentes si existen (para evitar duplicados)
DROP POLICY IF EXISTS "Allow public read access" ON game_scores;
DROP POLICY IF EXISTS "Allow public insert access" ON game_scores;
DROP POLICY IF EXISTS "Allow public delete access" ON game_scores;
DROP POLICY IF EXISTS "Allow public update access" ON game_scores;

-- 3. Crear política de lectura (SELECT)
CREATE POLICY "Allow public read access" ON game_scores
  FOR SELECT
  USING (true);

-- 4. Crear política de inserción (INSERT) - ESTA ES LA MÁS IMPORTANTE
CREATE POLICY "Allow public insert access" ON game_scores
  FOR INSERT
  WITH CHECK (true);

-- 5. Crear política de eliminación (DELETE)
CREATE POLICY "Allow public delete access" ON game_scores
  FOR DELETE
  USING (true);

-- Verificar que las políticas estén creadas
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
FROM pg_policies 
WHERE tablename = 'game_scores';

