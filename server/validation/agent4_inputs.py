"""Agent 4 input selection and immutable source snapshots. No CAD execution."""
import hashlib
import json
import re
import shutil
from pathlib import Path


IDENTIFIER = r'[A-Za-z_][A-Za-z0-9_$]*'


def identifier(value):
    if not isinstance(value, str) or not re.fullmatch(IDENTIFIER, value):
        raise ValueError('Expected a simple HDL identifier: ' + repr(value))
    return value


def read_json(path):
    return json.loads(Path(path).read_text())


def file_digest(path):
    with Path(path).open('rb') as stream:
        result = hashlib.sha256()
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            result.update(block)
    return result.hexdigest()


def file_rows(paths):
    return [dict(path=str(Path(p).resolve()), sha256=file_digest(p)) for p in paths]


def verify_rows(rows):
    for row in rows:
        if file_digest(row['path']) != row['sha256']:
            raise ValueError('Input or proof configuration changed: ' + row['path'])


def unique_files(paths):
    result = [Path(p).resolve() for p in paths]
    if not result or len(result) != len(set(result)):
        raise ValueError('A nonempty, unique source list is required')
    for path in result:
        if not path.is_file():
            raise ValueError('Missing source file: ' + str(path))
    return result


def relative_to(base, path):
    return (Path(base) / path).resolve()


def source_list(inputs, explicit=(), excluded=()):
    """Manifests preserve order; directory discovery never filters source names."""
    manifests = []
    for item in inputs:
        path = Path(item).resolve()
        candidate = path / 'manifest.json' if path.is_dir() else path
        if candidate.suffix.lower() == '.json' and candidate.is_file():
            manifests.append(candidate)
    if len(manifests) > 1:
        raise ValueError('Select at most one source manifest')
    manifest = read_json(manifests[0]) if manifests else {}
    if manifest:
        if manifest.get('path_base', 'manifest_directory') != 'manifest_directory':
            raise ValueError('Unsupported manifest path_base')
        declared = manifest.get('rtl_files')
        if not isinstance(declared, list) or not declared:
            raise ValueError('Manifest must contain rtl_files')
        files = unique_files([relative_to(manifests[0].parent, p) for p in declared])
        if explicit and [Path(p).resolve() for p in explicit] != files:
            raise ValueError('Explicit source list conflicts with manifest order/inventory')
    elif explicit:
        files = unique_files(explicit)
    else:
        excluded = {Path(p).resolve() for p in excluded}
        selected = []
        for item in inputs:
            path = Path(item).resolve()
            if path.is_dir():
                # Prune artifact directories, not HDL names or module names.
                import os
                def inaccessible(error):
                    raise error
                for root, dirs, names in os.walk(str(path), onerror=inaccessible):
                    dirs[:] = sorted(d for d in dirs if not d.startswith('.') and d not in
                                     ('verification_reports', '__pycache__', 'eqy_work'))
                    selected.extend(Path(root) / n for n in sorted(names)
                                    if Path(n).suffix.lower() in ('.v', '.sv'))
            else:
                selected.append(path)
        files = unique_files([p for p in selected if p.resolve() not in excluded])
    for item in inputs:
        path = Path(item).resolve()
        if path.is_file() and path not in files and path not in manifests:
            raise ValueError('Positional source omitted by explicit source inventory: ' + str(path))
    return files, manifest, manifests


def implementation(handoff=None, netlists=(), libraries=(), top=None, mapping=None):
    """Read only the LEC manifest, designated netlists and functional libraries.

    Synthesis scripts, logs and setup summaries are deliberately never opened.
    """
    metadata, metadata_files = {}, []
    if handoff:
        path = Path(handoff).resolve()
        if path.is_dir():
            candidates = [path / n for n in ('lec_handoff.json', 'backend_lec_handoff.json')
                          if (path / n).is_file()]
            if len(candidates) != 1:
                raise ValueError('Select one explicit LEC handoff JSON')
            path = candidates[0]
        metadata, metadata_files = read_json(path), [path]
        base = path.parent
    else:
        base = Path.cwd()
    impl = metadata.get('implementation', {})
    declared = impl.get('netlist_files') or ([impl['netlist']] if impl.get('netlist') else [])
    declared = [relative_to(base, p) for p in declared]
    selected = [Path(p).resolve() for p in netlists]
    if selected and declared and selected != declared:
        raise ValueError('Explicit netlists conflict with LEC handoff')
    files = unique_files(selected or declared)
    libs = list(dict.fromkeys([Path(p).resolve() for p in libraries] +
                             [relative_to(base, p) for p in metadata.get('synthesis', {}).get('library_files', [])]))
    for lib in libs:
        if not lib.is_file():
            raise ValueError('Missing functional library: ' + str(lib))
    if top and impl.get('top') and top != impl['top']:
        raise ValueError('Implementation top conflicts with LEC handoff')
    rows = file_rows(files)
    if impl.get('hash') and (len(rows) != 1 or impl['hash'] != rows[0]['sha256']):
        raise ValueError('Netlist hash differs from LEC handoff')
    if impl.get('hashes') and {str(relative_to(base, p)): h for p, h in impl['hashes'].items()} != {
            r['path']: r['sha256'] for r in rows}:
        raise ValueError('Netlist hash inventory differs from LEC handoff')
    port_map = mapping if mapping is not None else impl.get('port_map', {})
    if not isinstance(port_map, dict):
        raise ValueError('Port map must be a JSON object')
    for a, b in port_map.items():
        identifier(a)
        identifier(b)
    return dict(files=files, libraries=libs, top=top or impl.get('top'), port_map=port_map,
                parameters=impl.get('parameters', {}), metadata_files=metadata_files,
                reference=metadata.get('reference', {}))


class Snapshot:
    """Mirror source paths so relative literal includes retain their meaning."""
    def __init__(self, root, include_dirs=()):
        self.root = Path(root)
        self.include_dirs = [Path(p).resolve() for p in include_dirs]
        if any(not p.is_dir() for p in self.include_dirs):
            raise ValueError('Include directory does not exist')
        self.originals, self.copies = {}, {}

    def target(self, source):
        return self.root / str(Path(source).resolve()).lstrip('/')

    def copy(self, source, hdl=True):
        source = Path(source).resolve()
        if source in self.originals:
            return self.target(source)
        before = file_digest(source)
        target = self.target(source)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(str(source), str(target))
        if file_digest(target) != before or file_digest(source) != before:
            raise ValueError('Input changed while snapshotting: ' + str(source))
        self.originals[source] = dict(path=str(source), sha256=before)
        self.copies[source] = dict(path=str(target), sha256=before)
        if hdl:
            text = re.sub(r'/\*.*?\*/|//[^\n]*', '', source.read_text(), flags=re.S)
            for expression in re.findall(r'`include\s+([^\n]+)', text):
                match = re.fullmatch(r'"([^"\n]+)"\s*', expression)
                if not match or Path(match[1]).is_absolute():
                    raise ValueError('Only relative literal HDL includes are supported: ' + str(source))
                include = next((p / match[1] for p in [source.parent] + self.include_dirs
                                if (p / match[1]).is_file()), None)
                if include is None:
                    raise ValueError('Unresolved include: ' + expression)
                self.copy(include)
        return target

    def verify(self):
        verify_rows(list(self.originals.values()) + list(self.copies.values()))
