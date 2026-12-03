"""Regenerate the "implemented" schema documents of one service from its migrated local database.

Usage (local stack running, from Documentation/):
  py -3 tools/export_implemented_schema.py notifications
  py -3 tools/export_implemented_schema.py notifications --container vairas-local-postgres-1

Writes Database/<service>/schema/implemented-catalogue.json, implemented-schema.sql, implemented-erd.mmd and
Database/<service>/docs/implemented-data-dictionary.md. Schema only: no business rows are read. The SVG of the ERD is
rendered separately from the .mmd (see Database/README.md).
"""
import argparse, datetime, io, json, subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def psql(container, database, sql):
    out = subprocess.run(['docker', 'exec', '-i', container, 'psql', '-U', 'postgres', '-d', database, '-At', '-v', 'ON_ERROR_STOP=1'],
                         input=sql, capture_output=True, text=True, encoding='utf-8', check=True).stdout
    return json.loads(out.strip() or 'null') or []


def rows(container, database, schemas, query):
    return psql(container, database, f"SELECT coalesce(json_agg(x),'[]'::json) FROM ({query}) x;".replace('$SCHEMAS', schemas))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('service', help='folder under Database/, e.g. notifications')
    ap.add_argument('--database', help='default vairas_<service with underscores>')
    ap.add_argument('--schemas', nargs='*', help='default: every non-system schema of the database')
    ap.add_argument('--container', default='vairas-local-postgres-1')
    a = ap.parse_args()
    database = a.database or 'vairas_' + a.service.replace('-', '_')
    if a.schemas:
        schemas = ','.join("'" + s + "'" for s in a.schemas)
    else:
        found = rows(a.container, database, '', "SELECT nspname FROM pg_namespace WHERE nspname NOT LIKE 'pg\\_%' AND nspname NOT IN ('information_schema') AND nspname NOT IN (SELECT 'public' WHERE NOT EXISTS (SELECT 1 FROM pg_tables WHERE schemaname='public'))")
        schemas = ','.join("'" + r['nspname'] + "'" for r in found)
    q = lambda query: rows(a.container, database, schemas, query)
    columns = q("SELECT table_schema, table_name, ordinal_position, column_name, udt_name, is_nullable, column_default, character_maximum_length FROM information_schema.columns WHERE table_schema IN ($SCHEMAS) AND table_name IN (SELECT table_name FROM information_schema.tables WHERE table_schema IN ($SCHEMAS) AND table_type='BASE TABLE') ORDER BY table_schema, table_name, ordinal_position")
    constraints = q("SELECT n.nspname AS schema_name, t.relname AS table_name, c.conname, c.contype, pg_get_constraintdef(c.oid) AS definition FROM pg_constraint c JOIN pg_class t ON t.oid=c.conrelid JOIN pg_namespace n ON n.oid=t.relnamespace WHERE n.nspname IN ($SCHEMAS) ORDER BY 1,2,3")
    indexes = q("SELECT schemaname, tablename, indexname, tablespace, indexdef FROM pg_indexes WHERE schemaname IN ($SCHEMAS) ORDER BY 1,2,3")
    policies = q("SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check FROM pg_policies WHERE schemaname IN ($SCHEMAS) ORDER BY 1,2,3")
    rls = q("SELECT n.nspname AS schema_name, c.relname AS table_name, c.relrowsecurity AS enabled, c.relforcerowsecurity AS forced FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname IN ($SCHEMAS) AND c.relkind='r' ORDER BY 1,2")
    relationships = q("SELECT cn.nspname AS child_schema, ct.relname AS child_table, pn.nspname AS parent_schema, pt.relname AS parent_table, c.conname, ARRAY(SELECT a.attname FROM unnest(c.conkey) WITH ORDINALITY k(n,i) JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.n ORDER BY k.i) AS child_columns FROM pg_constraint c JOIN pg_class ct ON ct.oid=c.conrelid JOIN pg_namespace cn ON cn.oid=ct.relnamespace JOIN pg_class pt ON pt.oid=c.confrelid JOIN pg_namespace pn ON pn.oid=pt.relnamespace WHERE c.contype='f' AND cn.nspname IN ($SCHEMAS) ORDER BY 1,2,5")
    base = ROOT / 'Database' / a.service
    catalogue = {'database': database, 'owningContext': a.service, 'columns': columns, 'constraints': constraints, 'indexes': indexes,
                 'policies': policies, 'rowLevelSecurity': rls, 'relationships': relationships}
    write(base / 'schema/implemented-catalogue.json', json.dumps(catalogue, indent=2, ensure_ascii=False) + '\n')
    dump = subprocess.run(['docker', 'exec', a.container, 'pg_dump', '-U', 'postgres', '--schema-only', '--no-owner', '--no-privileges', *sum([['-n', s.strip("'")] for s in schemas.split(',')], []), database],
                          capture_output=True, text=True, encoding='utf-8', check=True).stdout
    write(base / 'schema/implemented-schema.sql', dump)
    # ERD: a child column that may be null makes the parent optional.
    nullable = {(c['table_schema'], c['table_name'], c['column_name']): c['is_nullable'] == 'YES' for c in columns}
    mmd = ['erDiagram']
    for (schema, table) in dict.fromkeys((c['table_schema'], c['table_name']) for c in columns):
        mmd.append(f'  {schema}_{table} {{')
        mmd += [f"    {c['udt_name']} {c['column_name']}" for c in columns if (c['table_schema'], c['table_name']) == (schema, table)]
        mmd.append('  }')
    for r in relationships:
        optional = any(nullable.get((r['child_schema'], r['child_table'], col)) for col in r['child_columns'])
        mmd.append(f"  {r['parent_schema']}_{r['parent_table']} {'o|' if optional else '||'}--o{{ {r['child_schema']}_{r['child_table']} : \"{r['conname']}\"")
    write(base / 'schema/implemented-erd.mmd', '\n'.join(mmd) + '\n')
    cell = lambda v: '' if v is None else str(v).replace('|', '\\|')
    md = [f'# Implemented data dictionary — {a.service}', '',
          f'Observed synthetic PostgreSQL database: `{database}`. Exported from migrated local runtime on {datetime.date.today().isoformat()}. Schema-only evidence; no business rows are included.', '',
          'Migrations in the owning service remain the schema evolution authority. Existing design dictionaries are preserved separately. Cross-service UUID references are not physical foreign keys unless listed below.', '',
          '| Schema | Table | Column | PostgreSQL type | Nullable | Default | Maximum length |', '|---|---|---|---|---|---|---|']
    md += [f"| {c['table_schema']} | {c['table_name']} | {c['column_name']} | {c['udt_name']} | {c['is_nullable']} | {cell(c['column_default'])} | {cell(c['character_maximum_length'])} |" for c in columns]
    md += ['', '## Physical constraints', '', '| Schema / table | Name | Definition |', '|---|---|---|']
    md += [f"| {c['schema_name']}.{c['table_name']} | {c['conname']} | {cell(c['definition'])} |" for c in constraints]
    md += ['', '## Indexes', '', '| Schema / table | Index | Definition |', '|---|---|---|']
    md += [f"| {i['schemaname']}.{i['tablename']} | {i['indexname']} | {cell(i['indexdef'])} |" for i in indexes]
    md += ['', '## Row-Level Security', '', '| Schema / table | Enabled | Forced |', '|---|---|---|']
    md += [f"| {r['schema_name']}.{r['table_name']} | {r['enabled']} | {r['forced']} |" for r in rls]
    md += ['', 'Policy expressions and command/role restrictions are retained verbatim in `../schema/implemented-catalogue.json` and `../schema/implemented-schema.sql`. Schema DDL also contains functions and triggers enforcing integrity and audit invariants.']
    write(base / 'docs/implemented-data-dictionary.md', '\n'.join(md) + '\n')
    print(f'{a.service}: {len(columns)} columns, {len(constraints)} constraints, {len(indexes)} indexes, {len(policies)} policies, {len(relationships)} relationships')


def write(path, text):
    """Keeps the file's existing line endings, so a regeneration shows only real changes."""
    crlf = path.exists() and b'\r\n' in path.read_bytes()
    path.write_text(text.replace('\r\n', '\n').replace('\n', '\r\n') if crlf else text.replace('\r\n', '\n'), encoding='utf-8', newline='')


if __name__ == '__main__':
    main()
