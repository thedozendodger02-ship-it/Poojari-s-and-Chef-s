"""Lists everything that must be filled in before publishing to the stores.
Run: python3 tool/check_release.py     (exits 1 while anything is left)"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
problems = []

details = json.load(open(os.path.join(ROOT, 'assets/legal/details.json')))
for k, v in details.items():
    if 'FILL IN' in v:
        problems.append(f'assets/legal/details.json: {k}')

cfg = open(os.path.join(ROOT, 'lib/config.dart')).read()
m = re.search(r"termsVersion\s*=\s*'([^']+)'", cfg)
if not m or m.group(1) != details['version']:
    problems.append('lib/config.dart termsVersion must equal details.json "version"')
if "defaultValue: '+91 00000 00000'" in cfg:
    print('note: pass --dart-define=SUPPORT_PHONE=+91… when building (the default is a placeholder)')

if not os.path.exists(os.path.join(ROOT, 'android/key.properties')):
    problems.append('android/key.properties missing (release builds would be debug-signed)')

for f in ['docs/privacy.html', 'docs/terms.html', 'docs/delete-account.html']:
    p = os.path.join(ROOT, f)
    if not os.path.exists(p):
        problems.append(f'{f} missing: run python3 tool/legal_site.py')
    elif 'FILL IN' in open(p, encoding='utf-8').read():
        problems.append(f'{f} still has FILL IN: fill details.json, then run python3 tool/legal_site.py')

for f in ['store/PLAY_STORE.md', 'store/APP_STORE.md']:
    n = open(os.path.join(ROOT, f), encoding='utf-8').read().count('FILL IN')
    if n:
        print(f'note: {f} has {n} FILL IN answers to type into the store console')

if problems:
    print('Not ready yet:')
    for p in problems:
        print('  -', p)
    sys.exit(1)
print('Ready: all details filled in.')
