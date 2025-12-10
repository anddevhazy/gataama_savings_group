-- Location: supabase/migrations/20251203180755_biometric_ai_advisory_module.sql
-- Schema Analysis: Existing profiles table with id (bigint), esg_portfolios for investment data
-- Integration Type: NEW_MODULE - Adding biometric security and AI robo-advisory features
-- Dependencies: profiles table for user relationships

-- 1. Create ENUMs for biometric and AI features
CREATE TYPE public.biometric_method_type AS ENUM (
    'fingerprint',
    'face_id',
    'voice_recognition',
    'behavioral_pattern',
    'device_pin'
);

CREATE TYPE public.biometric_status AS ENUM (
    'active',
    'inactive',
    'pending_setup',
    'disabled',
    'expired'
);

CREATE TYPE public.risk_tolerance_level AS ENUM (
    'conservative',
    'moderate',
    'balanced',
    'growth',
    'aggressive'
);

CREATE TYPE public.recommendation_priority AS ENUM (
    'critical',
    'high',
    'medium',
    'low',
    'informational'
);

-- 2. Biometric Authentication Settings Table
-- SKIPPED: This table is already created in advanced_fintech_features.sql migration
-- CREATE TABLE public.biometric_auth_settings (
--     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
--     user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL,
--     method_type public.biometric_method_type NOT NULL,
--     status public.biometric_status DEFAULT 'pending_setup'::public.biometric_status,
--     device_id TEXT,
--     enrollment_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     last_used_date TIMESTAMPTZ,
--     success_count INTEGER DEFAULT 0,
--     failure_count INTEGER DEFAULT 0,
--     sensitivity_level DECIMAL(3,2) DEFAULT 0.80,
--     is_primary_method BOOLEAN DEFAULT false,
--     backup_method_enabled BOOLEAN DEFAULT true,
--     emergency_bypass_code TEXT,
--     metadata JSONB DEFAULT '{}'::JSONB,
--     created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- 3. Security Audit Log Table
CREATE TABLE public.security_audit_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL,
    event_type TEXT NOT NULL,
    biometric_method public.biometric_method_type,
    success BOOLEAN NOT NULL,
    device_info JSONB DEFAULT '{}'::JSONB,
    location_info JSONB DEFAULT '{}'::JSONB,
    timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    risk_score DECIMAL(5,2),
    notes TEXT
);

-- 4. AI Risk Profiles Table
CREATE TABLE public.ai_risk_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL UNIQUE,
    risk_tolerance public.risk_tolerance_level DEFAULT 'moderate'::public.risk_tolerance_level,
    investment_horizon_years INTEGER DEFAULT 10,
    monthly_income DECIMAL(15,2),
    monthly_expenses DECIMAL(15,2),
    savings_goal DECIMAL(15,2),
    emergency_fund_target DECIMAL(15,2),
    debt_to_income_ratio DECIMAL(5,2),
    financial_goals TEXT[],
    preferences JSONB DEFAULT '{}'::JSONB,
    ai_model_version TEXT DEFAULT 'v1.0',
    last_assessment_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 5. AI Investment Recommendations Table
CREATE TABLE public.ai_investment_recommendations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL,
    risk_profile_id UUID REFERENCES public.ai_risk_profiles(id) ON DELETE CASCADE,
    recommendation_type TEXT NOT NULL,
    asset_category TEXT NOT NULL,
    suggested_allocation_percentage DECIMAL(5,2) NOT NULL,
    expected_return DECIMAL(5,2),
    risk_score DECIMAL(5,2),
    reasoning TEXT NOT NULL,
    priority public.recommendation_priority DEFAULT 'medium'::public.recommendation_priority,
    confidence_score DECIMAL(5,2) DEFAULT 75.00,
    market_conditions JSONB DEFAULT '{}'::JSONB,
    is_active BOOLEAN DEFAULT true,
    expires_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Portfolio Rebalancing Suggestions Table
