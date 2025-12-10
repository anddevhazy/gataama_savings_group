-- Location: supabase/migrations/20251209100100_add_loans_and_payouts.sql
-- Purpose: Add loan tracking and payout scheduling for ROSCA/merry-go-round groups
-- Dependencies: Critical schema fixes migration must run first

-- =============================================
-- 1. LOAN TRACKING SYSTEM
-- =============================================

-- Create loan status enum
DO $$ BEGIN
    CREATE TYPE public.loan_status AS ENUM (
        'pending',
        'approved',
        'rejected',
        'active',
        'paid_off',
        'defaulted'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create group loans table
CREATE TABLE IF NOT EXISTS public.group_loans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID NOT NULL REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    borrower_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    
    -- Loan Details
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    currency TEXT DEFAULT 'UGX' NOT NULL,
    interest_rate DECIMAL(5,2) DEFAULT 0 CHECK (interest_rate >= 0),
    
    -- Status & Dates
    status public.loan_status DEFAULT 'pending'::public.loan_status,
    requested_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    approved_date TIMESTAMPTZ,
    disbursement_date TIMESTAMPTZ,
    due_date DATE,
    
    -- Repayment Tracking
    amount_paid DECIMAL(12,2) DEFAULT 0 CHECK (amount_paid >= 0),
    amount_remaining DECIMAL(12,2),
    interest_accrued DECIMAL(12,2) DEFAULT 0,
    
    -- Approvals & Rejections
    approved_by UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    rejection_reason TEXT,
    
    -- Loan Purpose & Terms
    purpose TEXT NOT NULL,
    terms TEXT,
    collateral TEXT,
    
    -- Repayment Schedule
    repayment_frequency public.contribution_frequency DEFAULT 'monthly',
    number_of_payments INTEGER,
    
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT valid_approval CHECK (
        (status = 'approved' AND approved_by IS NOT NULL AND approved_date IS NOT NULL) OR
        (status != 'approved')
    ),
    CONSTRAINT valid_rejection CHECK (
        (status = 'rejected' AND rejection_reason IS NOT NULL) OR
        (status != 'rejected')
    )
);

-- Indexes for loans
CREATE INDEX IF NOT EXISTS idx_loans_group_id ON public.group_loans(group_id);
CREATE INDEX IF NOT EXISTS idx_loans_borrower_id ON public.group_loans(borrower_id);
CREATE INDEX IF NOT EXISTS idx_loans_status ON public.group_loans(status);
CREATE INDEX IF NOT EXISTS idx_loans_due_date ON public.group_loans(due_date) WHERE status = 'active';

-- RLS for loans
ALTER TABLE public.group_loans ENABLE ROW LEVEL SECURITY;

-- Members can view loans in their groups
CREATE POLICY "members_view_group_loans"
ON public.group_loans
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

-- Members can request loans in their groups
CREATE POLICY "members_request_loans"
ON public.group_loans
FOR INSERT
TO authenticated
WITH CHECK (
    borrower_id = auth.uid() AND
    group_id IN (
        SELECT group_id FROM public.group_members
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

-- Group admins can approve/reject loans
CREATE POLICY "admins_manage_loans"
ON public.group_loans
FOR UPDATE
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members
        WHERE user_id = auth.uid() AND role = 'admin' AND status = 'active'
    )
);

COMMENT ON TABLE public.group_loans 
IS 'Tracks loans requested and approved within savings groups';

-- =============================================
-- 2. PAYOUT SCHEDULING SYSTEM
-- =============================================

-- Create payout status enum
DO $$ BEGIN
    CREATE TYPE public.payout_status AS ENUM (
        'pending',
        'scheduled',
        'completed',
        'skipped',
        'cancelled'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- Create payout schedule table
CREATE TABLE IF NOT EXISTS public.payout_schedule (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    group_id UUID NOT NULL REFERENCES public.savings_groups(id) ON DELETE CASCADE,
    
    -- Recipient Information
    recipient_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    
    -- Payout Details
    scheduled_date DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    currency TEXT DEFAULT 'UGX',
    status public.payout_status DEFAULT 'pending'::public.payout_status,
    
    -- Processing Information
    completed_date TIMESTAMPTZ,
    transaction_id UUID REFERENCES public.transactions(id) ON DELETE SET NULL,
    
    -- Rotation Order (for merry-go-round)
    cycle_number INTEGER NOT NULL CHECK (cycle_number > 0),
    order_in_cycle INTEGER NOT NULL CHECK (order_in_cycle > 0),
    
    -- Additional Info
    notes TEXT,
    skipped_reason TEXT,
    
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT valid_completion CHECK (
        (status = 'completed' AND completed_date IS NOT NULL AND transaction_id IS NOT NULL) OR
        (status != 'completed')
    ),
    CONSTRAINT valid_skip CHECK (
        (status = 'skipped' AND skipped_reason IS NOT NULL) OR
        (status != 'skipped')
    ),
    UNIQUE(group_id, cycle_number, order_in_cycle)
);

-- Indexes for payout schedule
CREATE INDEX IF NOT EXISTS idx_payout_group_id ON public.payout_schedule(group_id);
CREATE INDEX IF NOT EXISTS idx_payout_recipient_id ON public.payout_schedule(recipient_id);
CREATE INDEX IF NOT EXISTS idx_payout_scheduled_date ON public.payout_schedule(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_payout_status ON public.payout_schedule(status);
CREATE INDEX IF NOT EXISTS idx_payout_cycle ON public.payout_schedule(group_id, cycle_number, order_in_cycle);

-- RLS for payout schedule
ALTER TABLE public.payout_schedule ENABLE ROW LEVEL SECURITY;

-- Members can view payout schedule for their groups
CREATE POLICY "members_view_payout_schedule"
ON public.payout_schedule
FOR SELECT
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members
        WHERE user_id = auth.uid() AND status = 'active'
    )
);

