-- ==========================================
-- 🔧 FIX RECURSIVE RLS POLICY ON GROUP_MEMBERS
-- ==========================================
-- This migration fixes the infinite recursion error in the RLS policy
-- by using a security definer function to break the recursion cycle

-- Drop the problematic recursive policy
DROP POLICY IF EXISTS users_view_members_of_their_groups ON public.group_members;

-- Create a security definer function to check group membership
-- This function runs with elevated privileges and breaks the recursion
CREATE OR REPLACE FUNCTION public.is_group_member(p_group_id uuid, p_user_id uuid)
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.group_members
    WHERE group_id = p_group_id
      AND user_id = p_user_id
      AND status = 'active'::member_status
  );
$$;

-- Create new non-recursive policy using the security definer function
CREATE POLICY users_view_members_of_their_groups
  ON public.group_members
  FOR SELECT
  TO authenticated
  USING (
    public.is_group_member(group_id, auth.uid())
  );

-- Grant execute permission on the function
GRANT EXECUTE ON FUNCTION public.is_group_member(uuid, uuid) TO authenticated;

-- Add comment explaining the fix
COMMENT ON FUNCTION public.is_group_member(uuid, uuid) IS 
  'Security definer function to check group membership without causing RLS recursion';