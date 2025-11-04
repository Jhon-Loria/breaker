-- SOLUCIÓN FINAL PARA EL ERROR DE GUARDAR SCORES
-- Ejecuta este script COMPLETO en el SQL Editor de Supabase

-- 1. Verificar que RLS esté habilitado
ALTER TABLE game_scores ENABLE ROW LEVEL SECURITY;

-- 2. ELIMINAR todas las políticas existentes (para empezar desde cero)
DROP POLICY IF EXISTS "Allow public read access" ON game_scores;
DROP POLICY IF EXISTS "Allow public insert access" ON game_scores;
DROP POLICY IF EXISTS "Allow public delete access" ON game_scores;
DROP POLICY IF EXISTS "Allow public update access" ON game_scores;

-- 3. CREAR las políticas nuevamente (asegurarse de que funcionen)
CREATE POLICY "Allow public read access" ON game_scores
  FOR SELECT
  USING (true);

CREATE POLICY "Allow public insert access" ON game_scores
  FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Allow public delete access" ON game_scores
  FOR DELETE
  USING (true);

-- 4. Verificar que las políticas estén creadas y activas
SELECT 
  policyname,
  cmd,
  permissive,
  roles
FROM pg_policies 
WHERE tablename = 'game_scores';

-- 5. PROBAR LA INSERCIÓN DIRECTAMENTE (esto debería funcionar)
-- Descomenta las siguientes líneas para probar:
-- INSERT INTO game_scores (player_name, score) VALUES ('Test Final', 999);
-- SELECT * FROM game_scores WHERE player_name = 'Test Final';
-- DELETE FROM game_scores WHERE player_name = 'Test Final';

