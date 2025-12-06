-- Security & Compliance Hub Migration
-- Module: Security, Authentication, Compliance, Blockchain Integration
-- Timestamp: 2025-12-03 17:39:45

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================================
-- TYPES
-- =====================================================

-- Authentication method types
CREATE TYPE auth_method_type AS ENUM (
  'biometric_face',
  'biometric_fingerprint', 
  'biometric_voice',
  'mfa_sms',
  'mfa_authenticator',
  'mfa_email',
  'mfa_hardware_key'
);

-- Compliance standard types
CREATE TYPE compliance_standard AS ENUM (
  'GDPR',
  'PCI_DSS',
  'AML',
  'KYC',
  'SOC2',
  'ISO27001'
);

-- Blockchain network types
CREATE TYPE blockchain_network AS ENUM (
  'ethereum',
  'binance_smart_chain',
  'polygon',
  'bitcoin',
  'solana'
);

-- =====================================================
-- TABLES
-- =====================================================

-- User authentication settings
CREATE TABLE IF NOT EXISTS user_auth_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  auth_method auth_method_type NOT NULL,
  is_enabled BOOLEAN DEFAULT false,
  is_primary BOOLEAN DEFAULT false,
  enrolled_at TIMESTAMPTZ DEFAULT NOW(),
  last_used_at TIMESTAMPTZ,
  backup_pin_hash TEXT,
  device_info JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, auth_method)
);

-- Compliance tracking
CREATE TABLE IF NOT EXISTS user_compliance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  standard compliance_standard NOT NULL,
  is_compliant BOOLEAN DEFAULT false,
  compliance_score INTEGER CHECK (compliance_score >= 0 AND compliance_score <= 100),
  last_audit_date TIMESTAMPTZ,
  next_audit_date TIMESTAMPTZ,
  certification_data JSONB DEFAULT '{}',
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, standard)
);

-- GDPR consent management
CREATE TABLE IF NOT EXISTS gdpr_consents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  consent_type TEXT NOT NULL,
  is_granted BOOLEAN DEFAULT false,
  granted_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Blockchain wallets
CREATE TABLE IF NOT EXISTS blockchain_wallets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  network blockchain_network NOT NULL,
  wallet_address TEXT NOT NULL,
  wallet_name TEXT,
  is_primary BOOLEAN DEFAULT false,
  balance_usd DECIMAL(20, 2) DEFAULT 0,
  last_sync_at TIMESTAMPTZ,
  encrypted_private_key TEXT,
  is_hardware_wallet BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, wallet_address)
);

-- Blockchain transactions
CREATE TABLE IF NOT EXISTS blockchain_transactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  wallet_id UUID NOT NULL REFERENCES blockchain_wallets(id) ON DELETE CASCADE,
  transaction_hash TEXT NOT NULL UNIQUE,
  transaction_type TEXT NOT NULL, -- 'send', 'receive', 'swap', 'stake'
  amount DECIMAL(20, 8) NOT NULL,
  currency TEXT NOT NULL,
  from_address TEXT NOT NULL,
  to_address TEXT NOT NULL,
  gas_fee DECIMAL(20, 8),
  status TEXT DEFAULT 'pending', -- 'pending', 'confirmed', 'failed'
  block_number BIGINT,
  timestamp TIMESTAMPTZ DEFAULT NOW(),
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- AI chatbot conversations
CREATE TABLE IF NOT EXISTS ai_conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  conversation_title TEXT,
  started_at TIMESTAMPTZ DEFAULT NOW(),
  last_message_at TIMESTAMPTZ DEFAULT NOW(),
  message_count INTEGER DEFAULT 0,
  is_archived BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- AI chatbot messages
CREATE TABLE IF NOT EXISTS ai_messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID NOT NULL REFERENCES ai_conversations(id) ON DELETE CASCADE,
  message_text TEXT NOT NULL,
  is_user_message BOOLEAN NOT NULL,
  intent_detected TEXT,
  response_time_ms INTEGER,
  sentiment_score DECIMAL(3, 2),
  timestamp TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Regulatory reports
