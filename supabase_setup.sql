-- ════════════════════════════════════════════════════
-- NutriScience - Supabase Database Setup
-- Run this SQL in your Supabase SQL Editor
-- ════════════════════════════════════════════════════

-- ──────────────────────────────────────────
-- 1. PROFILES TABLE
-- ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  age INTEGER NOT NULL,
  gender TEXT NOT NULL CHECK (gender IN ('male', 'female')),
  height_cm DOUBLE PRECISION NOT NULL,
  weight_kg DOUBLE PRECISION NOT NULL,
  goal TEXT NOT NULL CHECK (goal IN ('fat_loss', 'muscle_gain', 'maintenance')),
  activity_level TEXT NOT NULL CHECK (activity_level IN ('sedentary', 'light', 'moderate', 'very_active', 'athlete')),
  target_weight DOUBLE PRECISION,
  bmi DOUBLE PRECISION,
  bmr DOUBLE PRECISION,
  tdee DOUBLE PRECISION,
  calorie_target DOUBLE PRECISION,
  protein_target DOUBLE PRECISION,
  carb_target DOUBLE PRECISION,
  fat_target DOUBLE PRECISION,
  fiber_target DOUBLE PRECISION,
  water_target DOUBLE PRECISION,
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ
);

-- ──────────────────────────────────────────
-- 2. FOODS TABLE
-- ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS foods (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  food_name TEXT NOT NULL,
  calories_per_100g DOUBLE PRECISION NOT NULL,
  protein_per_100g DOUBLE PRECISION NOT NULL DEFAULT 0,
  carbs_per_100g DOUBLE PRECISION NOT NULL DEFAULT 0,
  fat_per_100g DOUBLE PRECISION NOT NULL DEFAULT 0,
  fiber_per_100g DOUBLE PRECISION NOT NULL DEFAULT 0,
  sugar_per_100g DOUBLE PRECISION NOT NULL DEFAULT 0,
  category TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ──────────────────────────────────────────
-- 3. MEALS TABLE
-- ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS meals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  meal_type TEXT CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snack')),
  total_calories DOUBLE PRECISION NOT NULL DEFAULT 0,
  total_protein DOUBLE PRECISION NOT NULL DEFAULT 0,
  total_carbs DOUBLE PRECISION NOT NULL DEFAULT 0,
  total_fat DOUBLE PRECISION NOT NULL DEFAULT 0,
  total_fiber DOUBLE PRECISION NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ──────────────────────────────────────────
-- 4. MEAL ITEMS TABLE
-- ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS meal_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  meal_id UUID NOT NULL REFERENCES meals(id) ON DELETE CASCADE,
  food_id UUID NOT NULL REFERENCES foods(id),
  quantity_grams DOUBLE PRECISION NOT NULL,
  calculated_calories DOUBLE PRECISION NOT NULL,
  calculated_protein DOUBLE PRECISION NOT NULL,
  calculated_carbs DOUBLE PRECISION NOT NULL,
  calculated_fat DOUBLE PRECISION NOT NULL,
  calculated_fiber DOUBLE PRECISION NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ──────────────────────────────────────────
-- 5. WEIGHT LOGS TABLE
-- ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS weight_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  weight DOUBLE PRECISION NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- ════════════════════════════════════════════════════
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ════════════════════════════════════════════════════

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE foods ENABLE ROW LEVEL SECURITY;
ALTER TABLE meals ENABLE ROW LEVEL SECURITY;
ALTER TABLE meal_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE weight_logs ENABLE ROW LEVEL SECURITY;

-- PROFILES: Users can read/update own profile; admins can read all
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Admin can view all profiles
CREATE POLICY "Admins can view all profiles"
  ON profiles FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Admin can update all profiles
CREATE POLICY "Admins can update all profiles"
  ON profiles FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- FOODS: Everyone can read; admins can CRUD
CREATE POLICY "Anyone can read foods"
  ON foods FOR SELECT
  USING (true);

CREATE POLICY "Admins can insert foods"
  ON foods FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can update foods"
  ON foods FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

CREATE POLICY "Admins can delete foods"
  ON foods FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- MEALS: Users access own meals only
CREATE POLICY "Users can view own meals"
  ON meals FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own meals"
  ON meals FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own meals"
  ON meals FOR DELETE
  USING (auth.uid() = user_id);

-- MEAL ITEMS: Users access own meal items
CREATE POLICY "Users can view own meal items"
  ON meal_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM meals WHERE meals.id = meal_items.meal_id AND meals.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert own meal items"
  ON meal_items FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM meals WHERE meals.id = meal_items.meal_id AND meals.user_id = auth.uid()
    )
  );

