-- Location: supabase/migrations/20251203180755_unified_account_management_hub.sql
-- Schema Analysis: Existing schema has profiles table with user management, activities/payments for group savings, esg_investments for investment tracking
-- Integration Type: NEW_MODULE - Unified Account Management Hub with Open Banking integration
-- Dependencies: profiles table for user relationships

-- 1. ENUM TYPES
DO $$ BEGIN
    CREATE TYPE public.account_type AS ENUM (
        'bank_account',
        'credit_card',
        'investment',
        'crypto_wallet',
        'loan',
        'mortgage'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- SKIPPED: account_status already exists in gataama_auth.sql with values ('active', 'suspended', 'inactive')
-- This migration will use the existing type instead of creating a conflicting one
-- DO $$ BEGIN
--     CREATE TYPE public.account_status AS ENUM (
--         'active',
--         'inactive',
--         'pending_verification',
--         'suspended',
--         'closed'
--     );
-- EXCEPTION
--     WHEN duplicate_object THEN null;
-- END $$;

DO $$ BEGIN
    CREATE TYPE public.transaction_category AS ENUM (
        'income',
        'expense',
        'transfer',
        'investment',
        'savings',
        'payment'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.oauth_provider AS ENUM (
        'plaid',
        'yodlee',
        'tink',
        'saltedge',
        'custom'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.consent_status AS ENUM (
        'active',
        'expired',
        'revoked',
        'pending'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. CORE TABLES

-- Connected Accounts Table
CREATE TABLE public.connected_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    account_type public.account_type NOT NULL,
    account_status public.account_status DEFAULT 'inactive'::public.account_status,
    institution_name TEXT NOT NULL,
    institution_id TEXT,
    account_name TEXT NOT NULL,
    account_number_masked TEXT,
    balance DECIMAL(15,2) DEFAULT 0,
    currency TEXT DEFAULT 'USD',
    last_synced_at TIMESTAMPTZ,
    oauth_connection_id UUID,
    metadata JSONB DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Account Transactions Table
CREATE TABLE public.account_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL REFERENCES public.connected_accounts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    transaction_id TEXT NOT NULL,
    transaction_date TIMESTAMPTZ NOT NULL,
    description TEXT NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    currency TEXT DEFAULT 'USD',
    category public.transaction_category NOT NULL,
    merchant_name TEXT,
    is_pending BOOLEAN DEFAULT false,
    metadata JSONB DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- OAuth Connections Table
CREATE TABLE public.oauth_connections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    provider public.oauth_provider NOT NULL,
    provider_user_id TEXT,
    access_token_encrypted TEXT,
    refresh_token_encrypted TEXT,
    consent_status public.consent_status DEFAULT 'pending'::public.consent_status,
    consent_granted_at TIMESTAMPTZ,
    consent_expires_at TIMESTAMPTZ,
    scopes TEXT[],
    last_accessed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Currency Settings Table
CREATE TABLE public.currency_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL UNIQUE REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    base_currency TEXT DEFAULT 'USD',
    display_currencies TEXT[] DEFAULT ARRAY['USD']::TEXT[],
    auto_convert BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Account Insights Table
CREATE TABLE public.account_insights (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    insight_type TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    amount DECIMAL(15,2),
    currency TEXT DEFAULT 'USD',
    period_start DATE,
    period_end DATE,
    metadata JSONB DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. INDEXES
CREATE INDEX idx_connected_accounts_user_id ON public.connected_accounts(user_id);
CREATE INDEX idx_connected_accounts_status ON public.connected_accounts(account_status);
CREATE INDEX idx_connected_accounts_type ON public.connected_accounts(account_type);
CREATE INDEX idx_account_transactions_account_id ON public.account_transactions(account_id);
CREATE INDEX idx_account_transactions_user_id ON public.account_transactions(user_id);
CREATE INDEX idx_account_transactions_date ON public.account_transactions(transaction_date DESC);
CREATE INDEX idx_account_transactions_category ON public.account_transactions(category);
CREATE INDEX idx_oauth_connections_user_id ON public.oauth_connections(user_id);
CREATE INDEX idx_oauth_connections_status ON public.oauth_connections(consent_status);
CREATE INDEX idx_account_insights_user_id ON public.account_insights(user_id);
CREATE INDEX idx_account_insights_type ON public.account_insights(insight_type);

-- 4. ENABLE RLS
ALTER TABLE public.connected_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.account_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.oauth_connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.currency_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.account_insights ENABLE ROW LEVEL SECURITY;

-- 5. RLS POLICIES

-- Connected Accounts Policies
CREATE POLICY "users_manage_own_connected_accounts"
ON public.connected_accounts
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1));

-- Account Transactions Policies
CREATE POLICY "users_manage_own_account_transactions"
ON public.account_transactions
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1));

-- OAuth Connections Policies
CREATE POLICY "users_manage_own_oauth_connections"
ON public.oauth_connections
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1));

-- Currency Settings Policies
CREATE POLICY "users_manage_own_currency_settings"
ON public.currency_settings
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1));

-- Account Insights Policies
CREATE POLICY "users_view_own_account_insights"
ON public.account_insights
FOR SELECT
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid() LIMIT 1));