-- Group admins can manage payout schedules
CREATE POLICY "admins_manage_payout_schedule"
ON public.payout_schedule
FOR ALL
TO authenticated
USING (
    group_id IN (
        SELECT group_id FROM public.group_members
        WHERE user_id = auth.uid() AND role = 'admin' AND status = 'active'
    )
);

COMMENT ON TABLE public.payout_schedule 
IS 'Manages payout rotation for merry-go-round and ROSCA groups';

-- =============================================
-- 3. LOAN REPAYMENT TRACKING
-- =============================================

CREATE TABLE IF NOT EXISTS public.loan_repayments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    loan_id UUID NOT NULL REFERENCES public.group_loans(id) ON DELETE CASCADE,
    transaction_id UUID NOT NULL REFERENCES public.transactions(id) ON DELETE CASCADE,
    
    -- Repayment Details
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    principal_amount DECIMAL(12,2) NOT NULL,
    interest_amount DECIMAL(12,2) NOT NULL,
    
    payment_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_split CHECK (principal_amount + interest_amount = amount)
);

CREATE INDEX IF NOT EXISTS idx_repayments_loan_id ON public.loan_repayments(loan_id);
CREATE INDEX IF NOT EXISTS idx_repayments_transaction_id ON public.loan_repayments(transaction_id);

COMMENT ON TABLE public.loan_repayments 
IS 'Tracks individual loan repayment transactions';

-- =============================================
-- 4. TRIGGERS & AUTOMATION
-- =============================================

-- Update loan amount_remaining when repayments are made
CREATE OR REPLACE FUNCTION public.update_loan_on_repayment()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE public.group_loans
    SET 
        amount_paid = amount_paid + NEW.principal_amount,
        amount_remaining = amount_remaining - NEW.principal_amount,
        interest_accrued = interest_accrued + NEW.interest_amount,
        status = CASE 
            WHEN (amount_remaining - NEW.principal_amount) <= 0 THEN 'paid_off'::public.loan_status
            ELSE status
        END,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.loan_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER update_loan_on_repayment
    AFTER INSERT ON public.loan_repayments
    FOR EACH ROW
    EXECUTE FUNCTION public.update_loan_on_repayment();

-- Initialize amount_remaining when loan is approved
CREATE OR REPLACE FUNCTION public.initialize_loan_amount()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'approved' AND OLD.status != 'approved' THEN
        NEW.amount_remaining := NEW.amount + (NEW.amount * NEW.interest_rate / 100);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER initialize_loan_amount
    BEFORE UPDATE ON public.group_loans
    FOR EACH ROW
    EXECUTE FUNCTION public.initialize_loan_amount();

-- Send notification when loan is approved
CREATE OR REPLACE FUNCTION public.notify_loan_approved()
RETURNS TRIGGER AS $$
DECLARE
    group_name TEXT;
    approver_name TEXT;
BEGIN
    IF NEW.status = 'approved' AND OLD.status != 'approved' THEN
        SELECT name INTO group_name FROM public.savings_groups WHERE id = NEW.group_id;
        SELECT full_name INTO approver_name FROM public.user_profiles WHERE id = NEW.approved_by;
        
        PERFORM public.create_notification(
            NEW.borrower_id,
            NEW.group_id,
            'loan_approved'::public.notification_type,
            'Loan Approved!',
            'Your loan request for ' || NEW.amount || ' ' || NEW.currency || ' has been approved by ' || approver_name,
            '/group-details?id=' || NEW.group_id::TEXT,
            jsonb_build_object(
                'loan_id', NEW.id,
                'amount', NEW.amount,
                'approved_by', NEW.approved_by
            )
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER notify_loan_approved
    AFTER UPDATE ON public.group_loans
    FOR EACH ROW
    EXECUTE FUNCTION public.notify_loan_approved();

-- Send notification when payout is scheduled
CREATE OR REPLACE FUNCTION public.notify_payout_scheduled()
RETURNS TRIGGER AS $$
DECLARE
    group_name TEXT;
BEGIN
    IF NEW.status = 'scheduled' AND (OLD.status IS NULL OR OLD.status != 'scheduled') THEN
        SELECT name INTO group_name FROM public.savings_groups WHERE id = NEW.group_id;
        
        PERFORM public.create_notification(
            NEW.recipient_id,
            NEW.group_id,
            'payout_scheduled'::public.notification_type,
            'Payout Scheduled',
            'You are scheduled to receive ' || NEW.amount || ' ' || NEW.currency || ' from ' || group_name || ' on ' || TO_CHAR(NEW.scheduled_date, 'Month DD, YYYY'),
            '/group-details?id=' || NEW.group_id::TEXT,
            jsonb_build_object(
                'payout_id', NEW.id,
                'amount', NEW.amount,
                'scheduled_date', NEW.scheduled_date
            )
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER notify_payout_scheduled
    AFTER INSERT OR UPDATE ON public.payout_schedule
    FOR EACH ROW
    EXECUTE FUNCTION public.notify_payout_scheduled();

-- Update timestamp triggers
CREATE TRIGGER update_loans_updated_at
    BEFORE UPDATE ON public.group_loans
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_payout_schedule_updated_at
    BEFORE UPDATE ON public.payout_schedule
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Loans and payouts schema applied successfully!';
    RAISE NOTICE '✓ Created group_loans table with RLS';
    RAISE NOTICE '✓ Created payout_schedule table with RLS';
    RAISE NOTICE '✓ Created loan_repayments tracking';
    RAISE NOTICE '✓ Added automated notifications for loans and payouts';
    RAISE NOTICE '✓ Implemented loan repayment triggers';
END $$;
