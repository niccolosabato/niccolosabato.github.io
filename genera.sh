#!/bin/sh
# md/<nome>.md diventa analisi/<nome>/, md/scritti/<nome>.md diventa scritti/<nome>/
set -eu
cd "$(dirname "$0")"

pandoc() { command pandoc "$@"; }
pandoc --version >/dev/null 2>&1 || pandoc() { mise x pandoc@latest -- pandoc "$@"; }

if grep -n '—\|–' index.html md/*.md md/scritti/*.md; then
	echo 'trattini lunghi: correggili e rilancia' >&2
	exit 1
fi

for f in md/*.md md/scritti/*.md; do
	nome=$(basename "$f" .md)
	case $f in
	md/scritti/*) dove=scritti/$nome tipo='Testo di opinione' ;;
	*) dove=analisi/$nome tipo=Analisi ;;
	esac
	titolo=$(sed -n 's/^# //p' "$f" | head -n 1)
	# la descrizione è il primo paragrafo di testo
	descrizione=$(awk 'BEGIN { RS = "" } !/^(#|---|!|\|)/ { gsub(/\n/, " "); gsub(/\*/, ""); print; exit }' "$f")
	mkdir -p "$dove"
	pandoc "$f" -f markdown-implicit_figures -t html5 --wrap=none --template modello.html \
		-M pagetitle="$titolo" -M description="$descrizione" -M percorso="$dove" -M tipo="$tipo" |
		sed 's|src="figures/|src="../../md/figures/|' >"$dove/index.html"
	echo "$dove"
done
