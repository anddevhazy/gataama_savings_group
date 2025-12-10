-- Location: supabase/migrations/20251128105611_gataama_groups_and_messaging.sql
-- Schema Analysis: Existing user_profiles table with user authentication
-- Integration Type: Addition - New group management and messaging functionality
-- Dependencies: user_profiles table (existing)

-- =============================================
-- 1. TYPES AND ENUMS
-- =============================================

DO $$ BEGIN
    CREATE TYPE public.group_type AS ENUM ('savings', 'investment', 'merry_go_round');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.group_status AS ENUM ('active', 'inactive', 'completed');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.contribution_frequency AS ENUM ('daily', 'weekly', 'biweekly', 'monthly');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.meeting_frequency AS ENUM ('weekly', 'biweekly', 'monthly', 'quarterly');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.member_role AS ENUM ('admin', 'treasurer', 'secretary', 'member');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.member_status AS ENUM ('active', 'inactive', 'suspended', 'left');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.message_type AS ENUM ('text', 'image', 'payment_receipt', 'meeting_reminder', 'system');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.transaction_type AS ENUM ('contribution', 'payout', 'penalty', 'interest', 'withdrawal');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.transaction_status AS ENUM ('pending', 'completed', 'failed', 'cancelled');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- =============================================
-- 2. CORE TABLES
-- =============================================

-- Savings Groups Table
CREATE TABLE public.savings_groups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    group_type public.group_type NOT NULL DEFAULT 'savings'::public.group_type,
    status public.group_status NOT NULL DEFAULT 'active'::public.group_status,
    created_by UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    contribution_amount DECIMAL(12,2) NOT NULL,
    contribution_frequency public.contribution_frequency NOT NULL DEFAULT 'monthly'::public.contribution_frequency,
    meeting_frequency public.meeting_frequency NOT NULL DEFAULT 'monthly'::public.meeting_frequency,
    meeting_day TEXT,
    meeting_time TIME,
    meeting_location TEXT,
    total_members INTEGER DEFAULT 0,
    total_savings DECIMAL(15,2) DEFAULT 0,
    target_amount DECIMAL(15,2),
    start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    end_date DATE,
    rules TEXT,
    avatar_url TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Group Members Table
CREATE TABLE public.group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    role public.member_role NOT NULL DEFAULT 'member'::public.member_role,
    status public.member_status NOT NULL DEFAULT 'active'::public.member_status,
    joined_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    total_contributions DECIMAL(15,2) DEFAULT 0,
    pending_contributions DECIMAL(12,2) DEFAULT 0,
    penalties DECIMAL(12,2) DEFAULT 0,
    payouts_received DECIMAL(15,2) DEFAULT 0,
    last_contribution_date DATE,
    contribution_rank INTEGER,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(group_id, user_id)
);

