-- Migration to add currency support to savings groups
-- Primary currency: Ugandan Shilling (UGX)

-- =============================================
-- 1. ADD CURRENCY COLUMN TO SAVINGS_GROUPS
-- =============================================

ALTER TABLE public.savings_groups 
ADD COLUMN currency TEXT NOT NULL DEFAULT 'UGX';

-- Add comment for documentation
COMMENT ON COLUMN public.savings_groups.currency IS 'Currency code (ISO 4217) for group contributions. Default: UGX (Ugandan Shilling)';

-- =============================================
-- 2. CREATE INDEX FOR CURRENCY FILTERING
-- =============================================

CREATE INDEX idx_savings_groups_currency ON public.savings_groups(currency);

-- =============================================
-- 3. UPDATE EXISTING GROUPS TO USE UGX
-- =============================================

UPDATE public.savings_groups 
SET currency = 'UGX' 
WHERE currency IS NULL OR currency = '';

-- =============================================
-- 4. UPDATE MOCK DATA WITH PROPER CURRENCIES
-- =============================================

-- Update existing test groups with appropriate currencies
UPDATE public.savings_groups 
SET currency = 'UGX' 
WHERE name = 'Umoja Savings Group';

UPDATE public.savings_groups 
SET currency = 'USD' 
WHERE name = 'Investment Club Pro';