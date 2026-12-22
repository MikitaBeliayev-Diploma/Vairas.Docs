"""Builds the static API reference site published on GitHub Pages.

Input (copied next to this script before it runs):
  openapi/*.openapi.yaml   - OpenAPI 3.1 documents from Vairas.Docs, Communication/Api
  asyncapi/*.asyncapi.yaml - AsyncAPI 3.0 documents from Vairas.Docs, Communication/Async Api
  mcp/*.json               - tool contracts exported by Vairas.McpServer, api/

Output: index.html (Scalar API Reference over the OpenAPI documents), mcp.html (MCP tool catalogue).

Usage: python build.py <docs-commit> <mcp-commit> [--asyncapi]
"""
import glob
import html
import json
import os
import sys

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
SCALAR = '1.89.0'
REPO = 'https://github.com/MikitaBeliayev-Diploma/Vairas.Docs'
MCP_REPO = 'https://github.com/MikitaBeliayev-Diploma/Vairas.McpServer'
DEPLOYED = 'https://vairas-diploma.austriaeast.cloudapp.azure.com'
# Service contracts first, in the order of a request through the system; views of other contracts last.
ORDER = ['authentication', 'user-management', 'school-management', 'vehicle-management', 'scheduling',
         'learning-tracking', 'document-management', 'notifications', 'chat', 'operations',
         'scheduling-internal', 'user-management-dependencies']

BAR_CSS = """
  :root { --scalar-custom-header-height: 44px; }
  body { margin: 0; }
  .site-bar { position: sticky; top: 0; z-index: 1000; height: var(--scalar-custom-header-height); box-sizing: border-box;
    display: flex; align-items: center; gap: 20px; padding: 0 18px; background: #0f172a; color: #e2e8f0;
    font: 14px/1.2 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; white-space: nowrap; overflow-x: auto; }
  .site-bar strong { color: #fff; font-weight: 600; }
  .site-bar a { color: #cbd5e1; text-decoration: none; }
  .site-bar a:hover, .site-bar a.current { color: #fff; text-decoration: underline; }
  .site-bar .note { margin-left: auto; color: #94a3b8; font-size: 12px; }
"""


def bar(current, note):
    links = [('index.html', 'REST and event contracts'), ('mcp.html', 'MCP tools'), (REPO + '/tree/main/Communication', 'Contracts in the repository')]
    items = ''.join(f'<a href="{href}"{" class=\"current\"" if href == current else ""}>{label}</a>' for href, label in links)
    return f'<nav class="site-bar"><strong>Vairas</strong>{items}<span class="note">{html.escape(note)}</span></nav>'


def build_index(docs_commit, with_asyncapi):
    sources = []
    found = {os.path.basename(f).replace('.openapi.yaml', ''): f for f in glob.glob(os.path.join(HERE, 'openapi', '*.openapi.yaml'))}
    for slug in ORDER + sorted(set(found) - set(ORDER)):
        doc = yaml.safe_load(open(found[slug], encoding='utf-8'))
        sources.append({'title': doc['info']['title'].replace('Vairas ', '').replace(' API', ''), 'slug': slug,
                        'url': f'openapi/{slug}.openapi.yaml'})
    if with_asyncapi:
        for f in sorted(glob.glob(os.path.join(HERE, 'asyncapi', '*.asyncapi.yaml'))):
            slug = os.path.basename(f).replace('.asyncapi.yaml', '')
            doc = yaml.safe_load(open(f, encoding='utf-8'))
            title = doc['info']['title'].split('—')[-1].strip().replace(' Integration Events', '')
            sources.append({'title': f'Events: {title}', 'slug': f'events-{slug}', 'url': f'asyncapi/{slug}.asyncapi.yaml'})
    config = {
        'sources': sources,
        'agent': {'disabled': True},
        'telemetry': False,
        'hideOpenInAiLinks': True,
        # The gateway accepts browser calls only from the application's own origin, so requests cannot be sent from here.
        'hideTestRequestButton': True,
        'hideClientButton': True,
        'showOperationId': True,
        'showDeveloperTools': 'never',
        'defaultOpenFirstTag': False,
        'metaData': {'title': 'Vairas API reference'},
    }
    note = f'OpenAPI 3.1 and AsyncAPI 3.0 contracts of Vairas.Docs, main branch at {docs_commit}'
    page = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Vairas API reference</title>
