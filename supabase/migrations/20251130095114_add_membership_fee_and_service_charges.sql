-- Schema Analysis: Extending existing savings groups schema with membership fees and service charges
-- Integration Type: Extension - Adding fee management to existing tables
-- Dependencies: savings_groups, group_members, transactions tables (existing)

-- =============================================
-- 1. EXTEND TRANSACTION TYPES (SEPARATE TRANSACTION)
-- =============================================

-- Add new transaction types to existing enum
-- CRITICAL: Must be in separate transaction to be usable immediately
ALTER TYPE public.transaction_type ADD VALUE IF NOT EXISTS 'membership_fee';
ALTER TYPE public.transaction_type ADD VALUE IF NOT EXISTS 'service_charge';

-- COMMIT to make enum values available for use
COMMIT;

-- Start new transaction for remaining operations
BEGIN;

-- =============================================
-- 2. ALTER EXISTING TABLES
-- =============================================

-- Extend savings_groups table with fee configuration
ALTER TABLE public.savings_groups
ADD COLUMN IF NOT EXISTS membership_fee_amount DECIMAL(12,2) DEFAULT 10000.00,
ADD COLUMN IF NOT EXISTS service_charge_amount DECIMAL(12,2) DEFAULT 10000.00,
ADD COLUMN IF NOT EXISTS share_price DECIMAL(12,2) DEFAULT 10000.00;

-- Extend group_members table to track fees and shares
ALTER TABLE public.group_members
ADD COLUMN IF NOT EXISTS membership_fee_paid BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS membership_fee_paid_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS total_shares INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS service_charges_paid DECIMAL(12,2) DEFAULT 0;

-- Add index for fee queries
CREATE INDEX IF NOT EXISTS idx_group_members_membership_fee ON public.group_members(membership_fee_paid);
CREATE INDEX IF NOT EXISTS idx_group_members_shares ON public.group_members(total_shares);

-- =============================================
-- 3. FUNCTIONS FOR FEE CALCULATIONS
-- =============================================

-- Function to calculate total payment including service charge
CREATE OR REPLACE FUNCTION public.calculate_payment_with_service_charge(
    contribution_amt DECIMAL,
    service_charge_amt DECIMAL
)
RETURNS DECIMAL
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    RETURN contribution_amt + service_charge_amt;
END;
$$;

-- Function to calculate shares based on amount
CREATE OR REPLACE FUNCTION public.calculate_shares(
    amount DECIMAL,
    share_price DECIMAL
)
RETURNS INTEGER
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    RETURN FLOOR(amount / share_price)::INTEGER;
END;
$$;

-- Update member contributions function to handle service charges
CREATE OR REPLACE FUNCTION public.update_member_contributions_with_charges()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    IF NEW.status = 'completed'::public.transaction_status THEN
        -- Handle membership fee payment
        IF NEW.transaction_type = 'membership_fee'::public.transaction_type THEN
            UPDATE public.group_members
            SET 
                membership_fee_paid = true,
                membership_fee_paid_at = NEW.transaction_date,
                updated_at = CURRENT_TIMESTAMP
            WHERE group_id = NEW.group_id AND user_id = NEW.user_id;
        
        -- Handle service charge payment
        ELSIF NEW.transaction_type = 'service_charge'::public.transaction_type THEN
            UPDATE public.group_members
            SET 
                service_charges_paid = service_charges_paid + NEW.amount,
                updated_at = CURRENT_TIMESTAMP
            WHERE group_id = NEW.group_id AND user_id = NEW.user_id;
        
        -- Handle contribution with automatic service charge tracking
        ELSIF NEW.transaction_type = 'contribution'::public.transaction_type THEN
            DECLARE
                service_charge DECIMAL;
                shares_purchased INTEGER;
                group_share_price DECIMAL;
            BEGIN
                -- Get service charge and share price for the group
                SELECT service_charge_amount, share_price 
                INTO service_charge, group_share_price
                FROM public.savings_groups
                WHERE id = NEW.group_id;

                -- Calculate shares from contribution
                shares_purchased := public.calculate_shares(NEW.amount, group_share_price);

                -- Update member record
                UPDATE public.group_members
                SET 
                    total_contributions = total_contributions + NEW.amount,
                    pending_contributions = GREATEST(pending_contributions - NEW.amount, 0),
                    last_contribution_date = NEW.transaction_date::DATE,
                    total_shares = total_shares + shares_purchased,
                    service_charges_paid = service_charges_paid + service_charge,
                    updated_at = CURRENT_TIMESTAMP
                WHERE group_id = NEW.group_id AND user_id = NEW.user_id;
            END;
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$;

-- =============================================
-- 4. REPLACE EXISTING TRIGGER
-- =============================================

-- Drop old trigger
DROP TRIGGER IF EXISTS update_member_contributions_on_transaction ON public.transactions;

-- Create new trigger with fee handling
CREATE TRIGGER update_member_contributions_on_transaction
    AFTER INSERT OR UPDATE ON public.transactions
    FOR EACH ROW
    EXECUTE FUNCTION public.update_member_contributions_with_charges();

-- =============================================
-- 5. COMMENTS FOR DOCUMENTATION
-- =============================================

COMMENT ON COLUMN public.savings_groups.membership_fee_amount IS 'One-time fee paid when joining group (default: 10,000 UGX)';
COMMENT ON COLUMN public.savings_groups.service_charge_amount IS 'Monthly charge applied to each contribution/payment (default: 10,000 UGX)';
COMMENT ON COLUMN public.savings_groups.share_price IS 'Price per share (default: 10,000 UGX, so 5 shares = 50,000 UGX)';

COMMENT ON COLUMN public.group_members.membership_fee_paid IS 'Whether member has paid one-time membership fee';
COMMENT ON COLUMN public.group_members.membership_fee_paid_at IS 'Timestamp when membership fee was paid';
COMMENT ON COLUMN public.group_members.total_shares IS 'Total number of shares purchased by member';
COMMENT ON COLUMN public.group_members.service_charges_paid IS 'Total service charges paid by member';

-- Commit all changes
COMMIT;