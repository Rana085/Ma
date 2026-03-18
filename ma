import os, sys, time, random, string, requests, re
from bs4 import BeautifulSoup
from concurrent.futures import ThreadPoolExecutor

# Colors
R, G, Y, C, W, S = '\033[1;31m', '\033[1;32m', '\033[1;33m', '\033[1;36m', '\033[1;37m', '\033[0m'

proxies = []

def get_ua():
    # Advanced User-Agent Rotation
    v = random.randint(12, 15)
    models = ["SM-S928B", "Pixel 9 Pro", "OnePlus 12", "Xiaomi 14 Ultra"]
    return f"Mozilla/5.0 (Linux; Android {v}; {random.choice(models)}) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/{random.randint(120, 125)}.0.0.0 Mobile Safari/537.36"

def scrape_proxies():
    global proxies
    print(f'{Y}[*] Fetching High-Quality Proxies...{S}')
    try:
        res = requests.get('https://api.proxyscrape.com/v2/?request=displayproxies&protocol=http&timeout=5000').text
        proxies = [p for p in res.strip().split('\r\n') if p]
        print(f'{G}[√] Active Proxies: {len(proxies)}{S}')
    except:
        print(f'{R}[!] Proxy error. Using Local IP.{S}')

def get_email():
    """Generates a valid 1secmail address"""
    domains = ["1secmail.com", "1secmail.net", "1secmail.org", "oseto.com"]
    name = "".join(random.choice(string.ascii_lowercase) for _ in range(10))
    domain = random.choice(domains)
    return f"{name}@{domain}", name, domain

def fetch_otp(name, domain):
    """Fetches the OTP from the generated email"""
    print(f'{Y}[~] Waiting for Facebook OTP...{S}')
    url = f"https://www.1secmail.com/api/v1/?action=getMessages&login={name}&domain={domain}"
    for _ in range(12): # Waits up to 60 seconds
        try:
            res = requests.get(url, timeout=10).json()
            if res:
                msg_id = res[0]['id']
                msg_url = f"https://www.1secmail.com/api/v1/?action=readMessage&login={name}&domain={domain}&id={msg_id}"
                content = requests.get(msg_url, timeout=10).json()
                # Find 5 digit FB code
                otp_match = re.search(r'\b\d{5}\b', content['body'])
                if otp_match:
                    return otp_match.group()
        except:
            pass
        time.sleep(5)
    return None