CREATE TABLE IF NOT EXISTS regulatory_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  report_type TEXT NOT NULL,
  reporting_period_start DATE NOT NULL,
  reporting_period_end DATE NOT NULL,
  generated_at TIMESTAMPTZ DEFAULT NOW(),
  report_data JSONB NOT NULL DEFAULT '{}',
  file_path TEXT,
  is_exported BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Audit trails
CREATE TABLE IF NOT EXISTS audit_trails (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  action_type TEXT NOT NULL,
  resource_type TEXT NOT NULL,
  resource_id UUID,
  old_values JSONB,
  new_values JSONB,
  ip_address TEXT,
  user_agent TEXT,
  timestamp TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =====================================================
-- INDEXES
-- =====================================================

CREATE INDEX idx_user_auth_settings_user ON user_auth_settings(user_id);
CREATE INDEX idx_user_auth_settings_method ON user_auth_settings(auth_method);
CREATE INDEX idx_user_compliance_user ON user_compliance(user_id);
CREATE INDEX idx_user_compliance_standard ON user_compliance(standard);
CREATE INDEX idx_gdpr_consents_user ON gdpr_consents(user_id);
CREATE INDEX idx_blockchain_wallets_user ON blockchain_wallets(user_id);
CREATE INDEX idx_blockchain_wallets_address ON blockchain_wallets(wallet_address);
CREATE INDEX idx_blockchain_transactions_wallet ON blockchain_transactions(wallet_id);
CREATE INDEX idx_blockchain_transactions_hash ON blockchain_transactions(transaction_hash);
CREATE INDEX idx_ai_conversations_user ON ai_conversations(user_id);
CREATE INDEX idx_ai_messages_conversation ON ai_messages(conversation_id);
CREATE INDEX idx_regulatory_reports_user ON regulatory_reports(user_id);
CREATE INDEX idx_audit_trails_user ON audit_trails(user_id);
CREATE INDEX idx_audit_trails_timestamp ON audit_trails(timestamp);

-- =====================================================
-- ROW LEVEL SECURITY (RLS)
-- =====================================================

ALTER TABLE user_auth_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_compliance ENABLE ROW LEVEL SECURITY;
ALTER TABLE gdpr_consents ENABLE ROW LEVEL SECURITY;
ALTER TABLE blockchain_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE blockchain_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE regulatory_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_trails ENABLE ROW LEVEL SECURITY;

-- Policies for user_auth_settings
CREATE POLICY "Users can view own auth settings"
  ON user_auth_settings FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own auth settings"
  ON user_auth_settings FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own auth settings"
  ON user_auth_settings FOR UPDATE
  USING (auth.uid() = user_id);

-- Policies for user_compliance
CREATE POLICY "Users can view own compliance"
  ON user_compliance FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own compliance"
  ON user_compliance FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own compliance"
  ON user_compliance FOR UPDATE
  USING (auth.uid() = user_id);

-- Policies for gdpr_consents
CREATE POLICY "Users can view own GDPR consents"
  ON gdpr_consents FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own GDPR consents"
  ON gdpr_consents FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own GDPR consents"
  ON gdpr_consents FOR UPDATE
  USING (auth.uid() = user_id);

-- Policies for blockchain_wallets
CREATE POLICY "Users can view own wallets"
  ON blockchain_wallets FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own wallets"
  ON blockchain_wallets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own wallets"
  ON blockchain_wallets FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own wallets"
  ON blockchain_wallets FOR DELETE
  USING (auth.uid() = user_id);

-- Policies for blockchain_transactions
CREATE POLICY "Users can view own transactions"
  ON blockchain_transactions FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM blockchain_wallets
      WHERE blockchain_wallets.id = blockchain_transactions.wallet_id
      AND blockchain_wallets.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert own transactions"
  ON blockchain_transactions FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM blockchain_wallets
      WHERE blockchain_wallets.id = wallet_id
      AND blockchain_wallets.user_id = auth.uid()
    )
  );

