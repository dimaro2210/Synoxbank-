import re
import os
import base64

ROOT_DIR = r"C:\Users\David\Desktop\Banking site"
DASHBOARD_PATH = os.path.join(ROOT_DIR, "dashboard.html")
OUTPUT_PATH = os.path.join(ROOT_DIR, "Dashboard_SingleFile.html")

def get_base64_data_uri(filepath):
    if not os.path.exists(filepath):
        print(f"File not found: {filepath}")
        return ""
    ext = os.path.splitext(filepath)[1].lower()
    mime_map = {
        '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg',
        '.webp': 'image/webp', '.svg': 'image/svg+xml', '.gif': 'image/gif'
    }
    mime = mime_map.get(ext, 'application/octet-stream')
    with open(filepath, 'rb') as f:
        b64 = base64.b64encode(f.read()).decode('utf-8')
    return f"data:{mime};base64,{b64}"

def main():
    print("Reading dashboard.html...")
    with open(DASHBOARD_PATH, "r", encoding="utf-8") as f:
        content = f.read()

    # 1. Inline CSS
    print("Inlining CSS...")
    def replace_css(match):
        css_path = os.path.join(ROOT_DIR, match.group(1))
        if os.path.exists(css_path):
            with open(css_path, "r", encoding="utf-8") as f:
                css_content = f.read()
            return f'<style>\n/* Inline {match.group(1)} */\n{css_content}\n</style>'
        else:
            print(f"CSS not found: {css_path}")
            return match.group(0)
    
    content = re.sub(r'<link rel="stylesheet" href="(css/[^"]+)">', replace_css, content)

    # 2. Inline Local JS (except supabase config)
    print("Inlining JS...")
    def replace_js(match):
        js_path = os.path.join(ROOT_DIR, match.group(1))
        if "supabase-config.js" in js_path:
            return "" # drop it
        if os.path.exists(js_path):
            with open(js_path, "r", encoding="utf-8") as f:
                js_content = f.read()
            return f'<script>\n// Inline {match.group(1)}\n{js_content}\n</script>'
        else:
            print(f"JS not found: {js_path}")
            return match.group(0)
            
    content = re.sub(r'<script src="(js/[^"]+)"></script>', replace_js, content)

    # 3. Drop Supabase CDN script
    content = re.sub(r'<script src="https://cdn\.jsdelivr\.net/npm/@supabase/supabase-js@2"></script>', "", content)
    content = re.sub(r'<!-- Supabase JS SDK -->', "", content)
    content = re.sub(r'<!-- Supabase Config -->', "", content)

    # 4. Convert Images
    print("Converting Images...")
    images_to_replace = [
        "images/LOGO-removebg-preview.png",
        "NEW PROFILE.jpeg",
        "images/US.png",
        "images/UK.png",
        "images/EU.png"
    ]
    # Dynamically find any images/ files
    image_matches = re.findall(r'src="(images/[^"]+)"', content)
    images_to_replace.extend(image_matches)
    images_to_replace = list(set(images_to_replace))
    
    for img_path in images_to_replace:
        full_path = os.path.join(ROOT_DIR, img_path)
        if os.path.exists(full_path):
            b64_uri = get_base64_data_uri(full_path)
            content = content.replace(img_path, b64_uri)
            print(f"Encoded {img_path}")

    # 5. Replace Logic Engine
    print("Replacing Logic Engine...")
    logic_pattern = re.compile(r'// --- LOGIC ENGINE \(SUPABASE INTEGRATED\) ---.*?(?=\s*// --- UI UTILS ---)', re.DOTALL)
    
    local_storage_logic = """// --- LOGIC ENGINE (LOCALSTORAGE) ---

        // Config & State
        const PRICES = { BTC: 98450.00 }; // Bitcoin only
        let txDisplayCount = 10; // Show more by default
        
        // Mock state initialization
        const defaultState = {
            balance: 142500.50,
            btc: 0.125,
            transactions: [
                {
                    type: 'credit',
                    amount: 5000,
                    desc: 'Incoming Transfer - Salary',
                    date: new Date(Date.now() - 86400000).toISOString() // 1 day ago
                },
                {
                    type: 'debit',
                    amount: 250,
                    desc: 'Amazon Purchase',
                    date: new Date(Date.now() - 172800000).toISOString() // 2 days ago
                },
                {
                    type: 'debit',
                    amount: 1200,
                    desc: 'Rent Payment',
                    date: new Date(Date.now() - 432000000).toISOString() // 5 days ago
                }
            ],
            profilePic: null,
            notifications: [
                {
                    title: 'Welcome to Synox',
                    message: 'Your account has been fully activated.',
                    date: new Date().toISOString(),
                    read: false
                }
            ],
            hasUnread: true,
            fullName: 'Lucas Rodriguez'
        };

        let s = JSON.parse(localStorage.getItem('synox_standalone_state'));
        if (!s) {
            s = defaultState;
            save();
        }

        // Initialize from LocalStorage
        $(document).ready(async function () {
            // No session check required for standalone demo
            console.log('UsingStandalone LocalStorage Demo');

            // Apply loaded data to UI
            updateUI();
            initUI();

            // Update BTC estimate on input
            $('#buy-amount').on('input', updateBtcEstimate);

            // Update live prices periodically
            setInterval(simulateLivePrices, 3000);
        });

        // Save state
        function save() {
            localStorage.setItem('synox_standalone_state', JSON.stringify(s));
            updateUI();
        }

        // Transaction logging
        function addTransaction(type, amount, desc, dateStr = new Date().toISOString()) {
            s.transactions.unshift({ type, amount, desc, date: dateStr });
            if (s.transactions.length > 50) s.transactions.pop();
        }

        // Notification logging
        function addNotification(title, message) {
            s.notifications.unshift({
                title,
                message,
                date: new Date().toISOString(),
                read: false
            });
            s.hasUnread = true;
        }

"""
    if logic_pattern.search(content):
        content = logic_pattern.sub(local_storage_logic, content)
        print("Logic Engine replaced successfully.")
    else:
        print("COULD NOT FIND LOGIC ENGINE BLOCK!")

    # Fix the missing formatUSD function call issue if any.
    # The functions should be intact from "UI UTILS" onwards.

    with open(OUTPUT_PATH, "w", encoding="utf-8") as f:
        f.write(content)

    print(f"Build complete! Size: {os.path.getsize(OUTPUT_PATH)} bytes")
    print(f"Saved to: {OUTPUT_PATH}")

if __name__ == '__main__':
    main()
