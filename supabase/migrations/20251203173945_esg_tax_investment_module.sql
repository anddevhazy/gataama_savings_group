-- Location: supabase/migrations/20251203173945_esg_tax_investment_module.sql
-- Schema Analysis: Existing Gataama savings group platform with profiles, groups, payments
-- Integration Type: NEW_MODULE - Adding ESG investment and tax optimization features
-- Dependencies: profiles table (references via user_id)

-- 1. ENUMS AND TYPES
-- ESG and Tax Services Migration
-- Create new types for investments and tax optimization

DO $$ BEGIN
    CREATE TYPE public.esg_rating AS ENUM ('AAA', 'AA', 'A', 'BBB', 'BB', 'B', 'CCC');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.investment_sector AS ENUM ('renewable_energy', 'clean_tech', 'social_housing', 'healthcare', 'education', 'sustainable_agriculture', 'green_transportation');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.tax_strategy_status AS ENUM ('active', 'pending', 'completed', 'cancelled');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.transaction_type AS ENUM ('buy', 'sell', 'dividend', 'rebalance');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. CORE TABLES

-- ESG Investment Portfolios
CREATE TABLE public.esg_portfolios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    portfolio_name TEXT NOT NULL,
    total_value DECIMAL(15, 2) DEFAULT 0,
    esg_score DECIMAL(3, 2) CHECK (esg_score >= 0 AND esg_score <= 5),
    carbon_offset_kg DECIMAL(10, 2) DEFAULT 0,
    social_impact_score DECIMAL(5, 2) DEFAULT 0,
    governance_score DECIMAL(5, 2) DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ESG Investment Holdings
CREATE TABLE public.esg_investments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    portfolio_id UUID NOT NULL REFERENCES public.esg_portfolios(id) ON DELETE CASCADE,
    investment_name TEXT NOT NULL,
    sector public.investment_sector NOT NULL,
    esg_rating public.esg_rating NOT NULL,
    allocation_percentage DECIMAL(5, 2) CHECK (allocation_percentage >= 0 AND allocation_percentage <= 100),
    current_value DECIMAL(15, 2) NOT NULL,
    purchase_date DATE NOT NULL,
    carbon_footprint DECIMAL(10, 2) DEFAULT 0,
    social_impact_metrics JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ESG News and Updates
