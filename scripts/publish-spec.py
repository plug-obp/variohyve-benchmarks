#!/usr/bin/env python3
"""Copy a tagged mdBook and publish source links in its HTML and optional PDF."""
import argparse
import html
from pathlib import Path
import posixpath
import re
import shutil
from urllib.parse import quote, unquote, urlsplit

REFERENCES = {
    'docs/conformance.md': 'conformance.html',
    'docs/evals/preview-0110.md': 'vm-measurements.html',
    'vh-source/lib/native-exceptions/README.md': 'native-exceptions.html',
    'vh-source/lib/native-recovery/README.md': 'native-recovery.html',
    'examples/world-first/README.md': 'world-first.html',
}

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--source', required=True, type=Path)
parser.add_argument('--commit', required=True)
parser.add_argument('--version', required=True)
parser.add_argument('--pdf', metavar='FILENAME', help='new PDF in docs/spec/book to publish with resolved links (requires pypdf)')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
assert re.fullmatch('[0-9a-f]{40}', args.commit)
book = args.source / 'docs/spec/book'


def source_target(url):
    source = posixpath.normpath(posixpath.join('docs/spec/src', unquote(url.path)))
    if source.endswith('.html'):
        source = source[:-5] + '.md'
    if source.startswith(('/', '../')) or not (args.source / source).is_file():
        raise ValueError(f'Unknown specification source link: {url.geturl()}')
    suffix = ('#' + url.fragment) if url.fragment else ''
    if source in REFERENCES:
        return f'/variohyve-benchmarks/preview/versions/{args.version}/reference/{REFERENCES[source]}{suffix}', False
    return 'https://github.com/plug-obp/variohyve/blob/' + args.commit + '/' + quote(source, safe='/') + suffix, True


if args.pdf:
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import NameObject, TextStringObject

    if Path(args.pdf).name != args.pdf or not args.pdf.endswith('.pdf'):
        parser.error('--pdf takes a PDF filename within the book output')
    destination = root / 'spec' / args.pdf
    if destination.exists():
        parser.error(f'PDF already exists: {destination}. Choose a new dated filename.')
    writer = PdfWriter(clone_from=PdfReader(book / args.pdf))
    mapped = 0
    for pdf_page in writer.pages:
        for entry in pdf_page.get('/Annots', []):
            annotation = entry.get_object()
            action = annotation.get('/A', {})
            if action.get('/S') != '/URI':
                continue
            url = urlsplit(action['/URI'])
            if url.scheme or url.netloc or not url.path:
                continue
            target, private = source_target(url)
            if private:
                annotation[NameObject('/Contents')] = TextStringObject('Private source repository; access required')
            else:
                target = 'https://obpcdl.org' + target
            action[NameObject('/URI')] = TextStringObject(target)
            mapped += 1
    with destination.open('xb') as output:
        writer.write(output)
    print(f'Published {destination.name} with {mapped} resolved PDF links.')

# HTML-only publication also retains all dated PDFs already in the site.
shutil.copytree(book, root / 'spec', dirs_exist_ok=True, ignore=shutil.ignore_patterns('*.pdf'))
count = 0
for page in (root / 'spec').glob('*.html'):
    def link(match):
        global count
        prefix, href, attrs, label, end = match.groups()
        url = urlsplit(html.unescape(href))
        if url.scheme or not url.path or (page.parent / unquote(url.path)).exists():
            return match[0]
        target, private = source_target(url)
        note = ' <small>(source access required)</small>' if private else ''
        count += int(private)
        return prefix + html.escape(target, quote=True) + attrs + label + end + note
    source_html = re.sub(r'(<a\b[^>]*href=")([^"]+)("[^>]*>)(.*?)(</a>)', link, page.read_text(), flags=re.S)
    page.write_text(source_html)
print(f'Published mdBook; labelled {count} source-only links. Historical PDFs retained.')
