-- Location: supabase/migrations/20251206183202_financial_planning_center.sql
-- Schema Analysis: Existing profiles, savings_groups, activities tables
-- Integration Type: addition (new financial planning module)
-- Dependencies: profiles (existing), get_user_id_from_auth() function (existing)

-- 1. Create enum types for financial planning
CREATE TYPE public.goal_status AS ENUM ('planning', 'in_progress', 'achieved', 'on_hold');
CREATE TYPE public.goal_priority AS ENUM ('high', 'medium', 'low');
CREATE TYPE public.budget_frequency AS ENUM ('daily', 'weekly', 'monthly', 'yearly');
CREATE TYPE public.insurance_type AS ENUM ('life', 'health', 'property', 'vehicle', 'disability', 'liability');

-- 2. Financial Goals Table
CREATE TABLE public.financial_goals (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    goal_name TEXT NOT NULL,
    target_amount NUMERIC NOT NULL,
    current_amount NUMERIC DEFAULT 0,
    start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    target_date DATE NOT NULL,
    priority public.goal_priority DEFAULT 'medium'::public.goal_priority,
    status public.goal_status DEFAULT 'planning'::public.goal_status,
    description TEXT,
    category TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Retirement Plans Table
CREATE TABLE public.retirement_plans (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    plan_name TEXT NOT NULL,
    current_age INTEGER NOT NULL,
    retirement_age INTEGER NOT NULL,
    current_savings NUMERIC NOT NULL,
    monthly_contribution NUMERIC NOT NULL,
    expected_return_rate NUMERIC NOT NULL,
    projected_amount NUMERIC,
    inflation_rate NUMERIC DEFAULT 3.0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. Budget Categories Table
CREATE TABLE public.budget_categories (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    category_name TEXT NOT NULL,
    allocated_amount NUMERIC NOT NULL,
    spent_amount NUMERIC DEFAULT 0,
    frequency public.budget_frequency DEFAULT 'monthly'::public.budget_frequency,
    color_hex TEXT DEFAULT '#059669',
    icon_name TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 5. Budget Items Table
CREATE TABLE public.budget_items (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    category_id BIGINT REFERENCES public.budget_categories(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    item_name TEXT NOT NULL,
    amount NUMERIC NOT NULL,
    transaction_date DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Insurance Policies Table
CREATE TABLE public.insurance_policies (
    id BIGINT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    policy_name TEXT NOT NULL,
    policy_type public.insurance_type NOT NULL,
    provider TEXT NOT NULL,
    policy_number TEXT NOT NULL,
    coverage_amount NUMERIC NOT NULL,
    premium_amount NUMERIC NOT NULL,
    premium_frequency public.budget_frequency DEFAULT 'monthly'::public.budget_frequency,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    beneficiaries TEXT,
    documents_url TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 7. Create Indexes
CREATE INDEX idx_financial_goals_user_id ON public.financial_goals(user_id);
CREATE INDEX idx_financial_goals_status ON public.financial_goals(status);
CREATE INDEX idx_retirement_plans_user_id ON public.retirement_plans(user_id);
CREATE INDEX idx_budget_categories_user_id ON public.budget_categories(user_id);
CREATE INDEX idx_budget_items_category_id ON public.budget_items(category_id);
CREATE INDEX idx_budget_items_user_id ON public.budget_items(user_id);
CREATE INDEX idx_insurance_policies_user_id ON public.insurance_policies(user_id);

-- 8. Enable RLS
ALTER TABLE public.financial_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.retirement_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budget_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budget_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.insurance_policies ENABLE ROW LEVEL SECURITY;

-- 9. Create RLS Policies (Using existing get_user_id_from_auth() function)
CREATE POLICY "users_manage_own_financial_goals"
ON public.financial_goals
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

CREATE POLICY "users_manage_own_retirement_plans"
ON public.retirement_plans
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

CREATE POLICY "users_manage_own_budget_categories"
ON public.budget_categories
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

CREATE POLICY "users_manage_own_budget_items"
ON public.budget_items
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

CREATE POLICY "users_manage_own_insurance_policies"
ON public.insurance_policies
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- 10. Create mock data using existing users
DO $$
DECLARE
    existing_user_id BIGINT;
    goal_id BIGINT;
    category_id BIGINT;
    retirement_id BIGINT;
BEGIN
    -- Get existing user ID from profiles
    SELECT id INTO existing_user_id FROM public.profiles LIMIT 1;
    
    IF existing_user_id IS NOT NULL THEN
        -- Insert financial goals (no RETURNING for multiple rows)
        INSERT INTO public.financial_goals (user_id, goal_name, target_amount, current_amount, target_date, priority, status, description, category)
        VALUES
            (existing_user_id, 'Emergency Fund', 50000, 15000, CURRENT_DATE + INTERVAL '12 months', 'high'::public.goal_priority, 'in_progress'::public.goal_status, 'Build 6 months of expenses', 'Savings'),
            (existing_user_id, 'Home Down Payment', 200000, 45000, CURRENT_DATE + INTERVAL '24 months', 'high'::public.goal_priority, 'in_progress'::public.goal_status, 'Save for first home', 'Investment'),
            (existing_user_id, 'Vacation Fund', 30000, 8000, CURRENT_DATE + INTERVAL '6 months', 'medium'::public.goal_priority, 'in_progress'::public.goal_status, 'Family vacation to Europe', 'Lifestyle');

        -- Insert retirement plan
        INSERT INTO public.retirement_plans (user_id, plan_name, current_age, retirement_age, current_savings, monthly_contribution, expected_return_rate, projected_amount, inflation_rate)
        VALUES
            (existing_user_id, 'Standard Retirement Plan', 35, 65, 250000, 5000, 7.5, 2500000, 3.0)
        RETURNING id INTO retirement_id;

        -- Insert budget categories separately to capture the first category_id
        INSERT INTO public.budget_categories (user_id, category_name, allocated_amount, spent_amount, frequency, color_hex)
        VALUES
            (existing_user_id, 'Housing', 25000, 18500, 'monthly'::public.budget_frequency, '#1B365D')
        RETURNING id INTO category_id;
        
        -- Insert remaining budget categories
        INSERT INTO public.budget_categories (user_id, category_name, allocated_amount, spent_amount, frequency, color_hex)
        VALUES
            (existing_user_id, 'Transportation', 8000, 6200, 'monthly'::public.budget_frequency, '#00A19A'),
            (existing_user_id, 'Food & Dining', 15000, 12300, 'monthly'::public.budget_frequency, '#FF6B35'),
            (existing_user_id, 'Healthcare', 5000, 3200, 'monthly'::public.budget_frequency, '#6B2C91');

        -- Insert budget items for first category
        INSERT INTO public.budget_items (category_id, user_id, item_name, amount, transaction_date, notes)
        VALUES
            (category_id, existing_user_id, 'Monthly Rent', 18000, CURRENT_DATE, 'Main apartment rent'),
            (category_id, existing_user_id, 'Utilities', 500, CURRENT_DATE, 'Electricity and water');

        -- Insert insurance policies
        INSERT INTO public.insurance_policies (user_id, policy_name, policy_type, provider, policy_number, coverage_amount, premium_amount, premium_frequency, start_date, end_date, beneficiaries)
        VALUES
            (existing_user_id, 'Family Health Insurance', 'health'::public.insurance_type, 'National Health Insurance', 'HI-2024-001', 500000, 3500, 'monthly'::public.budget_frequency, CURRENT_DATE - INTERVAL '6 months', CURRENT_DATE + INTERVAL '18 months', 'Spouse, Children'),
            (existing_user_id, 'Term Life Insurance', 'life'::public.insurance_type, 'Life Assurance Corp', 'LI-2024-002', 2000000, 2000, 'monthly'::public.budget_frequency, CURRENT_DATE - INTERVAL '12 months', CURRENT_DATE + INTERVAL '23 years', 'Spouse, Children'),
            (existing_user_id, 'Vehicle Insurance', 'vehicle'::public.insurance_type, 'Auto Insurance Ltd', 'VI-2024-003', 150000, 1200, 'monthly'::public.budget_frequency, CURRENT_DATE - INTERVAL '3 months', CURRENT_DATE + INTERVAL '9 months', 'Self');
    ELSE
        RAISE NOTICE 'No existing users found. Skipping mock data creation.';
    END IF;
END $$;