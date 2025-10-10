-- Supabase Database Schema for Dots and Boxes Game
-- Execute these commands in your Supabase SQL Editor

-- Create games table
CREATE TABLE games (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    status TEXT DEFAULT 'waiting' CHECK (status IN ('waiting', 'in_progress', 'completed', 'abandoned')),
    grid_size INTEGER DEFAULT 4 CHECK (grid_size >= 2 AND grid_size <= 8),
    current_player INTEGER DEFAULT 0,
    winner_id UUID,
    game_code TEXT UNIQUE,
    max_players INTEGER DEFAULT 2 CHECK (max_players >= 2 AND max_players <= 4),
    created_by UUID
);

-- Create game_players table
CREATE TABLE game_players (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    player_name TEXT NOT NULL,
    player_color TEXT NOT NULL,
    player_index INTEGER NOT NULL,
    score INTEGER DEFAULT 0,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(game_id, player_index)
);

-- Create game_moves table
CREATE TABLE game_moves (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    player_index INTEGER NOT NULL,
    move_type TEXT CHECK (move_type IN ('horizontal', 'vertical')),
    row_position INTEGER NOT NULL,
    col_position INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    move_number INTEGER NOT NULL
);

-- Create game_boxes table to track completed boxes
CREATE TABLE game_boxes (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    row_position INTEGER NOT NULL,
    col_position INTEGER NOT NULL,
    owner_player_index INTEGER NOT NULL,
    completed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(game_id, row_position, col_position)
);

-- Create indexes for better performance
CREATE INDEX idx_games_status ON games(status);
CREATE INDEX idx_games_code ON games(game_code);
CREATE INDEX idx_game_players_game_id ON game_players(game_id);
CREATE INDEX idx_game_moves_game_id ON game_moves(game_id);
CREATE INDEX idx_game_moves_move_number ON game_moves(game_id, move_number);
CREATE INDEX idx_game_boxes_game_id ON game_boxes(game_id);

-- Enable Row Level Security (RLS)
ALTER TABLE games ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_players ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_moves ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_boxes ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for games table
CREATE POLICY "Anyone can read games" ON games FOR SELECT USING (true);
CREATE POLICY "Anyone can create games" ON games FOR INSERT WITH CHECK (true);
CREATE POLICY "Anyone can update games" ON games FOR UPDATE USING (true);

-- Create RLS policies for game_players table
CREATE POLICY "Anyone can read game players" ON game_players FOR SELECT USING (true);
CREATE POLICY "Anyone can insert game players" ON game_players FOR INSERT WITH CHECK (true);
CREATE POLICY "Anyone can update game players" ON game_players FOR UPDATE USING (true);

-- Create RLS policies for game_moves table
CREATE POLICY "Anyone can read game moves" ON game_moves FOR SELECT USING (true);
CREATE POLICY "Anyone can insert game moves" ON game_moves FOR INSERT WITH CHECK (true);

-- Create RLS policies for game_boxes table
CREATE POLICY "Anyone can read game boxes" ON game_boxes FOR SELECT USING (true);
CREATE POLICY "Anyone can insert game boxes" ON game_boxes FOR INSERT WITH CHECK (true);

-- Enable realtime for all tables
ALTER PUBLICATION supabase_realtime ADD TABLE games;
ALTER PUBLICATION supabase_realtime ADD TABLE game_players;
ALTER PUBLICATION supabase_realtime ADD TABLE game_moves;
ALTER PUBLICATION supabase_realtime ADD TABLE game_boxes;