-- Group Messages Table
CREATE TABLE public.group_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    message_type public.message_type NOT NULL DEFAULT 'text'::public.message_type,
    content TEXT,
    attachment_url TEXT,
    attachment_type TEXT,
    is_pinned BOOLEAN DEFAULT false,
    is_edited BOOLEAN DEFAULT false,
    reply_to_id UUID REFERENCES public.group_messages(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Transactions Table
CREATE TABLE public.transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    transaction_type public.transaction_type NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status public.transaction_status NOT NULL DEFAULT 'pending'::public.transaction_status,
    payment_method TEXT,
    reference_number TEXT UNIQUE,
    receipt_url TEXT,
    description TEXT,
    processed_by UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    transaction_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    processed_at TIMESTAMPTZ,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Meetings Table
CREATE TABLE public.meetings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    meeting_date TIMESTAMPTZ NOT NULL,
    location TEXT,
    agenda TEXT,
    minutes TEXT,
    created_by UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    attendance_count INTEGER DEFAULT 0,
    is_cancelled BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Meeting Attendance Table
CREATE TABLE public.meeting_attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meeting_id UUID REFERENCES public.meetings(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    attended BOOLEAN DEFAULT false,
    check_in_time TIMESTAMPTZ,
    UNIQUE(meeting_id, user_id)
);

-- =============================================
-- 3. INDEXES
-- =============================================

CREATE INDEX idx_savings_groups_created_by ON public.savings_groups(created_by);
CREATE INDEX idx_savings_groups_status ON public.savings_groups(status);
CREATE INDEX idx_savings_groups_created_at ON public.savings_groups(created_at);

CREATE INDEX idx_group_members_group_id ON public.group_members(group_id);
CREATE INDEX idx_group_members_user_id ON public.group_members(user_id);
CREATE INDEX idx_group_members_status ON public.group_members(status);

CREATE INDEX idx_group_messages_group_id ON public.group_messages(group_id);
CREATE INDEX idx_group_messages_sender_id ON public.group_messages(sender_id);
CREATE INDEX idx_group_messages_created_at ON public.group_messages(created_at);

CREATE INDEX idx_transactions_group_id ON public.transactions(group_id);
CREATE INDEX idx_transactions_user_id ON public.transactions(user_id);
CREATE INDEX idx_transactions_status ON public.transactions(status);
CREATE INDEX idx_transactions_date ON public.transactions(transaction_date);

CREATE INDEX idx_meetings_group_id ON public.meetings(group_id);
CREATE INDEX idx_meetings_date ON public.meetings(meeting_date);

-- =============================================
-- 4. FUNCTIONS
-- =============================================

-- Update group statistics
CREATE OR REPLACE FUNCTION public.update_group_statistics()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    UPDATE public.savings_groups
    SET 
        total_members = (
            SELECT COUNT(*) FROM public.group_members 
            WHERE group_id = NEW.group_id AND status = 'active'
        ),
        total_savings = (
            SELECT COALESCE(SUM(total_contributions), 0) 
            FROM public.group_members 
            WHERE group_id = NEW.group_id AND status = 'active'
        ),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.group_id;
    RETURN NEW;
END;
$$;

-- Update member contribution statistics
CREATE OR REPLACE FUNCTION public.update_member_contributions()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    IF NEW.status = 'completed' AND NEW.transaction_type = 'contribution' THEN
        UPDATE public.group_members
        SET 
            total_contributions = total_contributions + NEW.amount,
            pending_contributions = GREATEST(pending_contributions - NEW.amount, 0),
            last_contribution_date = NEW.transaction_date::DATE,
            updated_at = CURRENT_TIMESTAMP
        WHERE group_id = NEW.group_id AND user_id = NEW.user_id;
    END IF;
    RETURN NEW;
END;
$$;

-- =============================================
-- 5. ROW LEVEL SECURITY
-- =============================================

ALTER TABLE public.savings_groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meetings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meeting_attendance ENABLE ROW LEVEL SECURITY;

-- Savings Groups Policies
CREATE POLICY "users_view_groups_they_are_members_of"
ON public.savings_groups
FOR SELECT
TO authenticated
USING (
    id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

CREATE POLICY "group_admins_can_update_groups"
ON public.savings_groups
FOR UPDATE
TO authenticated
USING (
    id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND role = 'admin' AND status = 'active'
    )
);

-- Group Members Policies
CREATE POLICY "users_view_members_of_their_groups"
ON public.group_members
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

CREATE POLICY "users_manage_own_membership"
ON public.group_members
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Group Messages Policies
CREATE POLICY "members_view_group_messages"
ON public.group_messages
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

CREATE POLICY "members_send_messages"
ON public.group_messages
FOR INSERT
TO authenticated
WITH CHECK (
    sender_id = auth.uid() AND
    group_id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

CREATE POLICY "users_update_own_messages"
ON public.group_messages
FOR UPDATE
TO authenticated
USING (sender_id = auth.uid())
WITH CHECK (sender_id = auth.uid());

-- Transactions Policies
CREATE POLICY "members_view_group_transactions"
ON public.transactions
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

CREATE POLICY "users_view_own_transactions"
ON public.transactions
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

-- Meetings Policies
CREATE POLICY "members_view_group_meetings"
ON public.meetings
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members 
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

-- Meeting Attendance Policies
CREATE POLICY "members_view_meeting_attendance"
ON public.meeting_attendance
FOR SELECT
TO authenticated
USING (
    meeting_id IN (
        SELECT m.id FROM public.meetings m
        JOIN public.group_members gm ON m.group_id = gm.group_id
        WHERE gm.user_id = auth.uid() AND gm.status = 'active'
    )
);

CREATE POLICY "users_manage_own_attendance"
ON public.meeting_attendance
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- =============================================
-- 6. TRIGGERS
-- =============================================

CREATE TRIGGER update_savings_groups_updated_at
    BEFORE UPDATE ON public.savings_groups
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_group_members_updated_at
    BEFORE UPDATE ON public.group_members
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_group_statistics_on_member_change
    AFTER INSERT OR UPDATE OR DELETE ON public.group_members
    FOR EACH ROW
    EXECUTE FUNCTION public.update_group_statistics();

CREATE TRIGGER update_member_contributions_on_transaction
    AFTER INSERT OR UPDATE ON public.transactions
    FOR EACH ROW
    EXECUTE FUNCTION public.update_member_contributions();

-- =============================================
-- 7. MOCK DATA
-- =============================================

DO $$
DECLARE
    admin_id UUID;
    user1_id UUID;
    user2_id UUID;
    new_user_auth_id UUID;
    group1_id UUID := gen_random_uuid();
    group2_id UUID := gen_random_uuid();
    message1_id UUID := gen_random_uuid();
    meeting1_id UUID := gen_random_uuid();
BEGIN
    -- Get existing users
    SELECT id INTO admin_id FROM public.user_profiles WHERE email = 'admin@savingsgroups.com' LIMIT 1;
    SELECT id INTO user1_id FROM public.user_profiles WHERE email = 'john@savingsgroups.com' LIMIT 1;
    
    -- Check if user exists before creating
    SELECT id INTO user2_id FROM public.user_profiles WHERE email = 'sarah@savingsgroups.com' LIMIT 1;
    
    -- NOTE: Mock user creation commented out due to pgcrypto compatibility issues
    -- Create users manually via Supabase Dashboard or use existing users
    /*
    -- Only create user if doesn't exist
    IF user2_id IS NULL THEN
        -- Generate UUID for auth user
        new_user_auth_id := gen_random_uuid();
        
        -- Create auth user
        INSERT INTO auth.users (
            id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
            created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
            is_sso_user, confirmation_token, recovery_token
        )
        VALUES (
            new_user_auth_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
            'sarah@savingsgroups.com', crypt('password123', gen_salt('bf', 10)), now(),
            now(), now(),
            '{"full_name": "Sarah Johnson"}'::jsonb,
            '{"provider": "email", "providers": ["email"]}'::jsonb,
            false, '', ''
        );
        
        -- Create user profile (trigger will handle this, but adding explicitly for safety)
        INSERT INTO public.user_profiles (id, email, full_name, phone_number, role, account_status)
        VALUES (new_user_auth_id, 'sarah@savingsgroups.com', 'Sarah Johnson', '+1234567892', 'member', 'active')
        ON CONFLICT (id) DO NOTHING;
        
        user2_id := new_user_auth_id;
    END IF;
    */
    
    -- Skip mock data if required users don't exist
    IF admin_id IS NULL OR user1_id IS NULL THEN
        RAISE NOTICE 'Skipping mock data creation - required users not found. Create users via Supabase Dashboard first.';
        RETURN;
    END IF;
    
    -- Create savings groups
    INSERT INTO public.savings_groups (id, name, description, group_type, status, created_by, contribution_amount, contribution_frequency, meeting_frequency, meeting_day, meeting_time, target_amount, start_date, avatar_url)
    VALUES
        (group1_id, 'Umoja Savings Group', 'Monthly savings group for community development', 'savings', 'active', admin_id, 5000.00, 'monthly', 'monthly', 'Friday', '18:00:00', 500000.00, '2025-01-01', 'https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?w=400'),
        (group2_id, 'Investment Club Pro', 'Professional investment group focusing on real estate', 'investment', 'active', user1_id, 10000.00, 'monthly', 'biweekly', 'Tuesday', '19:00:00', 1000000.00, '2025-02-01', 'https://images.unsplash.com/photo-1560472355-536de3962603?w=400');
    
    -- Create group members
    INSERT INTO public.group_members (group_id, user_id, role, status, total_contributions, last_contribution_date)
    VALUES
        (group1_id, admin_id, 'admin', 'active', 15000.00, CURRENT_DATE - INTERVAL '5 days'),
        (group1_id, user1_id, 'treasurer', 'active', 10000.00, CURRENT_DATE - INTERVAL '10 days'),
        (group1_id, user2_id, 'member', 'active', 5000.00, CURRENT_DATE - INTERVAL '15 days'),
        (group2_id, user1_id, 'admin', 'active', 30000.00, CURRENT_DATE - INTERVAL '7 days'),
        (group2_id, admin_id, 'secretary', 'active', 20000.00, CURRENT_DATE - INTERVAL '12 days');
    
    -- Create group messages
    INSERT INTO public.group_messages (id, group_id, sender_id, message_type, content, created_at)
    VALUES
        (message1_id, group1_id, admin_id, 'text', 'Welcome everyone to Umoja Savings Group! Let us work together towards our financial goals.', CURRENT_TIMESTAMP - INTERVAL '2 days'),
        (gen_random_uuid(), group1_id, user1_id, 'text', 'Thank you admin! I am excited to be part of this group.', CURRENT_TIMESTAMP - INTERVAL '1 day 23 hours'),
        (gen_random_uuid(), group1_id, user2_id, 'text', 'When is our next meeting?', CURRENT_TIMESTAMP - INTERVAL '1 day 20 hours'),
        (gen_random_uuid(), group1_id, admin_id, 'meeting_reminder', 'Reminder: Meeting this Friday at 6:00 PM at the community center', CURRENT_TIMESTAMP - INTERVAL '1 day 18 hours'),
        (gen_random_uuid(), group2_id, user1_id, 'text', 'Our investment strategy is showing great results!', CURRENT_TIMESTAMP - INTERVAL '6 hours'),
        (gen_random_uuid(), group2_id, admin_id, 'text', 'Agreed! Let us discuss the next property opportunity at the meeting.', CURRENT_TIMESTAMP - INTERVAL '5 hours');
    
    -- Create transactions
    INSERT INTO public.transactions (group_id, user_id, transaction_type, amount, status, payment_method, reference_number, transaction_date)
    VALUES
        (group1_id, admin_id, 'contribution', 5000.00, 'completed', 'M-Pesa', 'TXN202511280001', CURRENT_TIMESTAMP - INTERVAL '5 days'),
        (group1_id, user1_id, 'contribution', 5000.00, 'completed', 'Bank Transfer', 'TXN202511280002', CURRENT_TIMESTAMP - INTERVAL '10 days'),
        (group1_id, user2_id, 'contribution', 5000.00, 'completed', 'M-Pesa', 'TXN202511280003', CURRENT_TIMESTAMP - INTERVAL '15 days'),
        (group2_id, user1_id, 'contribution', 10000.00, 'completed', 'Bank Transfer', 'TXN202511280004', CURRENT_TIMESTAMP - INTERVAL '7 days'),
        (group2_id, admin_id, 'contribution', 10000.00, 'completed', 'M-Pesa', 'TXN202511280005', CURRENT_TIMESTAMP - INTERVAL '12 days');
    
    -- Create meetings
    INSERT INTO public.meetings (id, group_id, title, description, meeting_date, location, agenda, created_by)
    VALUES
        (meeting1_id, group1_id, 'Monthly Review Meeting', 'Review contributions and discuss upcoming projects', CURRENT_TIMESTAMP + INTERVAL '2 days', 'Community Center', 'Review finances, Discuss new projects, Plan next cycle', admin_id),
        (gen_random_uuid(), group2_id, 'Investment Strategy Meeting', 'Discuss new real estate opportunities', CURRENT_TIMESTAMP + INTERVAL '5 days', 'Office Building Conference Room', 'Review portfolio, Analyze new properties, Vote on investments', user1_id);
    
    -- Create meeting attendance records
    INSERT INTO public.meeting_attendance (meeting_id, user_id, attended)
    VALUES
        (meeting1_id, admin_id, false),
        (meeting1_id, user1_id, false),
        (meeting1_id, user2_id, false);
END $$;