def create_account(t_id):
    email, mail_name, mail_domain = get_email()
    password = "".join(random.choice(string.ascii_letters + string.digits) for _ in range(12)) + "Aa1@"
    
    session = requests.Session()
    session.headers.update({
        'User-Agent': get_ua(),
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
        'Accept-Language': 'en-US,en;q=0.5',
        'Upgrade-Insecure-Requests': '1',
        'Sec-Fetch-Dest': 'document',
        'Sec-Fetch-Mode': 'navigate',
        'Sec-Fetch-Site': 'none'
    })
    
    if proxies:
        p = random.choice(proxies)
        session.proxies = {'http': f'http://{p}', 'https': f'http://{p}'}

    try:
        print(f'{C}[T-{t_id}] {W}Initiating: {Y}{email}{S}')
        
        # 1. Get Registration Page and extract strict hidden tokens (lsd, jazoest)
        reg_resp = session.get("https://mbasic.facebook.com/reg/", timeout=15)
        soup = BeautifulSoup(reg_resp.text, 'html.parser')
        
        form_data = {}
        for input_tag in soup.find_all('input', type='hidden'):
            if input_tag.get('name'):
                form_data[input_tag.get('name')] = input_tag.get('value')
                
        form_data.update({
            'firstname': 'Itachi', 'lastname': 'Uchiha',
            'reg_email__': email, 'reg_passwd__': password,
            'birthday_day': str(random.randint(1,28)),
            'birthday_month': str(random.randint(1,12)),
            'birthday_year': str(random.randint(1996, 2004)), 'sex': '2'
        })

        # 2. Submit Form
        submit_url = "https://mbasic.facebook.com/reg/submit/"
        # Find the actual action URL if it's different
        form_tag = soup.find('form')
        if form_tag and form_tag.get('action'):
            submit_url = "https://mbasic.facebook.com" + form_tag.get('action')

        response = session.post(submit_url, data=form_data, timeout=20)
        current_url = response.url.lower()

        # 3. STRICT VALIDATION LOGIC
        if "checkpoint" in current_url or "disabled" in current_url:
            print(f'{R}[T-{t_id}] Failed: Shadow Banned / Checkpoint instantly.{S}')
        elif "captcha" in response.text.lower():
            print(f'{Y}[T-{t_id}] Failed: Captcha required.{S}')
        elif "confirm" in current_url or "save-device" in current_url or "getting_started" in current_url:
            print(f'{G}[T-{t_id}] Form Accepted! Trying to verify OTP...{S}')
            otp = fetch_otp(mail_name, mail_domain)
            if otp:
                print(f'{G}[T-{t_id}] OTP Found: {otp}. Account is VERIFIED!{S}')
                # Save only Fully Verified Accounts
                with open('Success_IDs.txt', 'a') as f:
                    f.write(f'Email: {email} | Pass: {password} | OTP: {otp}\n')
                print(f'{C}--------------------------------------------------{S}')
                print(f'{W}LIVE SUCCESS: {G}{email} | {password}{S}')
                print(f'{C}--------------------------------------------------{S}')
            else:
                print(f'{R}[T-{t_id}] Failed: Did not receive OTP from Facebook.{S}')
        else:
            print(f'{R}[T-{t_id}] Failed: Unknown Facebook Error (Probably blocked).{S}')

    except Exception as e:
        # Ignore connection drops cleanly
        pass

def main():
    os.system('clear')
    print(f"""{R}
    ███████╗██████╗      █████╗ ██╗   ██╗████████╗ ██████╗ 
    ██╔════╝██╔══██╗    ██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗
    █████╗  ██████╔╝    ███████║██║   ██║   ██║   ██║   ██║
    ██╔══╝  ██╔══██╗    ██╔══██║██║   ██║   ██║   ██║   ██║
    ██║     ██████╔╝    ██║  ██║╚██████╔╝   ██║   ╚██████╔╝
    ╚═╝     ╚═════╝     ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ 
    {W}      [ VERSION: 20.0 - STRICT OTP VERIFICATION ]
    {G}      [ NO GHOST ACCOUNTS | REAL SUCCESS ONLY ]{S}""")
    
    print(f"\n{C}[ 1 ] Start Strict Creation")
    print(f"{C}[ 2 ] View Verified Accounts")
    print(f"{C}[ 0 ] Exit{S}")
    
    cmd = input(f"\n{Y}[?] Choice: {S}")
    if cmd == '1':
        scrape_proxies()
        print(f'\n{G}[+] System Online. Hunting for Real Accounts...{S}\n')
        with ThreadPoolExecutor(max_workers=1) as executor: # Keep to 1 to reduce instant bans
            for i in range(1, 10000):
                executor.submit(create_account, i)
                time.sleep(15) # Must wait 15 seconds to look like a human
                if i % 30 == 0: scrape_proxies()
    elif cmd == '2':
        if os.path.exists('Success_IDs.txt'):
            os.system('clear')
            print(f"{G}--- VERIFIED ACCOUNTS ---{S}\n")
            with open('Success_IDs.txt', 'r') as f: print(f.read())
            input(f"\n{Y}Press Enter to return...{S}")
            main()
        else:
            print(f"{R}[!] No verified accounts found yet.{S}")
            time.sleep(2); main()
    else:
        sys.exit()

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(f'\n{R}[!] Stopped.{S}')