-- 6. HELPER FUNCTIONS

-- Update connected_accounts updated_at trigger function
CREATE OR REPLACE FUNCTION public.update_connected_accounts_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $func$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$func$;

CREATE TRIGGER trigger_update_connected_accounts_updated_at
BEFORE UPDATE ON public.connected_accounts
FOR EACH ROW
EXECUTE FUNCTION public.update_connected_accounts_updated_at();

-- Update oauth_connections updated_at trigger function
CREATE OR REPLACE FUNCTION public.update_oauth_connections_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $func$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$func$;

CREATE TRIGGER trigger_update_oauth_connections_updated_at
BEFORE UPDATE ON public.oauth_connections
FOR EACH ROW
EXECUTE FUNCTION public.update_oauth_connections_updated_at();

-- Update currency_settings updated_at trigger function
CREATE OR REPLACE FUNCTION public.update_currency_settings_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $func$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$func$;

CREATE TRIGGER trigger_update_currency_settings_updated_at
BEFORE UPDATE ON public.currency_settings
FOR EACH ROW
EXECUTE FUNCTION public.update_currency_settings_updated_at();

-- 7. MOCK DATA
DO $$
DECLARE
    existing_user_id UUID;
    account1_id UUID := gen_random_uuid();
    account2_id UUID := gen_random_uuid();
    account3_id UUID := gen_random_uuid();
    oauth_conn_id UUID := gen_random_uuid();
BEGIN
    SELECT user_id INTO existing_user_id FROM public.profiles LIMIT 1;
    
    IF existing_user_id IS NOT NULL THEN
        -- Insert mock connected accounts
        INSERT INTO public.connected_accounts (id, user_id, account_type, account_status, institution_name, account_name, account_number_masked, balance, currency, last_synced_at)
        VALUES
            (account1_id, existing_user_id, 'bank_account'::public.account_type, 'active'::public.account_status, 'Chase Bank', 'Chase Checking', '****1234', 5420.50, 'USD', CURRENT_TIMESTAMP),
            (account2_id, existing_user_id, 'credit_card'::public.account_type, 'active'::public.account_status, 'American Express', 'AmEx Gold Card', '****5678', -1250.00, 'USD', CURRENT_TIMESTAMP),
            (account3_id, existing_user_id, 'investment'::public.account_type, 'active'::public.account_status, 'Vanguard', 'Investment Portfolio', '****9012', 25000.00, 'USD', CURRENT_TIMESTAMP);

        -- Insert mock OAuth connection
        INSERT INTO public.oauth_connections (id, user_id, provider, consent_status, consent_granted_at, consent_expires_at, scopes)
        VALUES
            (oauth_conn_id, existing_user_id, 'plaid'::public.oauth_provider, 'active'::public.consent_status, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '90 days', ARRAY['transactions', 'balance', 'identity']);

        -- Update connected accounts with OAuth connection
        UPDATE public.connected_accounts SET oauth_connection_id = oauth_conn_id WHERE user_id = existing_user_id;

        -- Insert mock transactions
        INSERT INTO public.account_transactions (account_id, user_id, transaction_id, transaction_date, description, amount, currency, category, merchant_name)
        VALUES
            (account1_id, existing_user_id, 'TXN001', CURRENT_TIMESTAMP - INTERVAL '2 days', 'Salary Deposit', 3500.00, 'USD', 'income'::public.transaction_category, 'Employer Inc'),
            (account1_id, existing_user_id, 'TXN002', CURRENT_TIMESTAMP - INTERVAL '1 day', 'Grocery Shopping', -125.50, 'USD', 'expense'::public.transaction_category, 'Whole Foods'),
            (account2_id, existing_user_id, 'TXN003', CURRENT_TIMESTAMP, 'Online Purchase', -89.99, 'USD', 'expense'::public.transaction_category, 'Amazon'),
            (account3_id, existing_user_id, 'TXN004', CURRENT_TIMESTAMP - INTERVAL '3 days', 'Dividend Payment', 150.00, 'USD', 'investment'::public.transaction_category, 'Vanguard');

        -- Insert currency settings
        INSERT INTO public.currency_settings (user_id, base_currency, display_currencies, auto_convert)
        VALUES
            (existing_user_id, 'USD', ARRAY['USD', 'EUR', 'GBP'], true);

        -- Insert account insights
        INSERT INTO public.account_insights (user_id, insight_type, title, description, amount, currency, period_start, period_end)
        VALUES
            (existing_user_id, 'spending_trend', 'Monthly Spending Up 15%', 'Your spending has increased by 15% compared to last month', 2450.00, 'USD', CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE),
            (existing_user_id, 'savings_goal', 'Savings Goal Progress', 'You are 65% towards your monthly savings goal', 1300.00, 'USD', CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE),
            (existing_user_id, 'cash_flow', 'Positive Cash Flow', 'Your income exceeded expenses by $1,250 this month', 1250.00, 'USD', CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE);
    ELSE
        RAISE NOTICE 'No existing users found. Run auth migration first or create users manually.';
    END IF;
END $$;