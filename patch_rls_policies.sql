-- =====================================================
-- SYNOX BANKING - REQUIRED PATCH SQL
-- =====================================================
-- Run this in your Supabase SQL Editor:
-- https://supabase.com/dashboard/project/mfvjguosesclokapcaqj/sql
--
-- WHY: The original schema was missing an INSERT policy
-- on the 'users' table. Without this, new user sign-ups
-- from signup.html will be blocked by Row Level Security.
-- =====================================================

-- Step 1: Add missing INSERT policy on users table
-- (allows signup.html to create new user accounts)
DROP POLICY IF EXISTS "Allow public insert on users" ON users;
CREATE POLICY "Allow public insert on users"
    ON users FOR INSERT
    WITH CHECK (true);

-- Step 2: Add missing DELETE policy on notifications
-- (allows future cleanup of notifications if needed)
DROP POLICY IF EXISTS "Allow public delete on notifications" ON notifications;
CREATE POLICY "Allow public delete on notifications"
    ON notifications FOR DELETE
    USING (true);

-- =====================================================
-- VERIFY: Check all current policies are in place
-- =====================================================
SELECT
    schemaname,
    tablename,
    policyname,
    cmd AS operation,
    permissive
FROM pg_policies
WHERE tablename IN ('users', 'transactions', 'notifications')
ORDER BY tablename, cmd;

-- =====================================================
-- EXPECTED OUTPUT: You should see these policies:
-- users        → SELECT  (Allow public read on users)
-- users        → UPDATE  (Allow public update on users)
-- users        → INSERT  (Allow public insert on users)   ← NEW
-- transactions → SELECT  (Allow public read on transactions)
-- transactions → INSERT  (Allow public insert on transactions)
-- notifications→ SELECT  (Allow public read on notifications)
-- notifications→ INSERT  (Allow public insert on notifications)
-- notifications→ UPDATE  (Allow public update on notifications)
-- notifications→ DELETE  (Allow public delete on notifications) ← NEW
-- =====================================================
