-- Location: supabase/migrations/20251209100200_add_loan_repayments_rls.sql
-- Purpose: Add missing RLS policies for loan_repayments table
-- Dependencies: 20251209100100_add_loans_and_payouts.sql

-- =============================================
-- RLS POLICIES FOR LOAN_REPAYMENTS
-- =============================================

-- Enable RLS
ALTER TABLE public.loan_repayments ENABLE ROW LEVEL SECURITY;

-- Borrowers can view their own loan repayments
CREATE POLICY "borrowers_view_own_repayments"
ON public.loan_repayments
FOR SELECT
TO authenticated
USING (
    loan_id IN (
        SELECT id FROM public.group_loans
        WHERE borrower_id = auth.uid()
    )
);

-- Group admins can view all repayments in their groups
CREATE POLICY "admins_view_group_repayments"
ON public.loan_repayments
FOR SELECT
TO authenticated
USING (
    loan_id IN (
        SELECT gl.id 
        FROM public.group_loans gl
        INNER JOIN public.group_members gm ON gl.group_id = gm.group_id
        WHERE gm.user_id = auth.uid() AND gm.role = 'admin'
    )
);

-- System can insert repayments (for automated processes)
CREATE POLICY "system_create_repayments"
ON public.loan_repayments
FOR INSERT
TO authenticated
WITH CHECK (true);

COMMENT ON TABLE public.loan_repayments 
IS 'Tracks individual loan repayment transactions with RLS policies';

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'RLS policies for loan_repayments applied successfully!';
END $$;
