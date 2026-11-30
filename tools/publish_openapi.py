"""Builds the published OpenAPI documents from the contracts the services export.

Single source of truth: `Backend/Vairas.<Service>/api/<name>.openapi.json`, written by each service's own tests from the
running application. This script only *adds* what a reader needs and a generator cannot know:

  * `info.license` and a described `servers` entry (no trailing slash);
  * a description for every tag;
  * for every operation a request example, a success-response example and one error-response example.

Examples come from `tools/examples/<service>.yaml` when an operation is listed there, otherwise they are generated from
the operation's schema. Every example is validated against its schema; an invalid example stops the run.

  py -3 tools/publish_openapi.py            # rewrite Communication/Api/*.openapi.{json,yaml}
  py -3 tools/publish_openapi.py --check    # fail if the published files differ from the exports
"""
import argparse, copy, io, json, re, sys, uuid
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument('--backend', default=str(ROOT.parent / 'Backend'))
parser.add_argument('--check', action='store_true')
args = parser.parse_args()
META = yaml.safe_load((ROOT / 'tools' / 'openapi-meta.yaml').read_text(encoding='utf-8'))
TARGET = ROOT / 'Communication' / 'Api'
VERBS = ('get', 'post', 'put', 'patch', 'delete')
PROBLEM_CODES = {'400': 'VALIDATION_FAILED', '401': 'AUTHENTICATION_REQUIRED', '403': 'ACCESS_DENIED', '404': 'NOT_FOUND', '409': 'REVISION_CONFLICT',
                 '410': 'GONE', '415': 'HTTP_ERROR', '422': 'BUSINESS_RULE_REJECTED', '429': 'RATE_LIMITED', '500': 'INTERNAL_ERROR', '503': 'DEPENDENCY_UNAVAILABLE'}
PROBLEM_TITLES = {'400': 'The request is invalid.', '401': 'Authentication is required.', '403': 'The operation is not permitted.', '404': 'The resource was not found.',
                  '409': 'The operation conflicts with the current state.', '410': 'The resource is no longer available.', '415': 'The media type is not supported.',
                  '422': 'The operation could not be completed.', '429': 'Too many requests.', '500': 'An unexpected error occurred.', '503': 'A dependency is unavailable.'}
STRINGS = [(r'email', 'learner@example.test'), (r'phone', '+37060000000'), (r'password', 'Synthetic-Passw0rd!'), (r'first.?name', 'Jonas'), (r'last.?name', 'Jonaitis'),
           (r'reason|note|comment', 'Agreed with the learner.'), (r'category', 'B'), (r'country', 'LT'), (r'registration.?number', 'ABC123'), (r'manufacturer', 'Toyota'),
           (r'^model$', 'Corolla'), (r'title|name', 'Example'), (r'time.?zone', 'Europe/Vilnius'), (r'digest|fingerprint|hash|stamp', 'ab' * 32), (r'code', 'EXAMPLE_CODE'),
           (r'url|uri|href|location', 'https://localhost:7000/api/v1/example'), (r'token', 'eyJhbGciOiJSUzI1NiJ9.synthetic.signature'), (r'content|text|message|description', 'Example text.'),
           (r'version', '1'), (r'locale|language|culture', 'en'), (r'city', 'Vilnius'), (r'postal', '01100'), (r'address', 'Gedimino pr. 1')]


def stable_uuid(name):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, 'vairas-example:' + name.lower()))


