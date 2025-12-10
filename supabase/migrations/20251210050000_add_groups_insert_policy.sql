-- Add missing INSERT policy for savings_groups table
-- This allows authenticated users to create new groups

-- Add INSERT policy (with duplicate handling)
DO $$ 
BEGIN
  -- Drop the policy if it exists
  DROP POLICY IF EXISTS "users_can_create_groups" ON public.savings_groups;
  
  -- Create the policy
  CREATE POLICY "users_can_create_groups"
  ON public.savings_groups
  FOR INSERT
  TO authenticated
  WITH CHECK (
    -- User must be authenticated
    auth.uid() IS NOT NULL
    -- User creating the group must be the created_by user
    AND created_by = auth.uid()
  );
END $$;

-- Grant INSERT permission to authenticated users
GRANT INSERT ON public.savings_groups TO authenticated;