-- WEIGHT LOGS: Users access own logs
CREATE POLICY "Users can view own weight logs"
  ON weight_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own weight logs"
  ON weight_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own weight logs"
  ON weight_logs FOR UPDATE
  USING (auth.uid() = user_id);

-- ════════════════════════════════════════════════════
-- SEED DATA: SRI LANKAN COMMON FOODS (per 100g)
-- ════════════════════════════════════════════════════

INSERT INTO foods (food_name, calories_per_100g, protein_per_100g, carbs_per_100g, fat_per_100g, fiber_per_100g, sugar_per_100g, category) VALUES
-- Rice & Staples
('White Rice (Cooked)', 130, 2.7, 28.2, 0.3, 0.4, 0.1, 'Rice & Staples'),
('Red Rice (Cooked)', 123, 2.9, 25.8, 0.8, 1.8, 0.2, 'Rice & Staples'),
('String Hoppers (Idiyappam)', 120, 2.0, 26.0, 0.5, 0.8, 0.5, 'Rice & Staples'),
('Hoppers (Appa)', 150, 3.5, 22.0, 5.0, 0.5, 1.0, 'Rice & Staples'),
('Egg Hoppers', 180, 7.0, 22.0, 7.0, 0.5, 1.0, 'Rice & Staples'),
('Roti (Coconut Roti)', 280, 5.0, 35.0, 13.0, 3.5, 2.0, 'Rice & Staples'),
('Pittu (Red Rice)', 200, 4.5, 32.0, 7.0, 2.5, 1.0, 'Rice & Staples'),
('Kiribath (Milk Rice)', 170, 4.0, 25.0, 6.0, 0.3, 1.5, 'Rice & Staples'),
('Kottu Roti', 220, 8.0, 28.0, 9.0, 2.0, 2.0, 'Rice & Staples'),
('Paratha', 300, 5.5, 38.0, 14.0, 1.5, 1.5, 'Rice & Staples'),

-- Curries
('Chicken Curry', 165, 18.0, 4.0, 9.0, 1.0, 1.5, 'Curries'),
('Fish Curry (Tuna)', 145, 20.0, 3.0, 6.0, 0.8, 1.0, 'Curries'),
('Dhal Curry (Parippu)', 120, 7.5, 16.0, 3.5, 4.0, 1.5, 'Curries'),
('Pol Sambol', 190, 3.0, 6.0, 17.0, 5.0, 3.0, 'Curries'),
('Egg Curry', 155, 10.0, 4.0, 11.0, 0.8, 1.5, 'Curries'),
('Beef Curry', 180, 20.0, 3.5, 10.0, 0.5, 1.0, 'Curries'),
('Prawn Curry', 130, 16.0, 4.0, 6.0, 0.5, 1.0, 'Curries'),
('Cuttlefish Curry (Dhallo)', 110, 15.0, 5.0, 3.5, 0.5, 1.0, 'Curries'),
('Jackfruit Curry (Polos)', 95, 1.5, 18.0, 2.5, 3.0, 5.0, 'Curries'),
('Ash Plantain Curry', 90, 1.2, 20.0, 1.5, 2.5, 4.0, 'Curries'),

