-- =====================================================
-- SYNOX BANKING - SUPABASE DATABASE SCHEMA
-- =====================================================
-- Run this entire script in your Supabase SQL Editor
-- Dashboard: https://supabase.com/dashboard/project/mfvjguosesclokapcaqj/sql
-- =====================================================

-- =====================================================
-- 1. USERS TABLE
-- Stores user profile and account information
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL DEFAULT 'User',
    profile_picture TEXT, -- Base64 encoded or URL
    balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    btc_holdings DECIMAL(18, 8) NOT NULL DEFAULT 0.00000000,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 2. TRANSACTIONS TABLE
-- Stores all transaction history
-- =====================================================
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(10) NOT NULL CHECK (type IN ('credit', 'debit')),
    amount DECIMAL(15, 2) NOT NULL,
    description TEXT NOT NULL,
    transaction_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 3. NOTIFICATIONS TABLE
-- Stores user notifications
-- =====================================================
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- NOTE: OTP and COT codes are handled by Supabase Auth
-- The otp_codes and cot_codes tables are no longer needed
-- Supabase Auth sends emails automatically!
-- =====================================================

-- =====================================================
-- INDEXES FOR BETTER PERFORMANCE
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_transactions_user_id ON transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(transaction_date DESC);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_created ON notifications(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

-- =====================================================
-- SEED DATA - DEFAULT USER (LUCAS RODRIGUEZ)
-- =====================================================
INSERT INTO users (email, password_hash, full_name, balance, btc_holdings)
VALUES (
    'oziegbedavid43@gmail.com',
    'Lucas@768',
    'Lucas Rodriguez',
    4250500.00,
    12.50000000
) ON CONFLICT (email) DO UPDATE SET
    balance = EXCLUDED.balance,
    btc_holdings = EXCLUDED.btc_holdings,
    full_name = EXCLUDED.full_name;

-- =====================================================
-- SEED TRANSACTION HISTORY
-- =====================================================
DO $$
DECLARE
    lucas_id UUID;
BEGIN
    -- Get the user ID
    SELECT id INTO lucas_id FROM users WHERE email = 'oziegbedavid43@gmail.com';
    
    -- Only insert if no transactions exist (avoids duplicates on re-run)
    IF NOT EXISTS (SELECT 1 FROM transactions WHERE user_id = lucas_id LIMIT 1) THEN
        -- Insert seed transaction history
        INSERT INTO transactions (user_id, type, amount, description, transaction_date) VALUES
        (lucas_id, 'credit', 85000.00, 'Wire Transfer - Client Payment', NOW() - INTERVAL '1 day'),
        (lucas_id, 'debit', 2450.00, 'Property Tax Payment', NOW() - INTERVAL '2 days'),
        (lucas_id, 'credit', 125000.00, 'Investment Returns - Q4', NOW() - INTERVAL '3 days'),
        (lucas_id, 'debit', 3200.00, 'Insurance Premium', NOW() - INTERVAL '4 days'),
        (lucas_id, 'debit', 890.00, 'Electric Company', NOW() - INTERVAL '5 days'),
        (lucas_id, 'credit', 50000.00, 'Dividend Payment', NOW() - INTERVAL '6 days'),
        (lucas_id, 'debit', 1250.00, 'Amazon Business', NOW() - INTERVAL '7 days'),
        (lucas_id, 'credit', 200000.00, 'Salary Deposit - Executive', NOW() - INTERVAL '8 days'),
        (lucas_id, 'debit', 5800.00, 'Amex Platinum Payment', NOW() - INTERVAL '11 days'),
        (lucas_id, 'debit', 420.00, 'Subscription Services', NOW() - INTERVAL '13 days'),
        (lucas_id, 'credit', 15000.00, 'Consulting Fee', NOW() - INTERVAL '16 days'),
        (lucas_id, 'debit', 7500.00, 'Contractor Payment', NOW() - INTERVAL '19 days'),
        (lucas_id, 'credit', 95000.00, 'Stock Sale Proceeds', NOW() - INTERVAL '21 days'),
        (lucas_id, 'debit', 2100.00, 'Travel Expenses', NOW() - INTERVAL '23 days'),
        (lucas_id, 'credit', 175000.00, 'Bonus Payment', NOW() - INTERVAL '26 days'),
        (lucas_id, 'debit', 12000.00, 'Home Renovation', NOW() - INTERVAL '29 days');
        
        RAISE NOTICE 'Transaction history seeded successfully!';
    ELSE
        RAISE NOTICE 'Transactions already exist, skipping seed.';
    END IF;
    
    -- Seed notifications
    IF NOT EXISTS (SELECT 1 FROM notifications WHERE user_id = lucas_id LIMIT 1) THEN
        INSERT INTO notifications (user_id, title, description) VALUES
        (lucas_id, 'Welcome to Synox Banking', 'Your account has been set up successfully. Enjoy secure banking!'),
        (lucas_id, 'Security Update', 'We have enhanced our security features. Your account is protected with 256-bit encryption.'),
        (lucas_id, 'New Feature Available', 'International wire transfers are now available in your dashboard.');
        
        RAISE NOTICE 'Notifications seeded successfully!';
    END IF;
    
END $$;

-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =====================================================
-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist (for re-running script)
DROP POLICY IF EXISTS "Allow public read on users" ON users;
DROP POLICY IF EXISTS "Allow public update on users" ON users;
DROP POLICY IF EXISTS "Allow public read on transactions" ON transactions;
DROP POLICY IF EXISTS "Allow public insert on transactions" ON transactions;
DROP POLICY IF EXISTS "Allow public read on notifications" ON notifications;
DROP POLICY IF EXISTS "Allow public insert on notifications" ON notifications;
DROP POLICY IF EXISTS "Allow public update on notifications" ON notifications;

-- Create policies for public access (for demo purposes)
-- In production, use Supabase Auth and proper policies
CREATE POLICY "Allow public read on users" ON users FOR SELECT USING (true);
CREATE POLICY "Allow public update on users" ON users FOR UPDATE USING (true);
CREATE POLICY "Allow public read on transactions" ON transactions FOR SELECT USING (true);
CREATE POLICY "Allow public insert on transactions" ON transactions FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public read on notifications" ON notifications FOR SELECT USING (true);
CREATE POLICY "Allow public insert on notifications" ON notifications FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update on notifications" ON notifications FOR UPDATE USING (true);

-- =====================================================
-- VERIFICATION: Check your data
-- =====================================================
-- Uncomment and run these to verify:
-- SELECT * FROM users;
-- SELECT * FROM transactions ORDER BY transaction_date DESC;
-- SELECT * FROM notifications;

-- =====================================================
-- SUCCESS MESSAGE
-- =====================================================
DO $$
BEGIN
    RAISE NOTICE '=====================================================';
    RAISE NOTICE 'SYNOX BANKING SCHEMA CREATED SUCCESSFULLY!';
    RAISE NOTICE '=====================================================';
    RAISE NOTICE 'User: oziegbedavid43@gmail.com';
    RAISE NOTICE 'Password: Lucas@768';
    RAISE NOTICE '';
    RAISE NOTICE 'OTP/COT codes are sent via Supabase Auth email.';
    RAISE NOTICE 'Configure email templates in: Authentication > Email Templates';
    RAISE NOTICE '=====================================================';
END $$;
