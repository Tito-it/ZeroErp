## 📘 Documentazione Concettuale – Tabella `shop.articoli_vendibili`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo, comune a tutte le aziende
> * [shop.articoli_vendibili_categorie](/dbzero/shop/tabelle/articoli_vendibili_categorie) — le categorie della riga
> * [shop.categorie](/dbzero/shop/tabelle/categorie) — l'elenco delle categorie
> * [catalogo.articoli_immagini](/dbzero/catalogo/tabelle/articoli_immagini) — le immagini che il negozio mostra
>
> Approfondimento viste:
>
> * [shop.vw_articoli_vendibili_lista](/dbzero/shop/views/vw_articoli_vendibili_lista) — la lista dell'operatore
>
> Approfondimento funzioni:
>
> * [shop.fn_vendibile_scrivi](/dbzero/shop/funzioni/fn_vendibile_scrivi) — l'unico verbo che la scrive
> * [shop.fn_articoli_in_vista](/dbzero/shop/funzioni/fn_articoli_in_vista) — la regola intera di ciò che il cliente vede
> * [shop.fn_prezzo](/dbzero/shop/funzioni/fn_prezzo) — legge il segno dell'omaggio
> * [catalogo.fn_articolo_usato](/dbzero/catalogo/funzioni/fn_articolo_usato) — non conta questa tabella fra gli usi dell'articolo
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — la vetrina: che cosa si mette in vendita e chi lo decide
> * [Uso di «obsoleto»](/guide/uso-di-obsoleto) — l'articolo ritirato esce anche dalla vetrina

---

### 🎯 Scopo Principale

`shop.articoli_vendibili` dice **che cosa è in vendita** nel negozio dell'area clienti: una riga per articolo e azienda,
che risponde sì o no.

L'articolo resta comune a tutte le aziende; qui sta la sola scelta di venderlo dal negozio. Entra in vetrina la sola
merce.

---

### ⭐ La riga dell'azienda vince su quella comune

L'azienda è facoltativa. La riga senza azienda vale per tutte, e la scrive il solo super admin. La riga di un'azienda
vale per lei e **vince** su quella comune, in tutti e due i versi: può mettere in vendita ciò che la riga comune non
vende, e può togliere dalla sua vetrina ciò che la riga comune vende.

Per questo la tabella dice sì o no, e la sola presenza della riga non basta: il «no» di un'azienda è un'informazione,
e si perderebbe cancellando la riga.

Anche le categorie seguono la riga che vince, senza sommarsi: l'azienda che ha una riga sua mostra l'articolo nelle
categorie di quella riga, e non in quelle della riga comune.

---

### ⚠️ «In vendita» non vuol dire che il cliente lo vede

Il sì di questa tabella è una delle condizioni. Perché un cliente veda l'articolo servono anche l'articolo attivo, un
listino attivo dell'azienda per la sua utility che lo porti, e una riga d'ordine che lo accetterebbe (non ritirato, non
solo componente, non un kit senza distinta). La regola intera sta in `shop.fn_articoli_in_vista`, ed è la stessa per
catalogo, carrello e conferma.

---

### L'omaggio lo decide l'azienda

`omaggio` rende ordinabile un articolo col prezzo a zero, e al cliente lo mostra come omaggio. Senza il segno un prezzo a
zero non è ordinabile: è un listino da correggere, e il negozio non lo regala. Con un prezzo maggiore di zero il segno
non fa niente.

Il segno sta solo sulla riga di un'azienda: la riga comune non lo porta.

---

### È anagrafica dell'articolo, non un suo uso

Mettere in vendita un articolo non lo rende «usato»: non ne ferma la modifica né lo spegnimento, e se l'articolo viene
cancellato la riga se ne va con lui. Articolo e azienda della riga non cambiano dopo la nascita.

---

### Chi la scrive e chi la legge

La scrive solo `shop.fn_vendibile_scrivi`, che in un gesto scrive il sì o no, l'omaggio e le categorie. L'applicazione ha
la tabella in sola lettura; la row level security la mostra alla sola veste `OPERATORE`, per le aziende del suo
perimetro più la riga comune. Il cliente non la legge: riceve il catalogo dalle funzioni del negozio.

---

### Codici errore

* `E_SHOP_ARTICOLO_NON_MERCE` — si mette in vendita un articolo che non c'è o che non è merce. Togliere dalla vendita
  vale sempre.
* `E_SHOP_OMAGGIO_SOLO_AZIENDA` — l'omaggio sulla riga comune.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la riga comune scritta da chi non è super admin.
* `E_SCOPE_EMITTENTE` — la riga di un'azienda fuori dal perimetro dell'operatore.
* `E_COLONNA_NON_MODIFICABILE` — il cambio di articolo o di azienda dopo la nascita.

---

### Test

* `db/pgtap/shop/test-negozio-letture-e-prezzo-v1.sql` (2, 13-22) — che cosa si vede, lo zero e l'omaggio, il servizio che non si vende, la riga comune riservata
  al super admin, la riga che vince nei due versi.
* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` (9, 35-36) — la riga non più in vendita ferma la conferma; il cliente non legge la tabella da sé.
* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (7-11, 14) — la lista dell'operatore e chi la vede.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