-- Policies for ai_conversations
CREATE POLICY "Users can view own conversations"
  ON ai_conversations FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own conversations"
  ON ai_conversations FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own conversations"
  ON ai_conversations FOR UPDATE
  USING (auth.uid() = user_id);

-- Policies for ai_messages
CREATE POLICY "Users can view own messages"
  ON ai_messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM ai_conversations
      WHERE ai_conversations.id = ai_messages.conversation_id
      AND ai_conversations.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can insert own messages"
  ON ai_messages FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM ai_conversations
      WHERE ai_conversations.id = conversation_id
      AND ai_conversations.user_id = auth.uid()
    )
  );

-- Policies for regulatory_reports
CREATE POLICY "Users can view own reports"
  ON regulatory_reports FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own reports"
  ON regulatory_reports FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policies for audit_trails
CREATE POLICY "Users can view own audit trails"
  ON audit_trails FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own audit trails"
  ON audit_trails FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- =====================================================
-- FUNCTIONS
-- =====================================================

-- Function to update compliance score
CREATE OR REPLACE FUNCTION update_compliance_score(
  p_user_id UUID,
  p_standard compliance_standard
) RETURNS INTEGER AS $$
DECLARE
  v_score INTEGER := 0;
  v_consents_count INTEGER;
  v_auth_methods_count INTEGER;
BEGIN
  -- Calculate score based on various factors
  SELECT COUNT(*) INTO v_consents_count
  FROM gdpr_consents
  WHERE user_id = p_user_id AND is_granted = true;
  
  SELECT COUNT(*) INTO v_auth_methods_count
  FROM user_auth_settings
  WHERE user_id = p_user_id AND is_enabled = true;
  
  v_score := LEAST(100, (v_consents_count * 20) + (v_auth_methods_count * 15));
  
  -- Update compliance record
  UPDATE user_compliance
  SET compliance_score = v_score,
      is_compliant = (v_score >= 70),
      updated_at = NOW()
  WHERE user_id = p_user_id AND standard = p_standard;
  
  RETURN v_score;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to log audit trail
CREATE OR REPLACE FUNCTION log_audit_trail() RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO audit_trails (
    user_id,
    action_type,
    resource_type,
    resource_id,
    old_values,
    new_values,
    timestamp
  ) VALUES (
    COALESCE(NEW.user_id, OLD.user_id),
    TG_OP,
    TG_TABLE_NAME,
    COALESCE(NEW.id, OLD.id),
    CASE WHEN TG_OP = 'DELETE' THEN row_to_json(OLD) ELSE NULL END,
    CASE WHEN TG_OP != 'DELETE' THEN row_to_json(NEW) ELSE NULL END,
    NOW()
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Audit triggers for sensitive tables
CREATE TRIGGER audit_auth_settings
  AFTER INSERT OR UPDATE OR DELETE ON user_auth_settings
  FOR EACH ROW EXECUTE FUNCTION log_audit_trail();

CREATE TRIGGER audit_blockchain_wallets
  AFTER INSERT OR UPDATE OR DELETE ON blockchain_wallets
  FOR EACH ROW EXECUTE FUNCTION log_audit_trail();

CREATE TRIGGER audit_gdpr_consents
  AFTER INSERT OR UPDATE OR DELETE ON gdpr_consents
  FOR EACH ROW EXECUTE FUNCTION log_audit_trail();

-- Updated_at triggers
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_auth_settings_updated_at
  BEFORE UPDATE ON user_auth_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_compliance_updated_at
  BEFORE UPDATE ON user_compliance
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_gdpr_consents_updated_at
  BEFORE UPDATE ON gdpr_consents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_blockchain_wallets_updated_at
  BEFORE UPDATE ON blockchain_wallets
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();