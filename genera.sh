#!/bin/sh
# sh genera.sh               tutte le pagine
# sh genera.sh nomefile.md   solo quella, cercata in tutte le cartelle di md/
#
# Da md/ alle pagine del sito:
#   md/analisi/<nome>.md   analisi/<nome>/
#   md/scritti/<nome>.md   scritti/<nome>/
#   md/progetti/<nome>.md  solo una voce in elenco, che porta a "link"
# Poi, in ogni caso, scrive gli elenchi delle tre sezioni, le ultime uscite nella home
# e sitemap.txt, l'elenco degli indirizzi per i motori di ricerca.
# Ogni figura è un pulsante che apre la stessa immagine ingrandita (popover).
set -eu
cd "$(dirname "$0")"
recenti=5

pandoc() { command pandoc "$@"; }
pandoc --version >/dev/null 2>&1 || pandoc() { mise x pandoc@latest -- pandoc "$@"; }

# il file scelto si può scrivere con o senza cartella e .md
scelto='*'
[ $# -eq 0 ] || scelto=$(basename "$1" .md)
if [ $# -gt 1 ] || ! ls md/*/$scelto.md >/dev/null 2>&1; then
	echo "uso: sh genera.sh [nomefile.md], con un file fra questi:" >&2
	ls md/*/*.md >&2
	exit 1
fi

if grep -n '—\|–' index.html md/*/$scelto.md; then
	echo 'trattini lunghi: correggili e rilancia' >&2
	exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# campo <file> <nome>: legge una riga del blocco iniziale, senza virgolette
campo() { sed -n "2,/^---\$/s/^$2: *//p" "$1" | sed 's/^"\(.*\)"$/\1/'; }

# "ottobre 2026" diventa "2026-10", "5 ottobre 2026" diventa "2026-10-05"
iso() {
	giorno=
	case $1 in
	[1-9]\ * | [12][0-9]\ * | 3[01]\ *) giorno=${1%% *} && set -- "${1#* }" ;;
	esac
	n=1
	for m in gennaio febbraio marzo aprile maggio giugno luglio agosto \
		settembre ottobre novembre dicembre; do
		[ "$m" = "${1% *}" ] && printf '%s-%02d' "${1#* }" "$n" &&
			{ [ -z "$giorno" ] || printf -- '-%02d' "$giorno"; } && return
		n=$((n + 1))
	done
	return 1
}

# voci <radice>: da righe di $tmp/voci a HTML
voci() {
	awk -F '\t' -v radice="$1" '{
		printf "  <dt id=\"%s\"><a href=\"%s\">%s</a></dt>\n", $2, $6 ? $6 : radice $3 "/" $2 "/", $4
		printf "  <dd class=\"meta\">"
		n = split($8, s, " ")
		for (i = 1; i <= n; i++) printf "<a href=\"%s%s/\">/%s</a> ", radice, s[i], s[i]
		printf "· <time datetime=\"%s\">%s</time></dd>\n", $1, $5
		printf "  <dd>%s%s</dd>\n", $9, $7 ? " <a href=\"" $7 "\">Codice</a>" : ""
	}'
}

for f in md/analisi/*.md md/scritti/*.md md/progetti/*.md; do
	nome=$(basename "$f" .md)
	case $f in
	md/scritti/*) sezione=scritti tutti='Tutti gli scritti' ;;
	md/progetti/*) sezione=progetti ;;
	*) sezione=analisi tutti='Tutte le analisi' ;;
	esac
	dove=$sezione/$nome
	genera=si
	[ "$scelto" = '*' ] || [ "$scelto" = "$nome" ] || genera=
	# un testo mai generato resta fuori dagli elenchi: il link sarebbe rotto
	[ "$genera" ] || [ "$sezione" = progetti ] || [ -f "$dove/index.html" ] || continue

	titolo=$(campo "$f" nome) data=$(campo "$f" data) descrizione=$(campo "$f" descrizione)
	link=$(campo "$f" link) codice=$(campo "$f" codice) sezioni=$(campo "$f" sezioni)
	if [ -z "$titolo" ] || [ -z "$descrizione" ] || ! quando=$(iso "$data"); then
		echo "$f: servono nome, descrizione e data (mese anno, o giorno mese anno)" >&2
		exit 1
	fi
	# il giorno serve solo a ordinare: sulle pagine restano mese e anno
	data=${data#[0-9] } data=${data#[0-9][0-9] }
	printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$quando" "$nome" "$sezione" "$titolo" \
		"$data" "$link" "$codice" "${sezioni:-$sezione}" "$descrizione" >>"$tmp/tutte"
	[ "$sezione" != progetti ] && [ "$genera" ] || continue

	mkdir -p "$dove"
	pandoc "$f" -f markdown-implicit_figures -t html5 --wrap=none --template modello.html \
		-M pagetitle="$(sed -n 's/^# //p' "$f" | head -n 1)" -M description="$descrizione" \
		-M data="$data" -M percorso="$dove" -M sezione="$sezione" -M tutti="$tutti" \
		-V radice=../../ -V "in-$sezione=true" |
		sed -E -e 's|src="figures/|src="../../md/figures/|' \
			-e 's|<img src="[^"]*/([^/"]*)\.png"[^>]*>|<button popovertarget="\1">&</button><span id="\1" popover><button popovertarget="\1">&</button></span>|g' >"$dove/index.html"
	echo "$dove"
done

# dalla più recente; nello stesso mese decide il giorno, se c'è, poi il nome del file
LC_ALL=C sort -r "$tmp/tutte" >"$tmp/voci"

for sezione in analisi progetti scritti; do
	case $sezione in
	analisi) titolo=Analisi descrizione='Analisi di Niccolò Sabato su temi sociali, a partire da dati pubblici, con grafici e fonti.' ;;
	progetti) titolo=Progetti descrizione='App, giochi e altri progetti software di Niccolò Sabato, con i link per provarli e il codice.' ;;
	scritti) titolo=Scritti descrizione='Scritti di Niccolò Sabato su tecnologia, mente, lavoro e società.' ;;
	esac
	mkdir -p "$sezione"
	{
		printf '## /%s\n\n```{=html}\n<dl>\n' "$sezione"
		awk -F '\t' -v s="$sezione" 'index(" " $8 " ", " " s " ")' "$tmp/voci" | voci ../
		printf '</dl>\n```\n'
	} | pandoc -f markdown -t html5 --wrap=none --template modello.html \
		-M pagetitle="$titolo" -M description="$descrizione" \
		-M percorso="$sezione" -V radice=../ -V "in-$sezione=page" >"$sezione/index.html"
	echo "$sezione"
done

{
	echo '<dl>'
	head -n "$recenti" "$tmp/voci" | voci ''
	echo '</dl>'
} >"$tmp/recenti"
sed -e "/<!-- recenti/r $tmp/recenti" -e '/<!-- recenti/,/<!-- fine recenti/{/<!--/!d;}' index.html >"$tmp/home"
cat "$tmp/home" >index.html
echo home

{
	printf '%s\n' "" analisi/ progetti/ scritti/
	# dei progetti solo quelli su questo dominio
	awk -F '\t' -v sito=https://ncsabato.com/ '
		$3 != "progetti" { print $3 "/" $2 "/" }
		$3 == "progetti" && index($6, sito) == 1 { print substr($6, length(sito) + 1) }' "$tmp/voci"
} | sed "s|^|https://ncsabato.com/|" >sitemap.txt
echo sitemap.txt
