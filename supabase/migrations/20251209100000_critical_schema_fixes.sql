-- Location: supabase/migrations/20251209100000_critical_schema_fixes.sql
-- Purpose: Fix critical issues identified in schema analysis
-- Issues Addressed:
--   1. Missing currency support in transactions
--   2. Weak transaction reference integrity (auto-generation)
--   3. Missing notification system
--   4. Missing composite indexes for performance

-- =============================================
-- 1. ADD CURRENCY SUPPORT TO TRANSACTIONS
-- =============================================

-- Add currency column to existing transactions table
ALTER TABLE public.transactions
ADD COLUMN IF NOT EXISTS currency TEXT DEFAULT 'UGX' NOT NULL;

-- Add index for currency queries
CREATE INDEX IF NOT EXISTS idx_transactions_currency 
ON public.transactions(currency);

-- Add composite index for common queries
CREATE INDEX IF NOT EXISTS idx_transactions_group_user 
ON public.transactions(group_id, user_id, status);

COMMENT ON COLUMN public.transactions.currency 
IS 'Transaction currency - defaults to UGX, enables multi-currency support';

-- =============================================
-- 2. AUTO-GENERATE TRANSACTION REFERENCES
-- =============================================

-- Create sequence for transaction reference numbers
CREATE SEQUENCE IF NOT EXISTS transaction_ref_sequence 
START WITH 1 INCREMENT BY 1;

-- Function to auto-generate transaction references
CREATE OR REPLACE FUNCTION public.generate_transaction_reference()
RETURNS TRIGGER AS $$
BEGIN
    -- Only generate if reference_number is null
    IF NEW.reference_number IS NULL THEN
        NEW.reference_number := 'TXN' || 
            TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDD') || 
            LPAD(NEXTVAL('transaction_ref_sequence')::TEXT, 6, '0');
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS auto_generate_transaction_reference ON public.transactions;

-- Create trigger for auto-generation
CREATE TRIGGER auto_generate_transaction_reference
    BEFORE INSERT ON public.transactions
    FOR EACH ROW
    EXECUTE FUNCTION public.generate_transaction_reference();

COMMENT ON FUNCTION public.generate_transaction_reference() 
IS 'Auto-generates unique transaction reference: TXN + YYYYMMDD + 6-digit sequence';

-- =============================================
-- 3. CREATE NOTIFICATION SYSTEM
-- =============================================

