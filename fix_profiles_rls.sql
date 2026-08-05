-- ════════════════════════════════════════════════════
-- FIX: AUTOMATIC PROFILE CREATION TRIGGER
-- Run this script in your Supabase SQL Editor to fix the RLS error.
-- ════════════════════════════════════════════════════

-- 1. Create the function that will handle new user creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (
    id,
    email,
    username,
    phone,
    age,
    gender,
    height_cm,
    weight_kg,
    goal,
    activity_level,
    target_weight,
    bmi,
    bmr,
    tdee,
    calorie_target,
    protein_target,
    carb_target,
    fat_target,
    fiber_target,
    water_target,
    role,
    status
  )
  VALUES (
    new.id,
    new.email,
    COALESCE(new.raw_user_meta_data->>'username', 'User'),
    new.raw_user_meta_data->>'phone',
    (new.raw_user_meta_data->>'age')::int,
    COALESCE(new.raw_user_meta_data->>'gender', 'male'),
    (new.raw_user_meta_data->>'height_cm')::float,
    (new.raw_user_meta_data->>'weight_kg')::float,
    COALESCE(new.raw_user_meta_data->>'goal', 'maintenance'),
    COALESCE(new.raw_user_meta_data->>'activity_level', 'moderate'),
    (new.raw_user_meta_data->>'target_weight')::float,
    (new.raw_user_meta_data->>'bmi')::float,
    (new.raw_user_meta_data->>'bmr')::float,
    (new.raw_user_meta_data->>'tdee')::float,
    (new.raw_user_meta_data->>'calorie_target')::float,
    (new.raw_user_meta_data->>'protein_target')::float,
    (new.raw_user_meta_data->>'carb_target')::float,
    (new.raw_user_meta_data->>'fat_target')::float,
    (new.raw_user_meta_data->>'fiber_target')::float,
    (new.raw_user_meta_data->>'water_target')::float,
    'user',
    'active'
  );
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Create the trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- 3. (OPTIONAL) Backfill profiles for existing users
-- This fixes users who signed up but have no profile
INSERT INTO public.profiles (
  id,
  email,
  username,
  phone,
  age,
  gender,
  height_cm,
  weight_kg,
  goal,
  activity_level,
  target_weight,
  bmi,
  bmr,
  tdee,
  calorie_target,
  protein_target,
  carb_target,
  fat_target,
  fiber_target,
  water_target,
  role,
  status
)
SELECT 
  id,
  email,
  COALESCE(raw_user_meta_data->>'username', 'User'),
  raw_user_meta_data->>'phone',
  COALESCE((raw_user_meta_data->>'age')::int, 25), -- Default to 25 if missing
  COALESCE(raw_user_meta_data->>'gender', 'male'),
  COALESCE((raw_user_meta_data->>'height_cm')::float, 170), -- Default 170cm
  COALESCE((raw_user_meta_data->>'weight_kg')::float, 70), -- Default 70kg
  COALESCE(raw_user_meta_data->>'goal', 'maintenance'),
  COALESCE(raw_user_meta_data->>'activity_level', 'moderate'),
  (raw_user_meta_data->>'target_weight')::float,
  (raw_user_meta_data->>'bmi')::float,
  (raw_user_meta_data->>'bmr')::float,
  (raw_user_meta_data->>'tdee')::float,
  (raw_user_meta_data->>'calorie_target')::float,
  (raw_user_meta_data->>'protein_target')::float,
  (raw_user_meta_data->>'carb_target')::float,
  (raw_user_meta_data->>'fat_target')::float,
  (raw_user_meta_data->>'fiber_target')::float,
  (raw_user_meta_data->>'water_target')::float,
  'user',
  'active'
FROM auth.users
WHERE id NOT IN (SELECT id FROM public.profiles);
