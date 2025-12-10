-- Backfill missing profiles for existing auth users
-- This creates profile records for users who signed up before the profiles migration

INSERT INTO public.profiles (user_id, full_name, avatar, created_at, updated_at)
SELECT 
  u.id as user_id,
  COALESCE(u.raw_user_meta_data->>'full_name', split_part(u.email, '@', 1)) as full_name,
  COALESCE(u.raw_user_meta_data->>'avatar_url', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&h=200&fit=crop') as avatar,
  u.created_at,
  NOW() as updated_at
FROM auth.users u
LEFT JOIN public.profiles p ON p.user_id = u.id
WHERE p.user_id IS NULL;