-- Vegetables
('Gotukola Sambol', 45, 3.0, 5.0, 1.5, 2.5, 1.0, 'Vegetables'),
('Kankun (Water Spinach)', 20, 2.5, 3.0, 0.3, 2.0, 0.5, 'Vegetables'),
('Beetroot Curry', 70, 2.0, 12.0, 2.0, 2.5, 6.0, 'Vegetables'),
('Brinjal Moju', 120, 1.5, 10.0, 8.5, 2.5, 5.0, 'Vegetables'),
('Leeks Stir Fry', 55, 1.5, 8.0, 2.0, 1.8, 2.5, 'Vegetables'),
('Murunga (Drumstick) Curry', 45, 2.5, 7.0, 0.5, 3.0, 1.2, 'Vegetables'),
('Bandakka (Okra) Curry', 65, 2.0, 8.0, 3.0, 3.2, 1.5, 'Vegetables'),
('Wambatu Moju (Eggplant)', 115, 1.5, 10.0, 8.0, 2.5, 4.0, 'Vegetables'),
('Cucumber Salad', 15, 0.7, 3.0, 0.1, 0.5, 1.5, 'Vegetables'),
('Tomato Salad', 20, 1.0, 4.0, 0.2, 1.0, 2.5, 'Vegetables'),

-- Protein Sources
('Boiled Egg', 155, 13.0, 1.1, 11.0, 0, 1.1, 'Protein'),
('Fried Egg', 196, 14.0, 0.6, 15.0, 0, 0.6, 'Protein'),
('Canned Tuna', 130, 26.0, 0, 2.5, 0, 0, 'Protein'),
('Dried Fish (Karawala)', 290, 50.0, 0, 9.0, 0, 0, 'Protein'),
('Soya Meat (Cooked)', 130, 14.0, 10.0, 4.0, 3.0, 1.5, 'Protein'),

-- Coconut Products
('Coconut Milk (Thick)', 230, 2.3, 5.5, 23.0, 2.2, 3.3, 'Coconut'),
('Scraped Coconut', 354, 3.3, 15.2, 33.5, 9.0, 6.2, 'Coconut'),
('Coconut Oil', 884, 0, 0, 100.0, 0, 0, 'Coconut'),
('Coconut Sambol', 210, 3.0, 8.0, 19.0, 5.0, 4.0, 'Coconut'),

-- Snacks & Sweets
('Watalappan', 220, 5.0, 28.0, 10.0, 0.5, 22.0, 'Snacks & Sweets'),
('Kavum', 380, 3.5, 48.0, 19.0, 1.0, 18.0, 'Snacks & Sweets'),
('Kokis', 400, 5.0, 42.0, 24.0, 0.5, 4.0, 'Snacks & Sweets'),
('Banana (Ambul)', 90, 1.1, 23.0, 0.3, 2.6, 12.0, 'Snacks & Sweets'),
('Wood Apple Juice', 70, 0.5, 16.0, 0.5, 2.0, 12.0, 'Snacks & Sweets'),
('King Coconut Water', 20, 0.2, 5.0, 0.1, 0, 4.5, 'Snacks & Sweets'),
('Plain Tea (No sugar)', 2, 0.1, 0.3, 0, 0, 0, 'Beverages'),
('Tea with Milk & Sugar', 45, 1.0, 8.0, 1.2, 0, 7.0, 'Beverages'),

-- Additional Common Foods
('White Bread', 265, 9.0, 49.0, 3.2, 2.7, 5.0, 'Rice & Staples'),
('Dosa', 120, 3.0, 18.0, 3.5, 0.5, 0.5, 'Rice & Staples'),
('Sambar', 65, 3.5, 8.0, 2.0, 2.5, 2.0, 'Curries'),
('Mango (Ripe)', 60, 0.8, 15.0, 0.4, 1.6, 13.7, 'Snacks & Sweets');