class Sampler:
    """Deterministic example values for a JSON Schema of one document."""

    def __init__(self, document):
        self.document = document

    def resolve(self, schema):
        seen = 0
        while isinstance(schema, dict) and '$ref' in schema and seen < 20:
            node = self.document
            for part in schema['$ref'].lstrip('#/').split('/'):
                node = node[part.replace('~1', '/').replace('~0', '~')]
            schema = node; seen += 1
        return schema if isinstance(schema, dict) else {}

    def value(self, schema, name='value', depth=0, trail=()):
        ref = schema.get('$ref') if isinstance(schema, dict) else None
        if ref and ref in trail: return None
        trail = trail + ((ref,) if ref else ())
        schema = self.resolve(schema)
        if 'example' in schema: return copy.deepcopy(schema['example'])
        if 'const' in schema: return schema['const']
        if schema.get('enum'): return next((v for v in schema['enum'] if v is not None), None)
        for key in ('oneOf', 'anyOf'):
            if schema.get(key):
                options = [o for o in schema[key] if self.resolve(o).get('type') != 'null']
                return self.value(options[0] if options else schema[key][0], name, depth, trail)
        if schema.get('allOf'):
            merged = {}
            for part in schema['allOf']:
                piece = self.value(part, name, depth, trail)
                if isinstance(piece, dict): merged.update(piece)
                elif piece is not None and not merged: return piece
            return merged
        kinds = schema.get('type')
        kinds = [kinds] if isinstance(kinds, str) else list(kinds or [])
        kind = next((k for k in kinds if k != 'null'), None)
        if kind is None:
            kind = 'object' if 'properties' in schema else 'array' if 'items' in schema else None
        if kind == 'object':
            if depth > 6: return {}
            required = set(schema.get('required') or [])
            result = {}
            for key, sub in (schema.get('properties') or {}).items():
                resolved = self.resolve(sub)
                kinds_of = resolved.get('type'); nullable = isinstance(kinds_of, list) and 'null' in kinds_of
                if key not in required and nullable and depth >= 1: continue
                result[key] = self.value(sub, key, depth + 1, trail)
            return result
        if kind == 'array':
            item = self.value(schema.get('items') or {}, name.rstrip('s') or name, depth + 1, trail)
            count = max(1, int(schema.get('minItems') or 1))
            return [item] * count if item is not None or schema.get('items') else []
        if kind == 'integer': return max(int(schema.get('minimum') or 1), 1) if schema.get('maximum') is None else min(max(int(schema.get('minimum') or 1), 1), int(schema['maximum']))
        if kind == 'number': return float(schema['minimum']) if schema.get('minimum') is not None else 1.5
        if kind == 'boolean': return True
        if kind == 'string': return self.text(schema, name)
        return {} if depth else None

    def text(self, schema, name):
        fmt = schema.get('format')
        if fmt == 'uuid': return stable_uuid(name)
        if fmt == 'date-time':
            end = re.search(r'end|until|expires|finish|deadline|to$', name, re.I)
            return '2026-12-01T10:45:00Z' if end else '2026-12-01T10:00:00Z'
        if fmt == 'date': return '2026-12-01'
        if fmt == 'time': return '10:00:00'
        if fmt in ('uri', 'url'): return 'https://localhost:7000/api/v1/example'
        if fmt == 'email': return 'learner@example.test'
        if fmt in ('byte', 'binary'): return 'U3ludGhldGlj'
        pattern = schema.get('pattern')
        if pattern:
            if re.search(r'\[0-9a-f\]\{64\}', pattern): return 'ab' * 32
            if re.search(r'\\d|\[0-9\]', pattern) and not re.search(r'[A-Za-z]{2,}', pattern.replace('\\d', '')): candidate = '1' * int(schema.get('minLength') or 6)
            else: candidate = None
            if candidate and re.search(pattern, candidate): return candidate
        text = next((value for expression, value in STRINGS if re.search(expression, name, re.I)), 'example')
        low, high = int(schema.get('minLength') or 0), schema.get('maxLength')
        if len(text) < low: text = (text * (low // len(text) + 1))[:low]
        if high is not None and len(text) > int(high): text = text[:int(high)]
        return text


def validate(document, schema, example, where):
    if schema is None: return
    wrapper = {'$schema': 'https://json-schema.org/draft/2020-12/schema', 'components': document.get('components', {}), **schema}
    errors = sorted(Draft202012Validator(wrapper).iter_errors(example), key=lambda e: list(e.path))
    if errors:
        raise SystemExit(f'{where}: example does not match its schema: {errors[0].message[:200]} at {list(errors[0].path)}')


def media(content, kinds=('application/json', 'application/problem+json')):
    for kind in kinds:
        if kind in (content or {}): return content[kind]
    return None


def problem(status, path):
    return {'type': 'about:blank', 'title': PROBLEM_TITLES.get(status, 'The operation could not be completed.'), 'status': int(status),
            'code': PROBLEM_CODES.get(status, 'OPERATION_REJECTED'), 'correlationId': stable_uuid('correlation ' + path)}


def enrich(name, source):
    document = copy.deepcopy(source); meta = META['services'][name]; sampler = Sampler(document)
    document['info']['license'] = copy.deepcopy(META['license'])
    document['servers'] = [{'url': f"https://localhost:{meta['port']}", 'description': 'Local stack started by Backend/local/stack.py; replace with the deployed origin.'}]
    used = sorted({tag for item in document['paths'].values() for verb, op in item.items() if verb in VERBS for tag in op.get('tags', [])})
    document['tags'] = [{'name': tag, 'description': (meta.get('tags') or {}).get(tag) or META['tags'].get(tag) or f"{tag} operations of the {meta['title']} service."} for tag in used]
    overrides_file = ROOT / 'tools' / 'examples' / f'{name}.yaml'
    overrides = yaml.safe_load(overrides_file.read_text(encoding='utf-8')) if overrides_file.exists() else {}
    counts = {'operations': 0, 'request': 0, 'success': 0, 'error': 0, 'curated': 0}
    for path, item in document['paths'].items():
        for verb, op in item.items():
            if verb not in VERBS: continue
            counts['operations'] += 1; where = f"{name} {verb.upper()} {path}"
            custom = (overrides or {}).get(op.get('operationId'), {})
            if custom: counts['curated'] += 1
            body = media((op.get('requestBody') or {}).get('content'), ('application/json',))
            if body is not None:
                example = custom['request'] if 'request' in custom else sampler.value(body.get('schema') or {}, 'request')
                validate(document, body.get('schema'), example, where + ' request'); body['example'] = example; counts['request'] += 1
            responses = op.get('responses') or {}
            for status in sorted(s for s in responses if s.startswith('2')):
                target = media(responses[status].get('content'), ('application/json',))
                if target is None: continue
                example = custom['response'] if 'response' in custom else sampler.value(target.get('schema') or {}, 'response')
                validate(document, target.get('schema'), example, where + ' response ' + status); target['example'] = example; counts['success'] += 1
                break
            status = next((s for s in ('409', '422', '404', '403', '400', '401') if s in responses), None)
            if status:
                response = responses[status]; target = media(response.get('content'), ('application/problem+json', 'application/json'))
                example = custom.get('error', {}).get('body') if custom.get('error', {}).get('status') == int(status) else problem(status, path)
                if target is None:
                    response.setdefault('content', {})['application/problem+json'] = {'example': example}
                else:
                    # Keep only the members the service's own problem schema declares, and fill in any other required one.
                    declared = sampler.resolve(target.get('schema') or {}).get('properties')
                    if declared:
                        generated = sampler.value(target.get('schema') or {}, 'problem')
                        example = {key: example.get(key, generated.get(key)) for key in declared if key in example or key in (sampler.resolve(target['schema']).get('required') or [])}
                    try: validate(document, target.get('schema'), example, where + ' error ' + status)
                    except SystemExit:
                        # This status answers with a business receipt, not a problem document.
                        example = sampler.value(target.get('schema') or {}, 'problem'); validate(document, target.get('schema'), example, where + ' error ' + status)
                    target['example'] = example
                counts['error'] += 1
    return document, counts


def dump_json(document): return json.dumps(document, indent=2, ensure_ascii=False) + '\n'
def dump_yaml(document): return yaml.safe_dump(document, sort_keys=False, allow_unicode=True, width=140, default_flow_style=False)


outputs = {}
for name, meta in META['services'].items():
    source = json.loads((Path(args.backend) / meta['export']).read_text(encoding='utf-8-sig'))
    document, counts = enrich(name, source)
    outputs[f'{name}.openapi.json'] = dump_json(document); outputs[f'{name}.openapi.yaml'] = dump_yaml(document)
    print(f"{name:<20} operations {counts['operations']:>3}  request examples {counts['request']:>3}  success {counts['success']:>3}  error {counts['error']:>3}  curated {counts['curated']:>2}")
    if name == 'scheduling':
        internal = copy.deepcopy(document); internal['paths'] = {p: v for p, v in document['paths'].items() if p.startswith('/internal/')}
        internal['info']['title'] += ' — internal operations'
        internal['tags'] = [t for t in internal['tags'] if any(t['name'] in op.get('tags', []) for item in internal['paths'].values() for verb, op in item.items() if verb in VERBS)]
        outputs['scheduling-internal.openapi.yaml'] = dump_yaml(internal)

stale = []
for filename, text in outputs.items():
    target = TARGET / filename
    current = target.read_text(encoding='utf-8').replace('\r\n', '\n') if target.exists() else None
    if current != text:
        stale.append(filename)
        if not args.check: io.open(target, 'w', encoding='utf-8', newline='\n').write(text)
if args.check and stale:
    sys.exit('Published OpenAPI differs from the service exports: ' + ', '.join(stale) + '. Run tools/publish_openapi.py.')
print(('up to date' if not stale else ('would update ' if args.check else 'updated ') + str(len(stale)) + ' file(s)'))
