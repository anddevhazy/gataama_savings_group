-- Location: supabase/migrations/20251203180755_advanced_fintech_features.sql
-- Schema Analysis: Existing schema with ESG investment system, profiles, groups
-- Integration Type: Addition - New biometric auth and AI robo-advisory features
-- Dependencies: profiles (existing), esg_portfolios (existing)

-- 1. Types for new features
CREATE TYPE public.biometric_type AS ENUM ('fingerprint', 'face_id', 'voice', 'behavioral');
CREATE TYPE public.recommendation_confidence AS ENUM ('high', 'medium', 'low');
CREATE TYPE public.market_sentiment AS ENUM ('bullish', 'bearish', 'neutral');

-- 2. Biometric Authentication Settings Table
CREATE TABLE public.biometric_auth_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    biometric_type public.biometric_type NOT NULL,
    is_enabled BOOLEAN DEFAULT true,
    sensitivity_level INTEGER DEFAULT 5 CHECK (sensitivity_level BETWEEN 1 AND 10),
    last_used_at TIMESTAMPTZ,
    enrollment_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    device_id TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. AI Robo-Advisory Recommendations Table
CREATE TABLE public.ai_recommendations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(user_id) ON DELETE CASCADE,
    portfolio_id UUID REFERENCES public.esg_portfolios(id) ON DELETE CASCADE,
    recommendation_type TEXT NOT NULL,
    recommendation_text TEXT NOT NULL,
    confidence_level public.recommendation_confidence DEFAULT 'medium',
    expected_return_percentage NUMERIC(5,2),
    risk_score INTEGER CHECK (risk_score BETWEEN 1 AND 10),
    ai_model_version TEXT,
    is_executed BOOLEAN DEFAULT false,
    execution_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. Market Insights Table
CREATE TABLE public.market_insights (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    insight_title TEXT NOT NULL,
    insight_summary TEXT NOT NULL,
    sentiment public.market_sentiment DEFAULT 'neutral',
    affected_sectors JSONB DEFAULT '[]'::JSONB,
    confidence_score NUMERIC(3,2) CHECK (confidence_score BETWEEN 0 AND 1),
    data_sources JSONB DEFAULT '[]'::JSONB,
    published_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ
);

-- 5. Portfolio Rebalancing History
CREATE TABLE public.portfolio_rebalancing (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    portfolio_id UUID REFERENCES public.esg_portfolios(id) ON DELETE CASCADE,
    rebalancing_type TEXT,
    ai_suggested BOOLEAN DEFAULT true,
    changes_made JSONB NOT NULL,
    performance_impact NUMERIC(5,2),
    executed_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    created_by_ai BOOLEAN DEFAULT true
);

-- 6. Essential Indexes
CREATE INDEX idx_biometric_auth_user_id ON public.biometric_auth_settings(user_id);
CREATE INDEX idx_biometric_auth_type ON public.biometric_auth_settings(biometric_type);
CREATE INDEX idx_ai_recommendations_user_id ON public.ai_recommendations(user_id);
CREATE INDEX idx_ai_recommendations_portfolio_id ON public.ai_recommendations(portfolio_id);
CREATE INDEX idx_ai_recommendations_confidence ON public.ai_recommendations(confidence_level);
CREATE INDEX idx_market_insights_sentiment ON public.market_insights(sentiment);
CREATE INDEX idx_market_insights_published ON public.market_insights(published_at);
CREATE INDEX idx_portfolio_rebalancing_portfolio_id ON public.portfolio_rebalancing(portfolio_id);

-- 7. RLS Setup
ALTER TABLE public.biometric_auth_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_recommendations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.market_insights ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolio_rebalancing ENABLE ROW LEVEL SECURITY;

-- 8. RLS Policies - Using existing helper function

-- Biometric settings policies
CREATE POLICY "users_manage_own_biometric_settings"
ON public.biometric_auth_settings
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- AI recommendations policies
CREATE POLICY "users_view_own_ai_recommendations"
ON public.ai_recommendations
FOR ALL
TO authenticated
USING (user_id = public.get_user_id_from_auth())
WITH CHECK (user_id = public.get_user_id_from_auth());