<meta name="description" content="Interactive reference of the REST and event contracts of the Vairas driving-school platform.">
<link rel="icon" href="data:,">
<style>{BAR_CSS}</style>
</head>
<body>
{bar('index.html', note)}
<div id="app"></div>
<script type="module">
import {{ createApiReference }} from 'https://cdn.jsdelivr.net/npm/@scalar/api-reference@{SCALAR}/esm.js'
createApiReference('#app', {json.dumps(config, indent=2, ensure_ascii=False)})
</script>
<noscript>This page needs JavaScript. The OpenAPI documents are in the <a href="{REPO}/tree/main/Communication/Api">repository</a>.</noscript>
</body>
</html>
"""
    open(os.path.join(HERE, 'index.html'), 'w', encoding='utf-8', newline='\n').write(page)
    return len(sources)


def type_of(schema):
    if not isinstance(schema, dict):
        return ''
    t = schema.get('type', '')
    if isinstance(t, list):
        t = ' | '.join(t)
    if schema.get('format'):
        t += f' ({schema["format"]})'
    if schema.get('enum'):
        t += ': ' + ', '.join(map(str, schema['enum']))
    if t.startswith('array') and isinstance(schema.get('items'), dict):
        t += ' of ' + (type_of(schema['items']) or 'object')
    return t or ('object' if 'properties' in schema else '')


def rows(schema, prefix=''):
    out = []
    required = set(schema.get('required', []))
    for name, prop in (schema.get('properties') or {}).items():
        out.append((prefix + name, type_of(prop), name in required, prop.get('description', '') if isinstance(prop, dict) else ''))
        if isinstance(prop, dict) and prop.get('properties'):
            out += rows(prop, prefix + name + '.')
    return out


def tool_html(tool, visible):
    e = html.escape
    ann = tool.get('annotations') or {}
    kind = 'Read' if ann.get('readOnlyHint') and not tool['name'].startswith('preview_') else ('Preview' if ann.get('readOnlyHint') else 'Write')
    badges = [f'<span class="badge {kind.lower()}">{kind}</span>',
              f'<span class="badge {"model" if visible else "server"}">{"Offered to the model" if visible else "Server only"}</span>']
    if ann.get('destructiveHint'):
        badges.append('<span class="badge warn">Changes existing data</span>')
    if ann.get('idempotentHint'):
        badges.append('<span class="badge">Idempotent</span>')
    params = rows(tool.get('inputSchema') or {})
    table = ('<table><thead><tr><th>Argument</th><th>Type</th><th>Required</th><th>Description</th></tr></thead><tbody>'
             + ''.join(f'<tr><td><code>{e(n)}</code></td><td>{e(t)}</td><td>{"yes" if r else "no"}</td><td>{e(d)}</td></tr>' for n, t, r, d in params)
             + '</tbody></table>') if params else '<p class="muted">No arguments.</p>'
    raw = lambda label, value: (f'<details><summary>{label}</summary><pre>{e(json.dumps(value, indent=2, ensure_ascii=False))}</pre></details>'
                                if value else '')
    return (f'<section class="tool" id="{e(tool["name"])}"><h3><code>{e(tool["name"])}</code></h3><p class="badges">{"".join(badges)}</p>'
            f'<p>{e(tool.get("description") or "")}</p>{table}{raw("Input schema (JSON Schema)", tool.get("inputSchema"))}'
            f'{raw("Output schema (JSON Schema)", tool.get("outputSchema"))}</section>')


def build_mcp(mcp_commit):
    groups = []
    for name in ('tools.json', 'confirmed-lesson-tools.json'):
        doc = json.load(open(os.path.join(HERE, 'mcp', name), encoding='utf-8'))
        groups.append((name, doc, doc.get('modelVisible', True)))
    visible = sum(len(d['tools']) for _, d, v in groups if v)
    hidden = sum(len(d['tools']) for _, d, v in groups if not v)
    body = []
    for name, doc, is_visible in groups:
        heading = 'Tools offered to the language model' if is_visible else 'Server-only tools'
        intro = ('The Chat Backend lists these tools for the model. They read data or prepare a preview of a lesson action; '
                 'none of them changes data.' if is_visible else
                 'These tools are never listed for the model. The Chat Backend calls them itself after the user has confirmed '
                 'the exact preview, with a token that is bound to that one action, or to find the outcome of an action whose result was lost.')
        body.append(f'<h2>{heading}</h2><p>{intro}</p><p class="muted">Contract <code>{html.escape(doc["toolContractVersion"])}</code>, '
                    f'execution profile <code>{html.escape(doc["executionProfile"])}</code>, source file '
                    f'<a href="mcp/{name}"><code>{name}</code></a>.</p>')
        body += [tool_html(t, is_visible) for t in doc['tools']]
    toc = ''.join(f'<li><a href="#{html.escape(t["name"])}"><code>{html.escape(t["name"])}</code></a></li>' for _, d, _ in groups for t in d['tools'])
    note = f'Tool contracts exported by the MCP Server, main branch at {mcp_commit}'
    page = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Vairas MCP tools</title>
<meta name="description" content="Tool catalogue of the Vairas MCP Server.">
<link rel="icon" href="data:,">
<style>{BAR_CSS}
  main {{ max-width: 980px; margin: 0 auto; padding: 28px 20px 64px; color: #1e293b;
    font: 15px/1.55 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }}
  h1 {{ font-size: 28px; margin: 0 0 8px; }} h2 {{ font-size: 21px; margin: 40px 0 8px; padding-top: 16px; border-top: 1px solid #e2e8f0; }}
  h3 {{ font-size: 17px; margin: 0 0 6px; }}
  a {{ color: #0f766e; }} .muted {{ color: #64748b; }}
  code {{ font: 13px/1.4 ui-monospace, "Cascadia Code", Consolas, monospace; background: #f1f5f9; padding: 1px 5px; border-radius: 4px; }}
  ul.toc {{ columns: 2; padding-left: 18px; }}
  .tool {{ border: 1px solid #e2e8f0; border-radius: 10px; padding: 16px 18px; margin: 16px 0; scroll-margin-top: 60px; }}
  .badges {{ margin: 0 0 8px; }}
  .badge {{ display: inline-block; font-size: 12px; padding: 2px 8px; border-radius: 999px; background: #e2e8f0; color: #334155; margin-right: 6px; }}
  .badge.read {{ background: #dbeafe; color: #1e40af; }} .badge.preview {{ background: #fef3c7; color: #92400e; }}
  .badge.write {{ background: #fee2e2; color: #991b1b; }} .badge.model {{ background: #dcfce7; color: #166534; }}
  .badge.server {{ background: #ede9fe; color: #5b21b6; }} .badge.warn {{ background: #ffedd5; color: #9a3412; }}
  table {{ border-collapse: collapse; width: 100%; margin: 10px 0; font-size: 14px; }}
  th, td {{ text-align: left; vertical-align: top; padding: 6px 10px; border-bottom: 1px solid #e2e8f0; }}
  th {{ background: #f8fafc; font-weight: 600; }}
  details {{ margin-top: 8px; }} summary {{ cursor: pointer; color: #0f766e; }}
  pre {{ background: #0f172a; color: #e2e8f0; padding: 12px 14px; border-radius: 8px; overflow: auto; font: 12.5px/1.45 ui-monospace, Consolas, monospace; }}
</style>
</head>
<body>
{bar('mcp.html', note)}
<main>
<h1>MCP Server: tool catalogue</h1>
<p>The assistant of the platform reaches school data only through the tools of the Vairas MCP Server
(<a href="https://modelcontextprotocol.io/">Model Context Protocol</a>, Streamable HTTP at <code>/mcp</code>).
The server lists {visible} tools for the language model and keeps {hidden} tools for the Chat Backend alone.
Every call carries a delegated token of the signed-in user, and the service that owns the data checks the school, the role and the
resource again, exactly as it does for the Web application.</p>
<p>A change is made in three steps: the model asks for a <em>preview</em>, the user confirms the exact details on a card within five minutes,
and only then the Chat Backend calls the matching write tool, which the owning service validates once more.
The steps are described in the <a href="{REPO}/blob/main/AI%20Assistant/architecture.md">architecture of the assistant</a>;
the REST routes behind the tools are in the <a href="index.html">REST API reference</a>.</p>
<ul class="toc">{toc}</ul>
{''.join(body)}
<p class="muted">Generated from the contracts that the MCP Server exports
(<a href="{MCP_REPO}/tree/main/api">Vairas.McpServer, <code>api/</code></a>).</p>
</main>
</body>
</html>
"""
    open(os.path.join(HERE, 'mcp.html'), 'w', encoding='utf-8', newline='\n').write(page)
    return visible, hidden


if __name__ == '__main__':
    docs_commit, mcp_commit = sys.argv[1], sys.argv[2]
    n = build_index(docs_commit, '--asyncapi' in sys.argv)
    v, h = build_mcp(mcp_commit)
    print(f'index.html: {n} documents; mcp.html: {v} model-visible and {h} server-only tools')
