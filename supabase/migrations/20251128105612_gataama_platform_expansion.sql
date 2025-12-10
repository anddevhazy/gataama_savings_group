-- Location: supabase/migrations/20251128105611_gataama_platform_expansion.sql
-- Schema Analysis: Existing user_profiles table with user_role enum
-- Integration Type: New module addition
-- Dependencies: Existing user_profiles, user_role enum

-- 1. Extend existing enums and create new types
DO $$ BEGIN
    CREATE TYPE public.group_status AS ENUM ('active', 'completed', 'paused', 'cancelled');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.payment_status AS ENUM ('pending', 'completed', 'failed', 'refunded');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.contribution_frequency AS ENUM ('daily', 'weekly', 'monthly');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.report_type AS ENUM ('financial', 'member_activity', 'group_performance');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.message_type AS ENUM ('text', 'image', 'document', 'system');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Add super_admin role to existing user_role enum
DO $$ BEGIN
    ALTER TYPE public.user_role ADD VALUE IF NOT EXISTS 'super_admin';
EXCEPTION
    WHEN others THEN null;
END $$;

-- 2. Create groups table (core table for savings groups)
CREATE TABLE IF NOT EXISTS public.groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    admin_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    target_amount DECIMAL(12,2),
    contribution_amount DECIMAL(12,2) NOT NULL,
    contribution_frequency public.contribution_frequency DEFAULT 'monthly'::public.contribution_frequency,
    status public.group_status DEFAULT 'active'::public.group_status,
    member_count INTEGER DEFAULT 1,
    next_meeting_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Create group_members table (junction table for group membership)
CREATE TABLE IF NOT EXISTS public.group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE NOT NULL,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    joined_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    total_contributed DECIMAL(12,2) DEFAULT 0,
    is_admin BOOLEAN DEFAULT false,
    UNIQUE(group_id, user_id)
);

-- 4. Create group_chat table
CREATE TABLE IF NOT EXISTS public.group_chat (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE NOT NULL,
    sender_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    message_type public.message_type DEFAULT 'text'::public.message_type,
    content TEXT NOT NULL,
    attachment_url TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    read_by JSONB DEFAULT '[]'::jsonb
);

-- 5. Create financial_reports table
CREATE TABLE IF NOT EXISTS public.financial_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE NOT NULL,
    report_type public.report_type DEFAULT 'financial'::public.report_type,
    generated_by UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    report_data JSONB NOT NULL,
    period_start TIMESTAMPTZ NOT NULL,
    period_end TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Create contributions table
CREATE TABLE IF NOT EXISTS public.contributions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.groups(id) ON DELETE CASCADE NOT NULL,
    member_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    payment_status public.payment_status DEFAULT 'pending'::public.payment_status,
    contribution_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    payment_method TEXT,
    transaction_id TEXT
);

-- 7. Create onboarding_progress table
CREATE TABLE IF NOT EXISTS public.onboarding_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE UNIQUE NOT NULL,
    completed_steps JSONB DEFAULT '[]'::jsonb,
    current_step INTEGER DEFAULT 0,
    completed BOOLEAN DEFAULT false,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 8. Create Essential Indexes
CREATE INDEX IF NOT EXISTS idx_groups_admin_id ON public.groups(admin_id);
CREATE INDEX IF NOT EXISTS idx_groups_status ON public.groups(status);
CREATE INDEX IF NOT EXISTS idx_group_members_group_id ON public.group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_group_members_user_id ON public.group_members(user_id);
CREATE INDEX IF NOT EXISTS idx_group_chat_group_id ON public.group_chat(group_id);
CREATE INDEX IF NOT EXISTS idx_group_chat_created_at ON public.group_chat(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_financial_reports_group_id ON public.financial_reports(group_id);
CREATE INDEX IF NOT EXISTS idx_contributions_group_id ON public.contributions(group_id);
CREATE INDEX IF NOT EXISTS idx_contributions_member_id ON public.contributions(member_id);

-- 9. Enable RLS
ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_chat ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.financial_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contributions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.onboarding_progress ENABLE ROW LEVEL SECURITY;

-- 10. Create Functions (MUST BE BEFORE RLS POLICIES)

-- Function to check if user is super admin (queries auth.users metadata)
CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM auth.users au
    WHERE au.id = auth.uid() 
    AND (au.raw_user_meta_data->>'role' = 'super_admin' 
         OR au.raw_app_meta_data->>'role' = 'super_admin')
)
$$;

-- Function to check if user is group admin
CREATE OR REPLACE FUNCTION public.is_group_admin(group_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.groups g
    WHERE g.id = group_uuid AND g.admin_id = auth.uid()
)
$$;

-- Function to check if user is group member
CREATE OR REPLACE FUNCTION public.is_group_member(group_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.group_members gm
    WHERE gm.group_id = group_uuid AND gm.user_id = auth.uid()
)
$$;

-- 11. Create RLS Policies

-- Groups policies
CREATE POLICY "users_view_own_groups"
ON public.groups
FOR SELECT
TO authenticated
USING (
    admin_id = auth.uid() OR 
    EXISTS (
        SELECT 1 FROM public.group_members gm
        WHERE gm.group_id = id AND gm.user_id = auth.uid()
    )
);

CREATE POLICY "users_create_groups"
ON public.groups
FOR INSERT
TO authenticated
WITH CHECK (admin_id = auth.uid());

