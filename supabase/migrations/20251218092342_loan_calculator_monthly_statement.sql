-- Location: supabase/migrations/20251218092342_loan_calculator_monthly_statement.sql
-- Schema Analysis: Existing loan management (group_loans, loan_repayments), currency support, transactions
-- Integration Type: Addition - Adding personal loan calculator and monthly statement aggregation
-- Dependencies: profiles, currency_settings, account_transactions, group_loans

-- 1. TYPES
CREATE TYPE public.loan_calculator_frequency AS ENUM ('daily', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly');
CREATE TYPE public.lender_type AS ENUM ('bank', 'sacco', 'microfinance', 'mobile_money', 'peer_to_peer', 'credit_union', 'other');
CREATE TYPE public.statement_period AS ENUM ('weekly', 'monthly', 'quarterly', 'yearly', 'custom');

-- 2. CORE TABLES

-- Personal loan calculator simulations (separate from actual group loans)
CREATE TABLE public.loan_calculations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    calculation_name TEXT NOT NULL,
    principal_amount NUMERIC NOT NULL,
    interest_rate NUMERIC NOT NULL,
    term_months INTEGER NOT NULL,
    payment_frequency public.loan_calculator_frequency DEFAULT 'monthly'::public.loan_calculator_frequency,
    processing_fee NUMERIC DEFAULT 0,
    insurance_cost NUMERIC DEFAULT 0,
    monthly_payment NUMERIC NOT NULL,
    total_interest NUMERIC NOT NULL,
    total_cost NUMERIC NOT NULL,
    currency TEXT DEFAULT 'UGX',
    lender_name TEXT,
    lender_type public.lender_type,
    notes TEXT,
    is_saved BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Amortization schedule for loan calculations
CREATE TABLE public.loan_amortization_schedule (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    loan_calculation_id UUID REFERENCES public.loan_calculations(id) ON DELETE CASCADE,
    payment_number INTEGER NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount NUMERIC NOT NULL,
    principal_amount NUMERIC NOT NULL,
    interest_amount NUMERIC NOT NULL,
    remaining_balance NUMERIC NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Lender information for comparison
CREATE TABLE public.loan_lenders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    lender_name TEXT NOT NULL,
    lender_type public.lender_type NOT NULL,
    interest_rate_min NUMERIC,
    interest_rate_max NUMERIC,
    min_loan_amount NUMERIC,
    max_loan_amount NUMERIC,
    min_term_months INTEGER,
    max_term_months INTEGER,
    processing_fee_percentage NUMERIC,
    insurance_required BOOLEAN DEFAULT false,
    contact_info JSONB,
    currency TEXT DEFAULT 'UGX',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Monthly financial statements
CREATE TABLE public.monthly_statements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    statement_period public.statement_period DEFAULT 'monthly'::public.statement_period,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_income NUMERIC DEFAULT 0,
    total_expenses NUMERIC DEFAULT 0,
    total_savings NUMERIC DEFAULT 0,
    total_loan_payments NUMERIC DEFAULT 0,
    net_cash_flow NUMERIC DEFAULT 0,
    currency TEXT DEFAULT 'UGX',
    transaction_categories JSONB,
    income_sources JSONB,
    expense_breakdown JSONB,
    savings_breakdown JSONB,
    loan_obligations JSONB,
    notes TEXT,
    is_exported BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Statement transaction links (to track which transactions are in each statement)
CREATE TABLE public.statement_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    statement_id UUID REFERENCES public.monthly_statements(id) ON DELETE CASCADE,
    transaction_id UUID REFERENCES public.transactions(id) ON DELETE CASCADE,
    transaction_type TEXT NOT NULL,
    amount NUMERIC NOT NULL,
    category TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(statement_id, transaction_id)
);

-- 3. INDEXES
CREATE INDEX idx_loan_calculations_user_id ON public.loan_calculations(user_id);
CREATE INDEX idx_loan_calculations_created_at ON public.loan_calculations(created_at);
CREATE INDEX idx_loan_calculations_is_saved ON public.loan_calculations(is_saved);

CREATE INDEX idx_loan_amortization_schedule_loan_calculation_id ON public.loan_amortization_schedule(loan_calculation_id);
CREATE INDEX idx_loan_amortization_schedule_payment_date ON public.loan_amortization_schedule(payment_date);

CREATE INDEX idx_loan_lenders_user_id ON public.loan_lenders(user_id);
CREATE INDEX idx_loan_lenders_lender_type ON public.loan_lenders(lender_type);
CREATE INDEX idx_loan_lenders_is_active ON public.loan_lenders(is_active);

CREATE INDEX idx_monthly_statements_user_id ON public.monthly_statements(user_id);
CREATE INDEX idx_monthly_statements_period ON public.monthly_statements(period_start, period_end);
CREATE INDEX idx_monthly_statements_created_at ON public.monthly_statements(created_at);

CREATE INDEX idx_statement_transactions_statement_id ON public.statement_transactions(statement_id);
CREATE INDEX idx_statement_transactions_transaction_id ON public.statement_transactions(transaction_id);

-- 4. FUNCTIONS

-- Function to calculate loan payment
CREATE OR REPLACE FUNCTION public.calculate_loan_payment(
    principal_param NUMERIC,
    annual_rate_param NUMERIC,
    term_months_param INTEGER,
    frequency_param public.loan_calculator_frequency
)
RETURNS NUMERIC
LANGUAGE plpgsql
SECURITY DEFINER
AS $func$
DECLARE
    monthly_rate NUMERIC;
    num_payments INTEGER;
    payment NUMERIC;
BEGIN
    monthly_rate := annual_rate_param / 100 / 12;
    num_payments := term_months_param;
    
    IF monthly_rate = 0 THEN
        payment := principal_param / num_payments;
    ELSE
        payment := principal_param * (monthly_rate * POWER(1 + monthly_rate, num_payments)) / 
                   (POWER(1 + monthly_rate, num_payments) - 1);
    END IF;
    
    RETURN ROUND(payment, 2);
END;
$func$;

-- Function to generate amortization schedule
CREATE OR REPLACE FUNCTION public.generate_amortization_schedule(
    loan_calculation_id_param UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $func$
DECLARE
    calc_record RECORD;
    payment_num INTEGER := 1;
    current_balance NUMERIC;
    monthly_rate NUMERIC;
    interest_portion NUMERIC;
    principal_portion NUMERIC;
    base_payment_date DATE;
BEGIN
    SELECT * INTO calc_record FROM public.loan_calculations WHERE id = loan_calculation_id_param;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Loan calculation not found';
    END IF;
    
    DELETE FROM public.loan_amortization_schedule WHERE loan_calculation_id = loan_calculation_id_param;
    
    current_balance := calc_record.principal_amount;
    monthly_rate := calc_record.interest_rate / 100 / 12;
    base_payment_date := CURRENT_DATE;
    
    WHILE payment_num <= calc_record.term_months LOOP
        interest_portion := current_balance * monthly_rate;
        principal_portion := calc_record.monthly_payment - interest_portion;
        current_balance := current_balance - principal_portion;
        
        IF current_balance < 0 THEN
            current_balance := 0;
        END IF;
        
        INSERT INTO public.loan_amortization_schedule (
            loan_calculation_id,
            payment_number,
            payment_date,
            payment_amount,
            principal_amount,
            interest_amount,
            remaining_balance
        ) VALUES (
            loan_calculation_id_param,
            payment_num,
            base_payment_date + INTERVAL '1 month' * payment_num,
            calc_record.monthly_payment,
            principal_portion,
            interest_portion,
            current_balance
        );
        
        payment_num := payment_num + 1;
    END LOOP;
END;
$func$;

-- 5. ENABLE RLS
ALTER TABLE public.loan_calculations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loan_amortization_schedule ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loan_lenders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.monthly_statements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.statement_transactions ENABLE ROW LEVEL SECURITY;

-- 6. RLS POLICIES

-- Loan calculations policies (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_loan_calculations"
ON public.loan_calculations
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Amortization schedule policies (access through loan calculation ownership)
CREATE POLICY "users_view_own_amortization_schedule"
ON public.loan_amortization_schedule
FOR SELECT
TO authenticated
USING (
    loan_calculation_id IN (
        SELECT id FROM public.loan_calculations WHERE user_id = auth.uid()
    )
);

-- Loan lenders policies (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_loan_lenders"
ON public.loan_lenders
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Monthly statements policies (Pattern 2: Simple User Ownership)
CREATE POLICY "users_manage_own_monthly_statements"
ON public.monthly_statements
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Statement transactions policies (access through statement ownership)
CREATE POLICY "users_view_own_statement_transactions"
ON public.statement_transactions
FOR SELECT
TO authenticated
USING (
    statement_id IN (
        SELECT id FROM public.monthly_statements WHERE user_id = auth.uid()
    )
);

-- 7. TRIGGERS

-- Update timestamp triggers
CREATE TRIGGER update_loan_calculations_updated_at
BEFORE UPDATE ON public.loan_calculations
FOR EACH ROW
EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER update_loan_lenders_updated_at
BEFORE UPDATE ON public.loan_lenders
FOR EACH ROW
EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER update_monthly_statements_updated_at
BEFORE UPDATE ON public.monthly_statements
FOR EACH ROW
EXECUTE FUNCTION public.handle_updated_at();

-- 8. MOCK DATA

-- Insert sample Ugandan lenders
DO $$
DECLARE
    sample_user_id UUID;
BEGIN
    SELECT user_id INTO sample_user_id FROM public.profiles LIMIT 1;
    
    IF sample_user_id IS NOT NULL THEN
        INSERT INTO public.loan_lenders (user_id, lender_name, lender_type, interest_rate_min, interest_rate_max, min_loan_amount, max_loan_amount, min_term_months, max_term_months, processing_fee_percentage, currency)
        VALUES
            (sample_user_id, 'Stanbic Bank Uganda', 'bank', 18.0, 24.0, 1000000, 50000000, 6, 60, 2.5, 'UGX'),
            (sample_user_id, 'Centenary Bank', 'bank', 16.5, 22.0, 500000, 30000000, 3, 48, 2.0, 'UGX'),
            (sample_user_id, 'DFCU Bank', 'bank', 17.0, 23.0, 1000000, 40000000, 6, 60, 2.5, 'UGX'),
            (sample_user_id, 'Pride Microfinance', 'microfinance', 20.0, 28.0, 100000, 10000000, 3, 36, 3.0, 'UGX'),
            (sample_user_id, 'FINCA Uganda', 'microfinance', 22.0, 30.0, 100000, 15000000, 3, 48, 3.5, 'UGX'),
            (sample_user_id, 'MTN Mobile Money Loan', 'mobile_money', 25.0, 35.0, 10000, 5000000, 1, 12, 5.0, 'UGX'),
            (sample_user_id, 'Airtel Money Loan', 'mobile_money', 24.0, 32.0, 10000, 3000000, 1, 12, 4.5, 'UGX');
    END IF;
END $$;