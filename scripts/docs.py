#!/usr/bin/env python3
"""Makes docs/ from the website's guides, so that both say the same. usage: scripts/docs.py [folder of the website]"""
import json, pathlib, re, shutil, sys
root = pathlib.Path(__file__).resolve().parent.parent
site = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else root / 'website'
conf = json.loads((site / 'site.config.json').read_text())
repos, files = conf['repos'], conf['downloads']
new = 'https://github.com/bee-zed/crabaret/releases/latest'
snip = lambda f: (site / 'content/snippets' / f).read_text().strip()
code = lambda f: '```\n' + snip(f) + '\n```'
image = f"The image is at `{files['image']['url']}`." if files['image']['public'] else 'There is no ready image yet. Build it yourself, as described below.'
fill = {
    'state': '', 'apk': f'[Download Crabaret Server]({new})', 'client': f'[Download Crabaret for Android]({new})',
    'desktop': f'[Download the files]({new})', 'binary': f'The program is in the `.tar.gz` file on the [releases page]({new}).', 'image': image,
    'repos': '| Repository | What | Licence |\n| --- | --- | --- |\n' + '\n'.join(f"| [{r['name']}]({r['url']}) | {r['what']} | {r['licence']} |" for r in repos.values()),
    'compose': code('compose.yaml'), 'unit': code('crabaret.service'), 'dash': code('dash.sh'), 'tested': snip('tested.md'), 'webapp': snip('webapp.md'),
}
def page(p):
    head, body = re.match(r'---\n(.*?)\n---\n(.*)', p.read_text(), re.S).groups() if p.read_text().startswith('---') else ('title: Credits', p.read_text())
    meta = dict(l.split(': ', 1) for l in head.split('\n') if ': ' in l)
    body = re.sub(r'\{\{(\w+)\}\}', lambda m: fill[m[1]], body)
    return meta, body.replace('](source.html)', '](../README.md#the-parts)')
out = root / 'docs'; shutil.rmtree(out, ignore_errors=True); out.mkdir()
pages = [(p, *page(p)) for p in sorted((site / 'content/docs').glob('*.md'))]
pages.sort(key=lambda x: int(x[1].get('order', 99)))
for p, meta, body in pages:
    back = '' if p.name == 'index.md' else '[All pages](index.md)\n\n'
    if p.name == 'index.md': body += '\n\n## All pages\n\n' + '\n'.join(f"- [{m['title']}]({q.name}): {m.get('description', '')}" for q, m, _ in pages if q.name != 'index.md')
    (out / p.name).write_text(f"# {meta['title']}\n\n{back}{body.strip()}\n")
for n in ('compare', 'credits'):
    meta, body = page(site / f'content/{n}.md'); (out / f'{n}.md').write_text(f"# {meta['title']}\n\n[All pages](index.md)\n\n{body.strip()}\n")
shutil.copytree(site / 'content/data', out / 'data'); (out / 'fonts').mkdir(); shutil.copy(site / 'src/fonts/INTER-LICENSE.txt', out / 'fonts')
bad = []
for p in out.glob('*.md'):
    t = p.read_text()
    if '{{' in t: bad.append(f'{p.name}: something was not filled in')
    for l in re.findall(r'\]\(([^)#\s]+)', t):
        if not re.match(r'https?:|mailto:', l) and not (out / l).exists(): bad.append(f'{p.name}: {l} does not exist')
print(len(list(out.glob('*.md'))), 'pages'); print('\n'.join(bad)); sys.exit(bool(bad))
