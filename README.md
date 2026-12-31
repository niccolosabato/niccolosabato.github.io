# niccolosabato.github.io

Il mio sito personale: analisi, progetti e scritti.
Live: <https://ncsabato.com/>

HTML e CSS semplice. Niente JavaScript, font da scaricare
o statistiche sulle visite. I colori vengono da `pic.png`

```
index.html     la home, con le ultime uscite
stile.css      lo stile di tutte le pagine
md/            i testi di analisi e scritti, le schede dei progetti, le figure
modello.html   il modello delle pagine generate
genera.sh      da md/ ad analisi/, progetti/ e scritti/ (serve pandoc)
favicon.*      l'icona del sito, è pic.png ingrandita
sitemap.txt    gli indirizzi per i motori di ricerca, la scrive genera.sh
robots.txt     dice ai motori di ricerca dove trovare la sitemap
CNAME          il dominio, lo legge GitHub Pages
```

## Modificare il sito

Ogni contenuto è un file in `md/` e comincia con un blocco come questo:

```
---
nome: "Titolo breve, per gli elenchi"
data: ottobre 2026
descrizione: "Due o tre frasi, su una riga sola e senza virgolette doppie."
---
```

Nella `data` si può mettere anche il giorno (`5 ottobre 2026`): sulle pagine non si
vede, ma decide l'ordine fra le uscite dello stesso mese.

- **Analisi:** `md/analisi/<nome>.md`, con `# Titolo` subito dopo il blocco e le figure
  in `md/figures/<nome>/`.
- **Scritti:** lo stesso, in `md/scritti/`.
- **Progetti:** `md/progetti/<nome>.md`, solo il blocco, con in più `link:` e,
  se è pubblico, `codice:`.

Una voce sta nella sezione della sua cartella. Per metterla in più sezioni si
aggiunge al blocco, per esempio, `sezioni: analisi progetti`.

Poi si lancia lo script:

```
sh genera.sh                 rigenera tutte le pagine
sh genera.sh nomefile.md     solo quella, che sia un'analisi o uno scritto
```

In entrambi i casi riscrive anche gli elenchi delle sezioni e le ultime cinque
uscite nella home, dalla più recente, e aggiorna `sitemap.txt`. Le pagine in `analisi/`,
`progetti/` e `scritti/` non si toccano a mano. Il resto della home si modifica
in `index.html`.

Anteprima in locale: `python3 -m http.server`.