-- SKIPPED: This table is already created in advanced_fintech_features.sql migration
-- CREATE TABLE public.portfolio_rebalancing (
--     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
--     user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL,
--     current_allocation JSONB NOT NULL,
--     suggested_allocation JSONB NOT NULL,
--     rebalancing_urgency TEXT DEFAULT 'low',
--     estimated_cost DECIMAL(10,2) DEFAULT 0.00,
--     potential_benefit DECIMAL(10,2),
--     ai_analysis JSONB DEFAULT '{}'::JSONB,
--     is_executed BOOLEAN DEFAULT false,
--     executed_at TIMESTAMPTZ,
--     created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- 7. Market Sentiment Analysis Table
CREATE TABLE public.market_sentiment_analysis (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sector TEXT NOT NULL,
    sentiment_score DECIMAL(5,2) NOT NULL,
    confidence_level DECIMAL(5,2) DEFAULT 75.00,
    data_sources TEXT[],
    key_factors JSONB DEFAULT '{}'::JSONB,
    ai_insights TEXT,
    analysis_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    valid_until TIMESTAMPTZ
);

-- 8. Voice Command History Table
CREATE TABLE public.voice_command_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE NOT NULL,
    command_text TEXT NOT NULL,
    command_type TEXT,
    response_text TEXT,
    success BOOLEAN DEFAULT true,
    execution_time_ms INTEGER,
    timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 9. Create Indexes
-- SKIPPED: Indexes for biometric_auth_settings already created in advanced_fintech_features.sql
-- CREATE INDEX idx_biometric_auth_user_id ON public.biometric_auth_settings(user_id);
-- CREATE INDEX idx_biometric_auth_status ON public.biometric_auth_settings(status);
-- CREATE INDEX idx_biometric_auth_method ON public.biometric_auth_settings(method_type);

CREATE INDEX idx_security_audit_user_id ON public.security_audit_log(user_id);
CREATE INDEX idx_security_audit_timestamp ON public.security_audit_log(timestamp DESC);
CREATE INDEX idx_security_audit_event_type ON public.security_audit_log(event_type);

CREATE INDEX idx_ai_risk_profiles_user_id ON public.ai_risk_profiles(user_id);
CREATE INDEX idx_ai_investment_recommendations_user_id ON public.ai_investment_recommendations(user_id);
CREATE INDEX idx_ai_investment_recommendations_active ON public.ai_investment_recommendations(is_active);
-- SKIPPED: portfolio_rebalancing table and index already created in advanced_fintech_features.sql
-- CREATE INDEX idx_portfolio_rebalancing_user_id ON public.portfolio_rebalancing(user_id);
CREATE INDEX idx_market_sentiment_sector ON public.market_sentiment_analysis(sector);
CREATE INDEX idx_voice_commands_user_id ON public.voice_command_history(user_id);

-- 10. Enable RLS
-- SKIPPED: biometric_auth_settings and portfolio_rebalancing already have RLS enabled in advanced_fintech_features.sql
-- ALTER TABLE public.biometric_auth_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.security_audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_risk_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_investment_recommendations ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.portfolio_rebalancing ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.market_sentiment_analysis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.voice_command_history ENABLE ROW LEVEL SECURITY;

-- 11. RLS Policies - Pattern 2 (Simple User Ownership)
-- SKIPPED: biometric_auth_settings policies already created in advanced_fintech_features.sql
-- CREATE POLICY "users_manage_own_biometric_settings"
-- ON public.biometric_auth_settings
-- FOR ALL
-- TO authenticated
-- USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()))
-- WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

CREATE POLICY "users_view_own_security_audit"
ON public.security_audit_log
FOR SELECT
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

CREATE POLICY "users_manage_own_risk_profile"
ON public.ai_risk_profiles
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

CREATE POLICY "users_view_own_recommendations"
ON public.ai_investment_recommendations
FOR SELECT
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

-- SKIPPED: portfolio_rebalancing policies already created in advanced_fintech_features.sql
-- CREATE POLICY "users_view_own_rebalancing"
-- ON public.portfolio_rebalancing
-- FOR ALL
-- TO authenticated
-- USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()))
-- WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

