-- =====================================================
-- SYNOX BANKING - ADD NEW USER (CUSTOMIZABLE SCRIPT)
-- =====================================================
-- Copy and paste this script into your Supabase SQL Editor:
-- https://supabase.com/dashboard/project/mfvjguosesclokapcaqj/sql
--
-- Simply edit the variables below under "ENTER YOUR INFORMATION HERE"
-- =====================================================

DO $$
DECLARE
    -- =====================================================
    -- 1. ENTER YOUR CUSTOM USER INFORMATION HERE:
    -- =====================================================
    v_email          TEXT := 'your_email@example.com';   -- Email address (used for Login & OTP)
    v_password       TEXT := 'YourPassword123!';         -- Password (used for Login)
    v_full_name      TEXT := 'Your Full Name';           -- User's Display Name
    v_profile_pic    TEXT := NULL;                       -- Profile image URL or Base64 (or NULL)
    v_balance        DECIMAL(15,2) := 250000.00;         -- Starting Account Balance ($)
    v_btc_holdings   DECIMAL(18,8) := 3.50000000;        -- Starting BTC Holdings
    
    -- Internal variable (do not edit)
    v_user_id        UUID;
BEGIN

    -- Insert or Update User Record in database
    INSERT INTO users (
        email,
        password_hash,
        full_name,
        profile_picture,
        balance,
        btc_holdings
    ) VALUES (
        LOWER(v_email),
        v_password,
        v_full_name,
        v_profile_pic,
        v_balance,
        v_btc_holdings
    )
    ON CONFLICT (email) DO UPDATE SET
        password_hash   = EXCLUDED.password_hash,
        full_name       = EXCLUDED.full_name,
        profile_picture = EXCLUDED.profile_picture,
        balance         = EXCLUDED.balance,
        btc_holdings    = EXCLUDED.btc_holdings,
        updated_at      = NOW()
    RETURNING id INTO v_user_id;

    -- Seed Initial Opening Balance Transaction
    IF NOT EXISTS (SELECT 1 FROM transactions WHERE user_id = v_user_id LIMIT 1) THEN
        INSERT INTO transactions (user_id, type, amount, description, transaction_date) VALUES
        (v_user_id, 'credit', v_balance, 'Initial Account Opening Deposit', NOW() - INTERVAL '1 hour'),
        (v_user_id, 'credit', 15000.00, 'Wire Transfer Deposit', NOW() - INTERVAL '2 days'),
        (v_user_id, 'debit', 750.00, 'Account Setup Fee', NOW() - INTERVAL '3 days');
    END IF;

    -- Seed Initial Notifications
    IF NOT EXISTS (SELECT 1 FROM notifications WHERE user_id = v_user_id LIMIT 1) THEN
        INSERT INTO notifications (user_id, title, description) VALUES
        (v_user_id, 'Welcome to Synox Banking', 'Your account has been created successfully.'),
        (v_user_id, 'Security Update', '2-Factor OTP Authentication is active on your profile.');
    END IF;

    RAISE NOTICE 'SUCCESS: User "%" (%) created/updated successfully with ID %!', v_full_name, v_email, v_user_id;

END $$;
