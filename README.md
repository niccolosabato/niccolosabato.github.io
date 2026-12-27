# niccolosabato.github.io

Il mio sito personale: analisi, progetti e scritti.
Live: <https://niccolosabato.github.io/>

HTML scritto a mano e un foglio di stile. Niente JavaScript, font da scaricare
o statistiche sulle visite. I colori vengono da `pic.png`, che è grande 16x16
pixel e viene ingrandita dal browser.

```
index.html     la home
stile.css      lo stile di tutte le pagine
md/            i testi di analisi e scritti, con le figure
modello.html   il modello delle pagine generate
genera.sh      da md/ ad analisi/ e scritti/ (serve pandoc)
```

## Modificare il sito

Progetti e testi della home si cambiano direttamente in `index.html`.

Per un'analisi nuova si crea `md/<nome>.md`, con in testa un blocco `---` che
contiene la riga `data: mese anno` e subito dopo `# Titolo`. Le figure vanno in
`md/figures/<nome>/`, gli scritti in `md/scritti/`. Nella home ogni voce ha mese
e anno di pubblicazione, dalla più recente alla più vecchia. Poi si lancia
`./genera.sh` e si aggiunge il link in `index.html`. Le pagine in `analisi/` e
`scritti/` vengono riscritte ogni volta, quindi si corregge sempre il Markdown.

Anteprima in locale: `python3 -m http.server`.
