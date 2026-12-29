"""Puts what's been tried on which grandMA3 into a spec, for the API docs.

    python3 scripts/add_compatibility.py <spec> <docs/compatibility folder>

A route that isn't supported on a version, or hasn't been tested on any, says so
at the end of its description, and the spec's intro gets a table of the versions,
from the folder's JSON files and intro.md. scripts/build_docs.sh runs it on its copy of the spec, so none of
this is in docs/openapi.yaml. With no JSON files it changes nothing.
"""
import json, re, sys
from pathlib import Path

spec, folder = Path(sys.argv[1]), Path(sys.argv[2])
runs = [json.loads(path.read_text(encoding='utf-8')) for path in folder.glob('*.json')]
if not runs:
    sys.exit()
runs.sort(key=lambda run: [int(n) for n in re.findall(r'\d+', run['grandMA3'])])

PAGE = 'https://github.com/garethnunns/mason/blob/main/docs/compatibility.md'

intro = ['**Tested on.** A route that isn\'t supported on one of these versions of grandMA3, or hasn\'t been tested, says so. '
         '[The whole table](%s) is on GitHub.' % PAGE, '',
         '| grandMA3 | On | MAson | Tried |', '| --- | --- | --- | --- |']
intro += ['| %s | %s | %s | %s |' % (run['grandMA3'], run['host'], run['mason'], run['date']) for run in runs]
differences = re.search(r'^## Differences between versions\n+(.*?)\n*(?=^## |\Z)', (folder / 'intro.md').read_text(encoding='utf-8'), re.M | re.S)
if differences:
    intro += ['', 'Where versions differ:', ''] + differences.group(1).split('\n')


def listed(versions):
    return versions[0] if len(versions) == 1 else ', '.join(versions[:-1]) + ' and ' + versions[-1]


def note(route):
    """The line for a route that failed on a version or was never tried, or None."""
    versions = [run['grandMA3'] for run in runs if run['routes'].get(route) is False]
    if versions:
        return '**Not supported on grandMA3 %s.**' % listed(versions)
    if not any(route in run['routes'] for run in runs):
        return 'Not tested on grandMA3 yet.'
    return None


def describe(operation, line):
    """The operation's lines, with the line as the last paragraph of its description."""
    at = next((i for i, text in enumerate(operation) if text.startswith('      description:')), None)
    if at is None:
        at = next(i for i, text in enumerate(operation) if text.startswith('      operationId:')) + 1
        return operation[:at] + ['      description: |', '        ' + line] + operation[at:]
    value = operation[at].split(':', 1)[1].strip()
    end = at + 1
    while end < len(operation) and (not operation[end].strip() or operation[end].startswith('        ')):
        end += 1
    if value[:1] in '|>':
        while not operation[end - 1].strip():
            end -= 1
        # A blank line in a folded block is only a line break: two are a paragraph.
        return operation[:end] + [''] * (2 if value[0] == '>' else 1) + ['        ' + line] + operation[end:]
    if end != at + 1 or (value[0] == "'") != (value[-1] == "'") or value[0] == '"':
        sys.exit('%s: a description this can\'t add to: %s' % (spec, value))
    if value[0] == "'":
        value = value[1:-1].replace("''", "'")
    return operation[:at] + ['      description: |', '        ' + value, '', '        ' + line] + operation[end:]


lines, out, path, in_paths, added, introduced, i = spec.read_text(encoding='utf-8').split('\n'), [], None, False, 0, False, 0
while i < len(lines):
    line = lines[i]
    # The intro ends at the first key after info.description.
    if line == '  license:' and not introduced:
        while out[-1] == '':
            out.pop()
        out += [''] + ['    ' + text if text else '' for text in intro]
        introduced = True
    if re.match(r'\S', line):
        in_paths = line.startswith('paths:')
    if in_paths and (match := re.match(r'  (/\S*):\s*$', line)):
        path = match.group(1)
    method = re.match(r'    (get|post|patch|delete|put):\s*$', line) if in_paths else None
    out.append(line)
    i += 1
    if method:
        operation = []
        while i < len(lines) and (not lines[i].strip() or lines[i].startswith('      ')):
            operation.append(lines[i])
            i += 1
        text = note(method.group(1).upper() + ' ' + path)
        if text:
            operation = describe(operation, text)
            added += 1
        out += operation

if not introduced:
    sys.exit('%s: nowhere to put what has been tried' % spec)
spec.write_text('\n'.join(out), encoding='utf-8')
print('compatibility: %d versions, %d routes not supported on one or not tested' % (len(runs), added))