CREATE POLICY "public_can_read_market_sentiment"
ON public.market_sentiment_analysis
FOR SELECT
TO public
USING (true);

CREATE POLICY "users_manage_own_voice_commands"
ON public.voice_command_history
FOR ALL
TO authenticated
USING (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()))
WITH CHECK (user_id = (SELECT user_id FROM public.profiles WHERE user_id = auth.uid()));

-- 12. Mock Data
DO $$
DECLARE
    existing_user_id UUID;
BEGIN
    SELECT user_id INTO existing_user_id FROM public.profiles LIMIT 1;
    
    IF existing_user_id IS NOT NULL THEN
        -- Biometric auth settings
        INSERT INTO public.biometric_auth_settings (user_id, method_type, status, device_id, success_count, is_primary_method) VALUES
            (existing_user_id, 'device_pin'::public.biometric_method_type, 'active'::public.biometric_status, 'DEVICE_001', 45, true),
            (existing_user_id, 'fingerprint'::public.biometric_method_type, 'pending_setup'::public.biometric_status, 'DEVICE_001', 0, false);
        
        -- AI risk profile
        INSERT INTO public.ai_risk_profiles (
            user_id, risk_tolerance, investment_horizon_years, monthly_income, 
            monthly_expenses, savings_goal, emergency_fund_target, financial_goals
        ) VALUES (
            existing_user_id, 
            'balanced'::public.risk_tolerance_level, 
            15, 
            5000.00, 
            3500.00, 
            50000.00, 
            20000.00,
            ARRAY['Retirement Planning', 'Home Purchase', 'Education Fund']
        );
        
        -- AI investment recommendations
        INSERT INTO public.ai_investment_recommendations (
            user_id, recommendation_type, asset_category, suggested_allocation_percentage,
            expected_return, risk_score, reasoning, priority, confidence_score
        ) VALUES
            (existing_user_id, 'Diversification', 'Index Funds', 40.00, 7.50, 4.00, 
             'Based on your balanced risk profile, we recommend 40 percent allocation to low-cost index funds for steady growth with minimal fees.', 
             'high'::public.recommendation_priority, 85.00),
            (existing_user_id, 'Growth', 'ESG Investments', 30.00, 8.50, 5.50,
             'ESG investments align with sustainable values while offering competitive returns. Consider 30 percent allocation to ESG-focused funds.',
             'medium'::public.recommendation_priority, 78.00),
            (existing_user_id, 'Stability', 'Bonds', 20.00, 4.00, 2.00,
             'Allocate 20 percent to bonds for portfolio stability and regular income generation.',
             'medium'::public.recommendation_priority, 90.00),
            (existing_user_id, 'Liquidity', 'Cash Reserve', 10.00, 2.00, 1.00,
             'Maintain 10 percent in liquid cash reserves for emergency situations and opportunities.',
             'high'::public.recommendation_priority, 95.00);
        
        -- Market sentiment
        INSERT INTO public.market_sentiment_analysis (
            sector, sentiment_score, confidence_level, ai_insights,
            data_sources, analysis_date, valid_until
        ) VALUES
            ('Technology', 72.50, 82.00, 'Tech sector showing strong growth signals with AI and cloud computing driving momentum.',
             ARRAY['Market News', 'Financial Reports', 'Social Sentiment'], CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '7 days'),
            ('Renewable Energy', 68.00, 78.00, 'Renewable energy sector experiencing steady growth with government policy support.',
             ARRAY['Industry Reports', 'Policy Analysis'], CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '7 days'),
            ('Healthcare', 65.00, 75.00, 'Healthcare sector stable with moderate growth potential and defensive characteristics.',
             ARRAY['Healthcare Analytics', 'Demographic Trends'], CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '7 days');
        
        -- Security audit log
        INSERT INTO public.security_audit_log (
            user_id, event_type, biometric_method, success, risk_score
        ) VALUES
            (existing_user_id, 'Login Attempt', 'device_pin'::public.biometric_method_type, true, 15.00),
            (existing_user_id, 'Settings Modified', 'device_pin'::public.biometric_method_type, true, 10.00);
    END IF;
END $$;