CREATE TABLE public.esg_news (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    summary TEXT NOT NULL,
    source TEXT,
    published_date TIMESTAMPTZ NOT NULL,
    impact_sectors TEXT[] DEFAULT '{}',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Tax Optimization Strategies
CREATE TABLE public.tax_strategies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    strategy_name TEXT NOT NULL,
    strategy_type TEXT NOT NULL,
    potential_savings DECIMAL(15, 2) NOT NULL,
    status public.tax_strategy_status DEFAULT 'pending',
    implementation_date DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Tax Loss Harvesting Opportunities
CREATE TABLE public.tax_harvesting (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    investment_name TEXT NOT NULL,
    current_loss DECIMAL(15, 2) NOT NULL,
    potential_tax_benefit DECIMAL(15, 2) NOT NULL,
    replacement_suggestions TEXT[] DEFAULT '{}',
    identified_date DATE NOT NULL,
    executed BOOLEAN DEFAULT false,
    execution_date DATE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Tax Documents Management
CREATE TABLE public.tax_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    document_type TEXT NOT NULL,
    document_name TEXT NOT NULL,
    file_url TEXT,
    tax_year INTEGER NOT NULL,
    upload_date DATE NOT NULL,
    category TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Investment Transactions for Tax Reporting
CREATE TABLE public.investment_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    portfolio_id UUID NOT NULL REFERENCES public.esg_portfolios(id) ON DELETE CASCADE,
    transaction_type public.transaction_type NOT NULL,
    investment_name TEXT NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    transaction_date DATE NOT NULL,
    tax_implications TEXT,
    cost_basis DECIMAL(15, 2),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. INDEXES
CREATE INDEX idx_esg_portfolios_user_id ON public.esg_portfolios(user_id);
CREATE INDEX idx_esg_investments_portfolio_id ON public.esg_investments(portfolio_id);
CREATE INDEX idx_esg_investments_sector ON public.esg_investments(sector);
CREATE INDEX idx_esg_investments_rating ON public.esg_investments(esg_rating);
CREATE INDEX idx_esg_news_published_date ON public.esg_news(published_date);
CREATE INDEX idx_tax_strategies_user_id ON public.tax_strategies(user_id);
CREATE INDEX idx_tax_strategies_status ON public.tax_strategies(status);
CREATE INDEX idx_tax_harvesting_user_id ON public.tax_harvesting(user_id);
CREATE INDEX idx_tax_harvesting_executed ON public.tax_harvesting(executed);
CREATE INDEX idx_tax_documents_user_id ON public.tax_documents(user_id);
CREATE INDEX idx_tax_documents_tax_year ON public.tax_documents(tax_year);
CREATE INDEX idx_investment_transactions_portfolio_id ON public.investment_transactions(portfolio_id);

-- 4. RLS POLICIES
ALTER TABLE public.esg_portfolios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.esg_investments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.esg_news ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tax_strategies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tax_harvesting ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tax_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.investment_transactions ENABLE ROW LEVEL SECURITY;

-- Helper function to get user_id from auth.uid()
CREATE OR REPLACE FUNCTION public.get_user_id_from_auth()
RETURNS BIGINT
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
  SELECT id FROM public.profiles WHERE id = (
    SELECT id FROM public.profiles WHERE hash = encode(digest(auth.uid()::text, 'sha256'), 'hex') LIMIT 1
  ) LIMIT 1;
$$;

-- Pattern 2: Simple User Ownership for portfolios
CREATE POLICY "users_manage_own_esg_portfolios"
ON public.esg_portfolios
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- Pattern 7: Complex relationship for investments through portfolio
CREATE OR REPLACE FUNCTION public.can_access_esg_investment(investment_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.esg_portfolios ep
    JOIN public.esg_investments ei ON ep.id = ei.portfolio_id
    WHERE ei.id = investment_uuid
    AND ep.user_id = public.get_user_id_from_auth()
)
$$;

CREATE POLICY "users_access_portfolio_investments"
ON public.esg_investments
FOR ALL
TO authenticated
USING (public.can_access_esg_investment(id))
WITH CHECK (public.can_access_esg_investment(id));

-- Pattern 4: Public read for ESG news
CREATE POLICY "public_can_read_esg_news"
ON public.esg_news
FOR SELECT
TO public
USING (true);

-- Pattern 2: Simple user ownership for tax strategies
CREATE POLICY "users_manage_own_tax_strategies"
ON public.tax_strategies
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- Pattern 2: Simple user ownership for tax harvesting
CREATE POLICY "users_manage_own_tax_harvesting"
ON public.tax_harvesting
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- Pattern 2: Simple user ownership for tax documents
CREATE POLICY "users_manage_own_tax_documents"
ON public.tax_documents
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- Pattern 7: Complex relationship for transactions through portfolio
CREATE OR REPLACE FUNCTION public.can_access_investment_transaction(transaction_uuid UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.esg_portfolios ep
    JOIN public.investment_transactions it ON ep.id = it.portfolio_id
    WHERE it.id = transaction_uuid
    AND ep.user_id = public.get_user_id_from_auth()
)
$$;

CREATE POLICY "users_access_portfolio_transactions"
ON public.investment_transactions
FOR ALL
TO authenticated
USING (public.can_access_investment_transaction(id))
WITH CHECK (public.can_access_investment_transaction(id));

-- 5. MOCK DATA
DO $$
DECLARE
    existing_user_id BIGINT;
    portfolio1_id UUID := gen_random_uuid();
    portfolio2_id UUID := gen_random_uuid();
BEGIN
    -- Get existing user from profiles
    SELECT id INTO existing_user_id FROM public.profiles LIMIT 1;
    
    IF existing_user_id IS NOT NULL THEN
        -- Create ESG Portfolios
        INSERT INTO public.esg_portfolios (id, user_id, portfolio_name, total_value, esg_score, carbon_offset_kg, social_impact_score, governance_score)
        VALUES
            (portfolio1_id, existing_user_id, 'Green Future Portfolio', 150000.00, 4.5, 5200.50, 85.5, 90.0),
            (portfolio2_id, existing_user_id, 'Social Impact Portfolio', 95000.00, 4.2, 3100.25, 92.0, 88.5);

        -- Create ESG Investments
        INSERT INTO public.esg_investments (portfolio_id, investment_name, sector, esg_rating, allocation_percentage, current_value, purchase_date, carbon_footprint, social_impact_metrics)
        VALUES
            (portfolio1_id, 'SolarTech Inc', 'renewable_energy', 'AAA', 35.00, 52500.00, '2024-06-15', 150.00, '{"jobs_created": 250, "communities_served": 15}'::jsonb),
            (portfolio1_id, 'CleanWater Solutions', 'clean_tech', 'AA', 25.00, 37500.00, '2024-07-20', 100.00, '{"water_purified_ml": 5000000}'::jsonb),
            (portfolio1_id, 'EcoTransport Group', 'green_transportation', 'A', 40.00, 60000.00, '2024-08-10', 200.00, '{"emissions_reduced_tons": 120}'::jsonb),
            (portfolio2_id, 'Community Housing Fund', 'social_housing', 'AA', 45.00, 42750.00, '2024-05-01', 80.00, '{"homes_built": 45, "families_housed": 180}'::jsonb),
            (portfolio2_id, 'HealthCare Innovations', 'healthcare', 'AAA', 35.00, 33250.00, '2024-09-05', 50.00, '{"patients_served": 10000}'::jsonb),
            (portfolio2_id, 'Education Access Fund', 'education', 'A', 20.00, 19000.00, '2024-10-12', 30.00, '{"students_reached": 5000}'::jsonb);

        -- Create ESG News
        INSERT INTO public.esg_news (title, summary, source, published_date, impact_sectors)
        VALUES
            ('Global ESG Investment Reaches Record High', 'ESG investments surpassed $35 trillion globally, showing strong growth in sustainable investing.', 'Financial Times', '2025-12-01 09:00:00', ARRAY['renewable_energy', 'clean_tech']),
            ('New Tax Incentives for Green Investments', 'Governments announce enhanced tax benefits for ESG-focused portfolios in 2026.', 'Bloomberg', '2025-11-28 14:30:00', ARRAY['renewable_energy', 'green_transportation']),
            ('Social Housing Initiatives Show Strong Returns', 'Social housing funds demonstrate both impact and financial performance.', 'Reuters', '2025-11-25 10:15:00', ARRAY['social_housing']);

        -- Create Tax Strategies
        INSERT INTO public.tax_strategies (user_id, strategy_name, strategy_type, potential_savings, status, implementation_date, notes)
        VALUES
            (existing_user_id, 'ESG Portfolio Optimization', 'Loss Harvesting', 8500.00, 'active', '2025-12-15', 'Harvest losses from underperforming clean tech stocks'),
            (existing_user_id, 'Charitable Giving Strategy', 'Tax Credit', 12000.00, 'pending', '2026-01-10', 'Donate appreciated ESG holdings to maximize deductions'),
            (existing_user_id, 'Retirement Account Rebalancing', 'Optimization', 6500.00, 'completed', '2025-11-20', 'Completed reallocation to tax-advantaged accounts');

        -- Create Tax Harvesting Opportunities
        INSERT INTO public.tax_harvesting (user_id, investment_name, current_loss, potential_tax_benefit, replacement_suggestions, identified_date, executed)
        VALUES
            (existing_user_id, 'CleanWater Solutions', 4200.00, 1260.00, ARRAY['AquaPure Technologies', 'Water Innovation Fund'], '2025-12-01', false),
            (existing_user_id, 'EcoTransport Group', 3800.00, 1140.00, ARRAY['Green Mobility ETF', 'Sustainable Transit Inc'], '2025-11-28', true);

        -- Create Tax Documents
        INSERT INTO public.tax_documents (user_id, document_type, document_name, file_url, tax_year, upload_date, category)
        VALUES
            (existing_user_id, '1099-DIV', 'Dividend Statement 2024', 'https://storage.example.com/tax-docs/1099-div-2024.pdf', 2024, '2025-01-15', 'Investment Income'),
            (existing_user_id, '1099-B', 'Investment Sales 2024', 'https://storage.example.com/tax-docs/1099-b-2024.pdf', 2024, '2025-02-01', 'Capital Gains'),
            (existing_user_id, 'Tax Summary', 'Annual Tax Summary 2024', 'https://storage.example.com/tax-docs/summary-2024.pdf', 2024, '2025-03-10', 'Summary');

        -- Create Investment Transactions
        INSERT INTO public.investment_transactions (portfolio_id, transaction_type, investment_name, amount, transaction_date, tax_implications, cost_basis)
        VALUES
            (portfolio1_id, 'buy', 'SolarTech Inc', 52500.00, '2024-06-15', 'Long-term capital gains eligible after 2025-06-15', 52500.00),
            (portfolio1_id, 'dividend', 'SolarTech Inc', 875.00, '2024-09-30', 'Qualified dividend income', NULL),
            (portfolio2_id, 'sell', 'EcoTransport Group', 15000.00, '2024-11-28', 'Short-term capital loss $3800', 18800.00),
            (portfolio2_id, 'rebalance', 'HealthCare Innovations', 5000.00, '2024-12-01', 'No immediate tax impact - within same account', NULL);
    ELSE
        RAISE NOTICE 'No existing users found. Create user profiles first.';
    END IF;
END $$;