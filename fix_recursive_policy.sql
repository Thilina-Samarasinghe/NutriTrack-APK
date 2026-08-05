-- ════════════════════════════════════════════════════
-- FIX: INFINITE RECURSION IN RLS POLICIES
-- The previous admin policies caused an infinite loop by querying the 'profiles' table 
-- inside the policy for the 'profiles' table itself.
-- ════════════════════════════════════════════════════

-- 1. Create a secure function to check admin status without triggering RLS
-- SECURITY DEFINER means this function runs with the privileges of the creator (postgres),
-- bypassing the RLS recursion loop on the profiles table.
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 
    FROM public.profiles 
    WHERE id = auth.uid() 
    AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 2. Drop the problematic policies on PROFILES
DROP POLICY IF EXISTS "Admins can view all profiles" ON profiles;
DROP POLICY IF EXISTS "Admins can update all profiles" ON profiles;

-- 3. Re-create Profile policies using the secure function
CREATE POLICY "Admins can view all profiles"
  ON profiles FOR SELECT
  USING (public.is_admin());

CREATE POLICY "Admins can update all profiles"
  ON profiles FOR UPDATE
  USING (public.is_admin());

-- 4. Fix FOODS table policies (Accessing profiles from foods could also trigger the loop)
-- Drop existing policies
DROP POLICY IF EXISTS "Admins can insert foods" ON foods;
DROP POLICY IF EXISTS "Admins can update foods" ON foods;
DROP POLICY IF EXISTS "Admins can delete foods" ON foods;

-- Re-create using the safe function
CREATE POLICY "Admins can insert foods"
  ON foods FOR INSERT
  WITH CHECK (public.is_admin());

CREATE POLICY "Admins can update foods"
  ON foods FOR UPDATE
  USING (public.is_admin());

CREATE POLICY "Admins can delete foods"
  ON foods FOR DELETE
  USING (public.is_admin());