-- Create notification type enum
DO $$ BEGIN
    CREATE TYPE public.notification_type AS ENUM (
        'payment_reminder', 
        'meeting_reminder', 
        'contribution_received',
        'loan_approved',
        'membership_approved',
        'system_alert',
        'payout_scheduled',
        'new_member',
        'goal_achieved'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create notification status enum
DO $$ BEGIN
    CREATE TYPE public.notification_status AS ENUM (
        'unread', 
        'read', 
        'archived'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create notifications table
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    group_id UUID REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    
    -- Notification Details
    type public.notification_type NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    status public.notification_status DEFAULT 'unread'::public.notification_status,
    
    -- Optional Action & Metadata
    action_url TEXT,
    metadata JSONB DEFAULT '{}'::jsonb,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMPTZ,
    
    -- Constraints
    CONSTRAINT valid_read_timestamp CHECK (
        (status = 'read' AND read_at IS NOT NULL) OR 
        (status != 'read' AND read_at IS NULL)
    )
);

-- Indexes for notifications
CREATE INDEX IF NOT EXISTS idx_notifications_user_id 
ON public.notifications(user_id);

CREATE INDEX IF NOT EXISTS idx_notifications_status 
ON public.notifications(status);

CREATE INDEX IF NOT EXISTS idx_notifications_created_at 
ON public.notifications(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_notifications_user_status 
ON public.notifications(user_id, status);

-- RLS for notifications
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Users can only view their own notifications
CREATE POLICY "users_view_own_notifications"
ON public.notifications
FOR SELECT
TO authenticated
USING (user_id = auth.uid());

-- Users can update their own notifications (mark as read/archived)
CREATE POLICY "users_update_own_notifications"
ON public.notifications
FOR UPDATE
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- System can create notifications (for triggers)
CREATE POLICY "system_create_notifications"
ON public.notifications
FOR INSERT
TO authenticated
WITH CHECK (true);

-- Users can delete their own notifications
CREATE POLICY "users_delete_own_notifications"
ON public.notifications
FOR DELETE
TO authenticated
USING (user_id = auth.uid());

COMMENT ON TABLE public.notifications 
IS 'User notifications for payments, meetings, system alerts, etc.';

-- =============================================
-- 4. HELPER FUNCTION TO CREATE NOTIFICATIONS
-- =============================================

CREATE OR REPLACE FUNCTION public.create_notification(
    p_user_id UUID,
    p_group_id UUID,
    p_type public.notification_type,
    p_title TEXT,
    p_message TEXT,
    p_action_url TEXT DEFAULT NULL,
    p_metadata JSONB DEFAULT '{}'::jsonb
)
RETURNS UUID AS $$
DECLARE
    notification_id UUID;
BEGIN
    INSERT INTO public.notifications (
        user_id, 
        group_id, 
        type, 
        title, 
        message, 
        action_url, 
        metadata
    )
    VALUES (
        p_user_id, 
        p_group_id, 
        p_type, 
        p_title, 
        p_message, 
        p_action_url, 
        p_metadata
    )
    RETURNING id INTO notification_id;
    
    RETURN notification_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION public.create_notification 
IS 'Helper function to create notifications programmatically';

-- =============================================
-- 5. AUTO-CREATE NOTIFICATIONS ON EVENTS
-- =============================================

-- Notify members when a contribution is completed
CREATE OR REPLACE FUNCTION public.notify_contribution_received()
RETURNS TRIGGER AS $$
DECLARE
    contributor_name TEXT;
    group_name TEXT;
    group_member RECORD;
BEGIN
    -- Only notify on completed contributions
    IF NEW.status = 'completed'::public.transaction_status 
       AND NEW.transaction_type = 'contribution'::public.transaction_type THEN
        
        -- Get contributor name and group name
        SELECT full_name INTO contributor_name 
        FROM public.user_profiles 
        WHERE id = NEW.user_id;
        
        SELECT name INTO group_name 
        FROM public.savings_groups 
        WHERE id = NEW.group_id;
        
        -- Notify all group members except the contributor
        FOR group_member IN 
            SELECT user_id 
            FROM public.group_members 
            WHERE group_id = NEW.group_id 
              AND user_id != NEW.user_id 
              AND status = 'active'
        LOOP
            PERFORM public.create_notification(
                group_member.user_id,
                NEW.group_id,
                'contribution_received'::public.notification_type,
                'New Contribution Received',
                contributor_name || ' contributed ' || NEW.amount || ' ' || NEW.currency || ' to ' || group_name,
                '/group-details?id=' || NEW.group_id::TEXT,
                jsonb_build_object(
                    'transaction_id', NEW.id,
                    'amount', NEW.amount,
                    'contributor_id', NEW.user_id
                )
            );
        END LOOP;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create trigger for contribution notifications
DROP TRIGGER IF EXISTS notify_on_contribution ON public.transactions;

CREATE TRIGGER notify_on_contribution
    AFTER INSERT OR UPDATE ON public.transactions
    FOR EACH ROW
    EXECUTE FUNCTION public.notify_contribution_received();

-- =============================================
-- 6. UPDATE EXISTING DATA
-- =============================================

-- Update existing transactions to have default currency from their group
DO $$
BEGIN
    UPDATE public.transactions t
    SET currency = COALESCE(
        (SELECT currency FROM public.savings_groups WHERE id = t.group_id),
        'UGX'
    )
    WHERE t.currency IS NULL OR t.currency = '';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Could not update existing transaction currencies: %', SQLERRM;
END $$;

-- =============================================
-- 7. COMMENTS & DOCUMENTATION
-- =============================================

COMMENT ON INDEX idx_transactions_group_user 
IS 'Composite index for queries filtering by group, user, and status';

COMMENT ON INDEX idx_notifications_user_status 
IS 'Composite index for fetching user notifications by status';

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Critical schema fixes applied successfully!';
    RAISE NOTICE '✓ Added currency support to transactions';
    RAISE NOTICE '✓ Implemented auto-generated transaction references';
    RAISE NOTICE '✓ Created notifications system with RLS';
    RAISE NOTICE '✓ Added performance indexes';
    RAISE NOTICE '✓ Created notification helpers and triggers';
END $$;
