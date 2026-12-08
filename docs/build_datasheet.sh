#!/bin/bash
# Build the datasheet PDF for Tindie: datasheet (.odt) + schematic (KiCad) as the last page.
# Usage: docs/build_datasheet.sh
# Output: private/release/Short-Circuit_Protector_Datasheet_v<revision>.pdf
# The revision is read from the datasheet's page header ("Revision x.y.z").
# Needs LibreOffice, the KiCad 10 Flatpak, poppler-utils and python3-pypdf.
set -euo pipefail

die() { echo "Error: $*" >&2; exit 1; }
warn() { echo "Warning: $*" >&2; }

root=$(cd "$(dirname "$0")/.." && pwd)
odt=$root/docs/datasheet_r1-1.odt
sch=$root/hardware/short_circuit_protector_r1-1.kicad_sch
out=$root/private/release
py=/usr/bin/python3   # the system Python, so an active conda environment doesn't hide pypdf

[ -f "$odt" ] || die "not found: $odt"
[ -f "$sch" ] || die "not found: $sch"
for c in soffice flatpak pdftotext pdfinfo; do
  command -v "$c" >/dev/null || die "$c is not installed"
done
"$py" -c 'import pypdf' 2>/dev/null || die "pypdf is not installed (sudo apt install python3-pypdf)"

# Only saved changes are exported.
[ ! -e "$root/docs/.~lock.${odt##*/}#" ] || warn "the datasheet is open in LibreOffice; unsaved changes are not included"
[ ! -e "$root/hardware/~${sch##*/}.lck" ] || warn "the schematic is open in KiCad; unsaved changes are not included"

mkdir -p "$out"
tmp=$(mktemp -d "$out/.build.XXXXXX")   # inside home, so the KiCad Flatpak can write to it
trap 'rm -rf -- "${tmp:?}"' EXIT

# Own LibreOffice profile, so this works while LibreOffice is open.
# Lossless, full-resolution images keep the plots sharp.
pdf_opts='pdf:writer_pdf_Export:{"UseLosslessCompression":{"type":"boolean","value":"true"},"ReduceImageResolution":{"type":"boolean","value":"false"},"ExportBookmarks":{"type":"boolean","value":"true"}}'
soffice "-env:UserInstallation=file://$tmp/lo" --headless --convert-to "$pdf_opts" --outdir "$tmp" "$odt" >/dev/null
ds=$tmp/$(basename "$odt" .odt).pdf
[ -s "$ds" ] || die "LibreOffice did not make a PDF"

# The schematic is in KiCad 10 format; the system kicad-cli is version 9 and can't read it.
flatpak run --command=kicad-cli org.kicad.KiCad sch export pdf --no-background-color -o "$tmp/sch.pdf" "$sch" >"$tmp/kicad.log" 2>&1 \
  || { cat "$tmp/kicad.log" >&2; die "KiCad export failed"; }
[ -s "$tmp/sch.pdf" ] || die "KiCad did not make a PDF"

text=$(pdftotext -layout "$ds" -)
revs=$(grep -oP 'Revision \K\d+\.\d+\.\d+(?= */)' <<<"$text" | sort -u)
[ -n "$revs" ] || die "no 'Revision x.y.z /' in the datasheet header"
[ "$(wc -l <<<"$revs")" = 1 ] || die "the page headers show different revisions: $(tr '\n' ' ' <<<"$revs")"
last=$(sed -n '/Revision History/,$p' <<<"$text" | grep -oP '^\s*\d+\.\d+\s+\K\d+\.\d+\.\d+' | tail -1 || true)
[ "$last" = "$revs" ] || warn "header says $revs, but the last Revision History entry is ${last:-missing}"

pdf=$out/Short-Circuit_Protector_Datasheet_v$revs.pdf
# pypdf rather than pdfunite, which drops the bookmarks and writes a damaged xref table.
"$py" - "$ds" "$tmp/sch.pdf" "$tmp/all.pdf" <<'EOF'
import sys
from pypdf import PdfReader, PdfWriter

ds, sch, dest = sys.argv[1:]
w = PdfWriter(clone_from=ds)  # keeps bookmarks and links
n = len(w.pages)
w.append(sch, import_outline=False)
w.add_outline_item(title="Schematic", page_number=n)
w.write(dest)

pages = len(PdfReader(dest).pages)
if pages != n + len(PdfReader(sch).pages):
    sys.exit(f"Error: merged PDF has {pages} pages")
EOF
[ ! -e "$pdf" ] || echo "Replacing the existing v$revs file."
mv -f "$tmp/all.pdf" "$pdf"
echo "Built $pdf ($(pdfinfo "$pdf" | awk '/^Pages/{print $2}') pages)"