CREATE POLICY "admins_manage_groups"
ON public.groups
FOR UPDATE
TO authenticated
USING (admin_id = auth.uid())
WITH CHECK (admin_id = auth.uid());

CREATE POLICY "super_admins_full_access_groups"
ON public.groups
FOR ALL
TO authenticated
USING (public.is_super_admin())
WITH CHECK (public.is_super_admin());

-- Group members policies
CREATE POLICY "members_view_group_members"
ON public.group_members
FOR SELECT
TO authenticated
USING (public.is_group_member(group_id));

CREATE POLICY "admins_manage_group_members"
ON public.group_members
FOR ALL
TO authenticated
USING (public.is_group_admin(group_id))
WITH CHECK (public.is_group_admin(group_id));

-- Group chat policies
CREATE POLICY "members_view_group_chat"
ON public.group_chat
FOR SELECT
TO authenticated
USING (public.is_group_member(group_id));

CREATE POLICY "members_send_messages"
ON public.group_chat
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_group_member(group_id) AND 
    sender_id = auth.uid()
);

-- Financial reports policies
CREATE POLICY "members_view_financial_reports"
ON public.financial_reports
FOR SELECT
TO authenticated
USING (public.is_group_member(group_id));

CREATE POLICY "admins_manage_reports"
ON public.financial_reports
FOR ALL
TO authenticated
USING (public.is_group_admin(group_id))
WITH CHECK (
    public.is_group_admin(group_id) AND 
    generated_by = auth.uid()
);

-- Contributions policies
CREATE POLICY "members_view_contributions"
ON public.contributions
FOR SELECT
TO authenticated
USING (
    public.is_group_member(group_id) OR 
    member_id = auth.uid()
);

CREATE POLICY "members_create_contributions"
ON public.contributions
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_group_member(group_id) AND 
    member_id = auth.uid()
);

-- Onboarding progress policies
CREATE POLICY "users_manage_own_onboarding"
ON public.onboarding_progress
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- 12. Create Triggers
CREATE TRIGGER update_groups_updated_at
    BEFORE UPDATE ON public.groups
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_onboarding_progress_updated_at
    BEFORE UPDATE ON public.onboarding_progress
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

-- 13. Mock Data for Development
DO $$
DECLARE
    existing_admin_id UUID;
    existing_member_id UUID;
    group1_id UUID := gen_random_uuid();
    group2_id UUID := gen_random_uuid();
BEGIN
    -- Get existing user IDs from user_profiles
    SELECT id INTO existing_admin_id FROM public.user_profiles WHERE role = 'admin' LIMIT 1;
    SELECT id INTO existing_member_id FROM public.user_profiles WHERE role = 'member' LIMIT 1;

    -- Create sample groups
    IF existing_admin_id IS NOT NULL THEN
        INSERT INTO public.groups (id, name, description, admin_id, target_amount, contribution_amount, contribution_frequency, member_count, next_meeting_date)
        VALUES
            (group1_id, 'Women Empowerment Savings', 'Monthly savings group for women entrepreneurs', existing_admin_id, 50000.00, 2000.00, 'monthly', 10, CURRENT_TIMESTAMP + INTERVAL '7 days'),
            (group2_id, 'Youth Business Circle', 'Supporting young entrepreneurs in starting businesses', existing_admin_id, 100000.00, 5000.00, 'monthly', 15, CURRENT_TIMESTAMP + INTERVAL '14 days');

        -- Add group members
        IF existing_member_id IS NOT NULL THEN
            INSERT INTO public.group_members (group_id, user_id, is_admin, total_contributed)
            VALUES
                (group1_id, existing_admin_id, true, 6000.00),
                (group1_id, existing_member_id, false, 4000.00),
                (group2_id, existing_admin_id, true, 15000.00),
                (group2_id, existing_member_id, false, 10000.00);

            -- Add sample chat messages
            INSERT INTO public.group_chat (group_id, sender_id, message_type, content)
            VALUES
                (group1_id, existing_admin_id, 'text', 'Welcome to our savings group! Let us achieve our financial goals together.'),
                (group1_id, existing_member_id, 'text', 'Thank you! Excited to be part of this group.'),
                (group2_id, existing_admin_id, 'system', 'Group meeting scheduled for next Friday at 3 PM.'),
                (group2_id, existing_member_id, 'text', 'Looking forward to the meeting!');

            -- Add sample contributions
            INSERT INTO public.contributions (group_id, member_id, amount, payment_status, payment_method)
            VALUES
                (group1_id, existing_admin_id, 2000.00, 'completed', 'Mobile Money'),
                (group1_id, existing_member_id, 2000.00, 'completed', 'Bank Transfer'),
                (group2_id, existing_admin_id, 5000.00, 'completed', 'Mobile Money'),
                (group2_id, existing_member_id, 5000.00, 'pending', 'Cash');

            -- Add sample financial report
            INSERT INTO public.financial_reports (group_id, report_type, generated_by, report_data, period_start, period_end)
            VALUES
                (group1_id, 'financial', existing_admin_id, 
                '{"total_contributions": 20000, "total_members": 10, "average_contribution": 2000, "pending_payments": 2}'::jsonb,
                CURRENT_TIMESTAMP - INTERVAL '30 days', CURRENT_TIMESTAMP);

            -- Initialize onboarding progress
            INSERT INTO public.onboarding_progress (user_id, completed_steps, current_step, completed)
            VALUES
                (existing_member_id, '[]'::jsonb, 0, false);
        END IF;
    END IF;
END $$;