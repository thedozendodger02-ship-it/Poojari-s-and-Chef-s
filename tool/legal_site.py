"""Builds the public web pages the Play Store and App Store ask for, from the
same texts the app shows (assets/legal/*.md + details.json):

  docs/index.html           home page with links (support URL)
  docs/privacy.html         Privacy Policy URL
  docs/terms.html           Terms and Conditions
  docs/delete-account.html  Account deletion URL (Play "Data safety" form)

Run: python3 tool/legal_site.py   then publish the docs/ folder
(for example with GitHub Pages: Settings → Pages → main branch, /docs).
"""
import html, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
D = json.load(open(os.path.join(ROOT, 'assets/legal/details.json')))
OUT = os.path.join(ROOT, 'docs')


def fill(text):
    return re.sub(r'\{\{(\w+)\}\}', lambda m: D[m.group(1)], text)


def md(text):
    out, items = [], []
    def flush():
        if items:
            out.append('<ul>' + ''.join(f'<li>{i}</li>' for i in items) + '</ul>')
            items.clear()
    for raw in fill(text).splitlines():
        line = raw.strip()
        e = html.escape(line[2:] if line.startswith('- ') else line)
        e = re.sub(r'([\w.+-]+@[\w-]+\.[\w.]+)', r'<a href="mailto:\1">\1</a>', e)
        if line.startswith('- '):
            items.append(e); continue
        flush()
        if not line: continue
        if line.startswith('## '): out.append(f'<h2>{html.escape(line[3:])}</h2>')
        elif line.startswith('# '): out.append(f'<h1>{html.escape(line[2:])}</h1>')
        else: out.append(f'<p>{e}</p>')
    flush()
    return '\n'.join(out)


CSS = """body{margin:0;background:#FFFAF3;color:#2b1a12;font:17px/1.6 system-ui,-apple-system,'Segoe UI',Roboto,'Noto Sans Telugu',sans-serif}
header{background:#B3122E;color:#FFFAF3;padding:18px 20px}header a{color:#FFFAF3;text-decoration:none;font-weight:700;font-size:20px}
nav{background:#6D0F1F;padding:8px 20px}nav a{color:#FFF1DC;margin-right:18px;text-decoration:none}
main{max-width:760px;margin:0 auto;padding:24px 20px 60px}h1{color:#6D0F1F}h2{color:#B3122E;margin-top:32px}
a{color:#B45F06}.box{background:#FFF1DC;border-left:4px solid #FF9F1C;padding:12px 16px;margin:16px 0}
footer{text-align:center;color:#6b5a50;font-size:14px;padding:20px}"""


def page(name, title, body):
    doc = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(title)} – Shubhakaryam</title><style>{CSS}</style></head>
<body><header><a href="index.html">🪔 Shubhakaryam</a></header>
<nav><a href="privacy.html">Privacy</a><a href="terms.html">Terms</a><a href="delete-account.html">Delete account</a></nav>
<main>{body}</main>
<footer>© {html.escape(D['owner'])} · <a href="mailto:{html.escape(D['email'])}">{html.escape(D['email'])}</a></footer>
</body></html>
"""
    open(os.path.join(OUT, name), 'w', encoding='utf-8').write(doc)


os.makedirs(OUT, exist_ok=True)
open(os.path.join(OUT, '.nojekyll'), 'w').close()
page('privacy.html', 'Privacy Policy', md(open(os.path.join(ROOT, 'assets/legal/privacy.md')).read()))
page('terms.html', 'Terms and Conditions', md(open(os.path.join(ROOT, 'assets/legal/terms.md')).read()))

e = {k: html.escape(v) for k, v in D.items()}
page('delete-account.html', 'Delete your account', f"""<h1>Delete your Shubhakaryam account</h1>
<p>Shubhakaryam is run by {e['owner']}. You can delete your account and its data at any time.</p>
<h2>In the app (fastest)</h2>
<ol><li>Open Shubhakaryam and sign in.</li><li>Tap the <b>Account</b> tab.</li>
<li>Tap <b>Delete my account</b>, then <b>Delete</b>.</li><li>Type <b>DELETE</b> and tap <b>Delete</b> again.</li></ol>
<p>Your account is deleted at once and you are signed out.</p>
<h2>Without the app</h2>
<p>Email <a href="mailto:{e['email']}?subject=Delete%20my%20Shubhakaryam%20account">{e['email']}</a>
or call {e['phone']} from the mobile number you signed in with, and ask us to delete your account.
We check that the number is yours and delete the account within 7 days.</p>
<h2>What is deleted</h2>
<ul><li>Your sign-in, profile, name, mobile number, area and language.</li>
<li>If you are a poojari or chef: your listing, photo, ID proof, home location, dakshina, prices, menu, work photos and reviews about you.</li>
<li>Your bookings, requests, replies, reviews you wrote and notifications.</li>
<li>Upcoming bookings are cancelled and the other person is told.</li></ul>
<h2>What is kept, and for how long</h2>
<div class="box">Nothing is kept in the live app. Copies in our backups are overwritten within 30 days.
A poojari or chef you registered for someone else is hidden from the app; they or we can delete it on request.</div>
<p>Questions: Grievance Officer {e['grievance_officer']}, {e['email']}, {e['phone']}, {e['address']}.</p>""")

page('index.html', 'Shubhakaryam', f"""<h1>Shubhakaryam</h1>
<p>Book poojaris and chefs for every function in Kadapa, Andhra Pradesh. Families pick a pooja or a menu,
see verified poojaris and chefs near them, and book in a few taps, in Telugu or English.</p>
<h2>Support</h2>
<p>Email <a href="mailto:{e['email']}">{e['email']}</a> · Phone {e['phone']}<br>{e['address']}</p>
<ul><li><a href="privacy.html">Privacy Policy</a></li><li><a href="terms.html">Terms and Conditions</a></li>
<li><a href="delete-account.html">Delete your account</a></li></ul>""")

left = [k for k, v in D.items() if v.startswith('FILL IN')]
print('docs/ written.' + (f" Still to fill in assets/legal/details.json: {', '.join(left)}" if left else ''))
