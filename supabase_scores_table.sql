-- Script SQL para crear la tabla de scores en Supabase
-- Ejecuta este script en el SQL Editor de Supabase

-- Crear la tabla de scores
CREATE TABLE IF NOT EXISTS game_scores (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  player_name TEXT NOT NULL,
  score INTEGER NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Crear índice para mejorar el rendimiento de las consultas de top scores
CREATE INDEX IF NOT EXISTS idx_game_scores_score_desc ON game_scores(score DESC);

-- Crear índice para ordenar por fecha
CREATE INDEX IF NOT EXISTS idx_game_scores_created_at ON game_scores(created_at DESC);

-- Política RLS (Row Level Security) - Permitir lectura pública
ALTER TABLE game_scores ENABLE ROW LEVEL SECURITY;

-- Política: Permitir que cualquiera lea los scores
CREATE POLICY "Allow public read access" ON game_scores
  FOR SELECT
  USING (true);

-- Política: Permitir que cualquiera inserte scores
CREATE POLICY "Allow public insert access" ON game_scores
  FOR INSERT
  WITH CHECK (true);

-- Política: Permitir que cualquiera actualice scores (para el caso de reemplazar en top 5)
CREATE POLICY "Allow public update access" ON game_scores
  FOR UPDATE
  USING (true);

-- Política: Permitir que cualquiera elimine scores (para mantener solo top 5)
CREATE POLICY "Allow public delete access" ON game_scores
  FOR DELETE
  USING (true);

-- Función para obtener el top 5 de scores
CREATE OR REPLACE FUNCTION get_top_scores()
RETURNS TABLE (
  id UUID,
  player_name TEXT,
  score INTEGER,
  created_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    gs.id,
    gs.player_name,
    gs.score,
    gs.created_at
  FROM game_scores gs
  ORDER BY gs.score DESC, gs.created_at ASC
  LIMIT 5;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Función para obtener el score mínimo del top 5
CREATE OR REPLACE FUNCTION get_min_top_score()
RETURNS INTEGER AS $$
DECLARE
  min_score INTEGER;
BEGIN
  SELECT COALESCE(MIN(score), 0) INTO min_score
  FROM (
    SELECT score
    FROM game_scores
    ORDER BY score DESC, created_at ASC
    LIMIT 5
  ) AS top_scores;
  
  RETURN COALESCE(min_score, 0);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


