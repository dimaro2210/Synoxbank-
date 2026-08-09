// =====================================================
// SYNOX BANKING - SUPABASE CONFIGURATION
// =====================================================
// This file initializes the Supabase client and provides
// helper functions for database operations.
// =====================================================

// Prevent duplicate initialization
if (window.SynoxDB) {
    console.log('Supabase already initialized, skipping...');
} else {

    // Supabase Configuration
    const SUPABASE_URL = 'https://mfvjguosesclokapcaqj.supabase.co';
    const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1mdmpndW9zZXNjbG9rYXBjYXFqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk4NjA3MjQsImV4cCI6MjA4NTQzNjcyNH0.W4-ZtTEEGAqQxxXRKmb8f1SnuRrpDS9wMeVqiqjFisY';

    // Initialize Supabase Client
    const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

    // =====================================================
    // USER FUNCTIONS
    // =====================================================

    /**
     * Authenticate user by email and password
     * @param {string} email 
     * @param {string} password 
     * @returns {Promise<{success: boolean, user?: object, error?: string}>}
     */
    async function authenticateUser(email, password) {
        try {
            const { data, error } = await supabase
                .from('users')
                .select('*')
                .eq('email', email.toLowerCase())
                .eq('password_hash', password)
                .single();

            if (error || !data) {
                return { success: false, error: 'Invalid credentials' };
            }

            return { success: true, user: data };
        } catch (err) {
            console.error('Authentication error:', err);
            return { success: false, error: 'Authentication failed' };
        }
    }

    /**
     * Get user by ID
     * @param {string} userId 
     * @returns {Promise<object|null>}
     */
    async function getUserById(userId) {
        try {
            const { data, error } = await supabase
                .from('users')
                .select('*')
                .eq('id', userId)
                .single();

            if (error) {
                console.error('Get user error:', error);
                return null;
            }

            return data;
        } catch (err) {
            console.error('Get user error:', err);
            return null;
        }
    }

    /**
     * Update user data
     * @param {string} userId 
     * @param {object} updates 
     * @returns {Promise<boolean>}
     */
    async function updateUser(userId, updates) {
        try {
            const { error } = await supabase
                .from('users')
                .update({ ...updates, updated_at: new Date().toISOString() })
                .eq('id', userId);

            if (error) {
                console.error('Update user error:', error);
                return false;
            }

            return true;
        } catch (err) {
            console.error('Update user error:', err);
            return false;
        }
    }

    // =====================================================
    // OTP FUNCTIONS (Using Supabase Auth Email)
    // =====================================================

    /**
     * Send OTP email to user using Supabase Auth
     * @param {string} email 
     * @returns {Promise<{success: boolean, error?: string}>}
     */
    async function sendOTPEmail(email) {
        try {
            const { error } = await supabase.auth.signInWithOtp({
                email: email,
                options: {
                    shouldCreateUser: true // Auto-create user in auth system if doesn't exist
                }
            });

            if (error) {
                console.error('Send OTP error:', error);
                return { success: false, error: error.message || 'Failed to send OTP' };
            }

            return { success: true };
        } catch (err) {
            console.error('Send OTP error:', err);
            return { success: false, error: 'Failed to send OTP email' };
        }
    }

    /**
     * Verify OTP code using Supabase Auth
     * @param {string} email 
     * @param {string} code 
     * @returns {Promise<{success: boolean, error?: string}>}
     */
    async function verifyOTPCode(email, code) {
        try {
            const { data, error } = await supabase.auth.verifyOtp({
                email: email,
                token: code,
                type: 'email'
            });

            if (error) {
                console.error('OTP verification error:', error);
                return { success: false, error: error.message || 'Invalid or expired OTP code' };
            }

            return { success: true, session: data.session };
        } catch (err) {
            console.error('OTP verification error:', err);
            return { success: false, error: 'OTP verification failed' };
        }
    }

    // =====================================================
    // COT FUNCTIONS (Using Supabase Auth Email for Transfer Verification)
    // =====================================================

    /**
     * Send COT email to user using Supabase Auth
     * This triggers a new OTP email that serves as COT for transfers
     * @param {string} email 
     * @returns {Promise<{success: boolean, error?: string}>}
     */
    async function sendCOTEmail(email) {
        try {
            // We use the same signInWithOtp mechanism for COT
            // Since user is already logged in, this just sends a new verification code
            const { error } = await supabase.auth.signInWithOtp({
                email: email,
                options: {
                    shouldCreateUser: false // User should already exist
                }
            });

            if (error) {
                console.error('Send COT error:', error);
                return { success: false, error: error.message || 'Failed to send COT' };
            }

            return { success: true };
        } catch (err) {
            console.error('Send COT error:', err);
            return { success: false, error: 'Failed to send COT email' };
        }
    }

    /**
     * Verify COT code using Supabase Auth
     * @param {string} email 
     * @param {string} code 
     * @returns {Promise<{success: boolean, error?: string}>}
     */
    async function verifyCOTCode(email, code) {
        try {
            const { data, error } = await supabase.auth.verifyOtp({
                email: email,
                token: code,
                type: 'email'
            });

            if (error) {
                console.error('COT verification error:', error);
                return { success: false, error: error.message || 'Invalid or expired COT code' };
            }

            return { success: true, session: data.session };
        } catch (err) {
            console.error('COT verification error:', err);
            return { success: false, error: 'COT verification failed' };
        }
    }

    // =====================================================
    // TRANSACTION FUNCTIONS
    // =====================================================

    /**
     * Get transactions for user
     * @param {string} userId 
     * @param {number} limit 
     * @returns {Promise<Array>}
     */
    async function getTransactions(userId, limit = 50) {
        try {
            const { data, error } = await supabase
                .from('transactions')
                .select('*')
                .eq('user_id', userId)
                .order('transaction_date', { ascending: false })
                .limit(limit);

            if (error) {
                console.error('Get transactions error:', error);
                return [];
            }

            return data || [];
        } catch (err) {
            console.error('Get transactions error:', err);
            return [];
        }
    }

    /**
     * Add new transaction
     * @param {string} userId 
     * @param {string} type - 'credit' or 'debit'
     * @param {number} amount 
     * @param {string} description 
     * @returns {Promise<object|null>}
     */
    async function addTransaction(userId, type, amount, description) {
        try {
            const { data, error } = await supabase
                .from('transactions')
                .insert({
                    user_id: userId,
                    type: type,
                    amount: amount,
                    description: description,
                    transaction_date: new Date().toISOString()
                })
                .select()
                .single();

            if (error) {
                console.error('Add transaction error:', error);
                return null;
            }

            return data;
        } catch (err) {
            console.error('Add transaction error:', err);
            return null;
        }
    }

    // =====================================================
    // NOTIFICATION FUNCTIONS
    // =====================================================

    /**
     * Get notifications for user
     * @param {string} userId 
     * @param {number} limit 
     * @returns {Promise<Array>}
     */
    async function getNotifications(userId, limit = 20) {
        try {
            const { data, error } = await supabase
                .from('notifications')
                .select('*')
                .eq('user_id', userId)
                .order('created_at', { ascending: false })
                .limit(limit);

            if (error) {
                console.error('Get notifications error:', error);
                return [];
            }

            return data || [];
        } catch (err) {
            console.error('Get notifications error:', err);
            return [];
        }
    }

    /**
     * Add new notification
     * @param {string} userId 
     * @param {string} title 
     * @param {string} description 
     * @returns {Promise<object|null>}
     */
    async function addNotification(userId, title, description) {
        try {
            const { data, error } = await supabase
                .from('notifications')
                .insert({
                    user_id: userId,
                    title: title,
                    description: description
                })
                .select()
                .single();

            if (error) {
                console.error('Add notification error:', error);
                return null;
            }

            return data;
        } catch (err) {
            console.error('Add notification error:', err);
            return null;
        }
    }

    /**
     * Mark all notifications as read
     * @param {string} userId 
     * @returns {Promise<boolean>}
     */
    async function markNotificationsRead(userId) {
        try {
            const { error } = await supabase
                .from('notifications')
                .update({ is_read: true })
                .eq('user_id', userId)
                .eq('is_read', false);

            if (error) {
                console.error('Mark notifications read error:', error);
                return false;
            }

            return true;
        } catch (err) {
            console.error('Mark notifications read error:', err);
            return false;
        }
    }

    // =====================================================
    // REGISTRATION FUNCTIONS
    // =====================================================

    /**
     * Register a new user
     * @param {string} fullName
     * @param {string} email
     * @param {string} password
     * @returns {Promise<{success: boolean, user?: object, error?: string}>}
     */
    async function registerUser(fullName, email, password) {
        try {
            const lowerEmail = email.toLowerCase();

            // Check if email already exists
            const { data: existing } = await supabase
                .from('users')
                .select('id')
                .eq('email', lowerEmail)
                .single();

            if (existing) {
                return { success: false, error: 'An account with this email already exists.' };
            }

            // Insert new user
            const { data: newUser, error: insertError } = await supabase
                .from('users')
                .insert({
                    email: lowerEmail,
                    password_hash: password,
                    full_name: fullName,
                    balance: 0.00,
                    btc_holdings: 0.00
                })
                .select()
                .single();

            if (insertError || !newUser) {
                console.error('Register user error:', insertError);
                return { success: false, error: 'Failed to create account. Please try again.' };
            }

            // Seed welcome notifications
            await supabase.from('notifications').insert([
                {
                    user_id: newUser.id,
                    title: 'Welcome to Synox Banking',
                    description: 'Your account has been created successfully. Enjoy premium secure banking!'
                },
                {
                    user_id: newUser.id,
                    title: 'Security Update',
                    description: '2-Factor OTP Authentication is now active on your account.'
                }
            ]);

            return { success: true, user: newUser };
        } catch (err) {
            console.error('Register user error:', err);
            return { success: false, error: 'Registration failed. Please try again.' };
        }
    }

    // =====================================================
    // ADMIN FUNCTIONS
    // =====================================================

    /**
     * Get all users (admin only)
     * @returns {Promise<Array>}
     */
    async function getAllUsers() {
        try {
            const { data, error } = await supabase
                .from('users')
                .select('id, email, full_name, balance, btc_holdings, created_at')
                .order('created_at', { ascending: false });

            if (error) {
                console.error('Get all users error:', error);
                return [];
            }

            return data || [];
        } catch (err) {
            console.error('Get all users error:', err);
            return [];
        }
    }

    /**
     * Update a user's balance (admin action)
     * @param {string} userId
     * @param {number} newBalance  - new fiat balance in USD
     * @param {number} newBtc      - new BTC holdings
     * @param {string} adminNote   - description for the transaction log
     * @returns {Promise<{success: boolean, error?: string}>}
     */
    async function updateUserBalance(userId, newBalance, newBtc, adminNote) {
        try {
            // Fetch current user to calculate delta
            const { data: currentUser, error: fetchError } = await supabase
                .from('users')
                .select('balance, btc_holdings, email')
                .eq('id', userId)
                .single();

            if (fetchError || !currentUser) {
                return { success: false, error: 'User not found.' };
            }

            const oldBalance = parseFloat(currentUser.balance) || 0;
            const delta = newBalance - oldBalance;

            // Update user record
            const { error: updateError } = await supabase
                .from('users')
                .update({
                    balance: newBalance,
                    btc_holdings: newBtc,
                    updated_at: new Date().toISOString()
                })
                .eq('id', userId);

            if (updateError) {
                console.error('Update balance error:', updateError);
                return { success: false, error: 'Failed to update balance.' };
            }

            // Log transaction if balance changed
            if (delta !== 0) {
                const txType = delta > 0 ? 'credit' : 'debit';
                const txAmount = Math.abs(delta);
                const txDesc = adminNote || (delta > 0 ? 'Account Credit Deposit' : 'Account Debit Adjustment');

                await supabase.from('transactions').insert({
                    user_id: userId,
                    type: txType,
                    amount: txAmount,
                    description: txDesc,
                    transaction_date: new Date().toISOString()
                });

                // Send notification to user without mentioning 'Admin'
                await supabase.from('notifications').insert({
                    user_id: userId,
                    title: delta > 0 ? 'Funds Credited' : 'Account Adjustment',
                    description: `${delta > 0 ? 'A deposit of' : 'A debit of'} $${Math.abs(delta).toLocaleString('en-US', { minimumFractionDigits: 2 })} has been processed. Memo: ${txDesc}.`
                });
            }

            return { success: true };
        } catch (err) {
            console.error('Update balance error:', err);
            return { success: false, error: 'Balance update failed.' };
        }
    }

    /**
     * Add a custom transaction entry for a user (admin action)
     * @param {string} userId
     * @param {object} options - { type: 'credit'|'debit', amount: number, description: string, transactionDate?: string, updateBalance?: boolean }
     * @returns {Promise<{success: boolean, transaction?: object, error?: string}>}
     */
    async function addAdminTransaction(userId, { type, amount, description, transactionDate, updateBalance }) {
        try {
            const txType = type === 'debit' ? 'debit' : 'credit';
            const txAmount = parseFloat(amount);
            const txDate = transactionDate ? new Date(transactionDate).toISOString() : new Date().toISOString();
            const txDesc = description || (txType === 'credit' ? 'Wire Transfer Deposit' : 'Interbank Transfer');

            if (isNaN(txAmount) || txAmount <= 0) {
                return { success: false, error: 'Invalid transaction amount.' };
            }

            // Insert transaction record
            const { data: newTx, error: txError } = await supabase
                .from('transactions')
                .insert({
                    user_id: userId,
                    type: txType,
                    amount: txAmount,
                    description: txDesc,
                    transaction_date: txDate
                })
                .select()
                .single();

            if (txError) {
                console.error('Add admin transaction error:', txError);
                return { success: false, error: 'Failed to insert transaction.' };
            }

            // If updateBalance is true, update user's live balance
            if (updateBalance) {
                const { data: user } = await supabase
                    .from('users')
                    .select('balance')
                    .eq('id', userId)
                    .single();

                if (user) {
                    const currentBal = parseFloat(user.balance) || 0;
                    const newBal = txType === 'credit' ? currentBal + txAmount : Math.max(0, currentBal - txAmount);

                    await supabase
                        .from('users')
                        .update({ balance: newBal, updated_at: new Date().toISOString() })
                        .eq('id', userId);
                }
            }

            // Add clean user notification (no Admin wording)
            const notifTitle = txType === 'credit' ? 'Money Received' : 'Transaction Completed';
            const notifDesc = `${txType === 'credit' ? 'Received' : 'Sent'} $${txAmount.toLocaleString('en-US', { minimumFractionDigits: 2 })} - ${txDesc}`;

            await supabase.from('notifications').insert({
                user_id: userId,
                title: notifTitle,
                description: notifDesc
            });

            return { success: true, transaction: newTx };
        } catch (err) {
            console.error('Add admin transaction error:', err);
            return { success: false, error: 'Failed to add transaction.' };
        }
    }

    // Export for use in other scripts
    window.SynoxDB = {
        supabase,
        authenticateUser,
        getUserById,
        updateUser,
        sendOTPEmail,
        verifyOTPCode,
        sendCOTEmail,
        verifyCOTCode,
        getTransactions,
        addTransaction,
        getNotifications,
        addNotification,
        markNotificationsRead,
        registerUser,
        getAllUsers,
        updateUserBalance,
        addAdminTransaction
    };

    console.log('Supabase client initialized successfully');

} // End of guard pattern