-- Market insights - public read access
CREATE POLICY "public_can_read_market_insights"
ON public.market_insights
FOR SELECT
TO public
USING (true);

-- Portfolio rebalancing access through portfolio ownership
CREATE OR REPLACE FUNCTION public.can_access_rebalancing(rebalancing_portfolio_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.esg_portfolios ep
    WHERE ep.id = rebalancing_portfolio_id 
    AND ep.user_id = public.get_user_id_from_auth()
)
$$;

CREATE POLICY "users_access_own_portfolio_rebalancing"
ON public.portfolio_rebalancing
FOR ALL
TO authenticated
USING (public.can_access_rebalancing(portfolio_id))
WITH CHECK (public.can_access_rebalancing(portfolio_id));

-- 9. Mock Data
DO $$
DECLARE
    existing_user_id UUID;
    existing_portfolio_id UUID;
BEGIN
    -- Get existing user and portfolio
    SELECT user_id INTO existing_user_id FROM public.profiles LIMIT 1;
    SELECT id INTO existing_portfolio_id FROM public.esg_portfolios WHERE user_id = existing_user_id LIMIT 1;
    
    IF existing_user_id IS NOT NULL THEN
        -- Biometric settings
        INSERT INTO public.biometric_auth_settings (user_id, biometric_type, is_enabled, sensitivity_level, device_id)
        VALUES
            (existing_user_id, 'fingerprint', true, 8, 'device_001'),
            (existing_user_id, 'face_id', true, 7, 'device_001'),
            (existing_user_id, 'voice', false, 6, 'device_001');
        
        IF existing_portfolio_id IS NOT NULL THEN
            -- AI recommendations
            INSERT INTO public.ai_recommendations (user_id, portfolio_id, recommendation_type, recommendation_text, confidence_level, expected_return_percentage, risk_score, ai_model_version)
            VALUES
                (existing_user_id, existing_portfolio_id, 'Rebalancing', 'Increase allocation to renewable energy sector by 5% based on market trends', 'high', 8.5, 4, 'v2.1'),
                (existing_user_id, existing_portfolio_id, 'New Investment', 'Consider investing in CleanTech AI Solutions - strong ESG score and growth potential', 'medium', 12.3, 6, 'v2.1'),
                (existing_user_id, existing_portfolio_id, 'Risk Management', 'Diversify holdings across 3 additional sectors to reduce concentration risk', 'high', 6.2, 3, 'v2.1');
            
            -- Portfolio rebalancing history
            INSERT INTO public.portfolio_rebalancing (portfolio_id, rebalancing_type, changes_made, performance_impact)
            VALUES
                (existing_portfolio_id, 'Risk Optimization', 
                 '{"increased": ["renewable_energy"], "decreased": ["traditional_energy"], "percentage": 10}'::JSONB, 
                 5.2),
                (existing_portfolio_id, 'ESG Score Enhancement',
                 '{"added": ["social_housing"], "removed": [], "percentage": 15}'::JSONB,
                 3.8);
        END IF;
    END IF;
    
    -- Market insights (public data)
    INSERT INTO public.market_insights (insight_title, insight_summary, sentiment, affected_sectors, confidence_score, data_sources)
    VALUES
        ('Renewable Energy Surge', 
         'Global renewable energy investments up 45% YoY. Solar and wind sectors leading growth.',
         'bullish',
         '["renewable_energy", "clean_tech"]'::JSONB,
         0.92,
         '["Bloomberg", "Reuters", "IEA"]'::JSONB),
        ('ESG Investment Trends', 
         'Corporate governance standards tightening. Companies with high ESG scores outperforming market by 12%.',
         'bullish',
         '["healthcare", "education", "clean_tech"]'::JSONB,
         0.88,
         '["MSCI", "S&P Global", "Sustainalytics"]'::JSONB),
        ('Market Volatility Alert',
         'Short-term market correction expected due to regulatory changes. Defensive positioning recommended.',
         'bearish',
         '["traditional_energy", "mining"]'::JSONB,
         0.76,
         '["Goldman Sachs", "Morgan Stanley"]'::JSONB);
END $$;