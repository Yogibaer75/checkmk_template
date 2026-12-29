#!/bin/bash
# Baut das MKP eines Plugins und legt es samt Manifest im Git-Index ab.
# Aufruf im Container, im Ordner plugins/ oder local_changes/:
#   ../.devcontainer/build-mkp.sh <plugin> <version>
set -euo pipefail

P=${1:?Aufruf: build-mkp.sh <plugin> <version>}
V=${2:?Aufruf: build-mkp.sh <plugin> <version>}
cd "$(git rev-parse --show-toplevel)"
[ -d "$P" ] || { echo "Plugin $P ist hier nicht ausgecheckt"; exit 1; }

# Nur committeten Stand paketieren
if [ -n "$(git status --porcelain -- "$P")" ]; then
    echo "Bitte zuerst committen:"; git status --short -- "$P"; exit 1
fi

# In welchen Checkmk-Pfad ist dieser Klon eingebunden?
L="$OMD_ROOT/local/lib/python3"
if [ "$P" -ef "$L/cmk_addons/plugins/$P" ]; then PART=cmk_addons_plugins
elif [ "$P" -ef "$L/cmk/plugins/$P" ]; then PART=cmk_plugins
else echo "$P ist nicht in die Site eingebunden"; exit 1; fi

PKG="$OMD_ROOT/var/check_mk/packages_local/$P-$V.mkp"
[ ! -e "$PKG" ] || { echo "$P $V wurde hier schon gebaut, bitte Version erhoehen"; exit 1; }

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
# Metadaten aus dem Manifest, beim ersten Mal aus dem bisherigen MKP
OLD=$(git ls-files -- "$P" | grep -E "^$P/[^/]+\.mkp$" | tail -1 || true)
git show ":$P/$P.manifest" > "$TMP/alt" 2>/dev/null \
    || { [ -n "$OLD" ] && git show ":$OLD" | tar xzO info > "$TMP/alt"; } \
    || echo "{}" > "$TMP/alt"
# Dateiliste aus Git: alles in Unterordnern (plus *.py/py.typed direkt im Plugin), ohne tests/
git ls-files -- "$P" | grep -E "^$P/([^/]+/.+|[^/]+\.py|py\.typed)$" | grep -v "^$P/tests/" > "$TMP/files"
python3 - "$TMP" "$P" "$V" "$PART" "$(omd version -b | sed -E 's/\.[a-z]+$//')" <<'PY'
import ast, pathlib, pprint, sys
tmp, name, version, part, packaged = sys.argv[1:]
tmp = pathlib.Path(tmp)
m = {"author": "", "description": "", "download_url": "", "title": name,
     "version.min_required": "2.5.0", "version.usable_until": None}
m |= ast.literal_eval((tmp / "alt").read_text())
m |= {"name": name, "version": version, "version.packaged": packaged,
      "files": {part: (tmp / "files").read_text().split("\n")[:-1]}}
(tmp / "neu").write_text(pprint.pformat(m) + "\n")
PY

mkp package "$TMP/neu"
mkp release "$P"               # Paket abmelden, Dateien bleiben liegen
git restore -- "$P"            # von mkp geaenderte Dateirechte zuruecksetzen

# Altes MKP und Manifest im Repo durch die neuen ersetzen
{ git ls-files -- "$P" | grep -E "^$P/[^/]+\.(mkp|manifest)$" || true; } | xargs -r -d '\n' git rm -q --cached --sparse --
cp "$PKG" "$P/"; cp "$TMP/neu" "$P/$P.manifest"
git add -f --sparse -- "$P/$P-$V.mkp" "$P/$P.manifest"
git sparse-checkout reapply    # beide Dateien wieder aus dem Ordner nehmen
git status --short -- "$P"
echo "Fertig. Jetzt: git commit -m '$P $V' && git push"
