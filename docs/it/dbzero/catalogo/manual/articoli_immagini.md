## 📘 Documentazione Concettuale – Tabella `catalogo.articoli_immagini`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo dell'immagine
> * [config.articoli_immagini_formati](/dbzero/config/tabelle/articoli_immagini_formati) — i formati ammessi
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — la stessa forma, per l'immagine di un soggetto
> * [config.parameters](/dbzero/config/tabelle/parameters) — il parametro `articolo_immagine_upload_max_mb`, il peso massimo del file
>
> Approfondimento funzioni:
>
> * [catalogo.fn_aggiungi_immagine_articolo](/dbzero/catalogo/funzioni/fn_aggiungi_immagine_articolo) — aggiunge un'immagine in coda
> * [catalogo.fn_ordina_immagini_articolo](/dbzero/catalogo/funzioni/fn_ordina_immagini_articolo) — l'ordine, e quale è la principale
> * [catalogo.fn_togli_immagine_articolo](/dbzero/catalogo/funzioni/fn_togli_immagine_articolo) — toglie, e rende la chiave del file da cancellare
> * [shop.fn_articolo](/dbzero/shop/funzioni/fn_articolo) — la scheda che il cliente legge
> * [shop.fn_catalogo](/dbzero/shop/funzioni/fn_catalogo) — il catalogo, con l'immagine principale
> * [catalogo.fn_articolo_usato](/dbzero/catalogo/funzioni/fn_articolo_usato) — non conta le immagini fra gli usi dell'articolo
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — le immagini nel catalogo e nella scheda

---

### 🎯 Scopo Principale

`catalogo.articoli_immagini` contiene le **immagini di un articolo**: quante servono, in ordine, con una principale.

Sono dell'articolo, e quindi comuni a tutte le aziende. Le mostra il negozio dell'area clienti: la principale accanto
all'articolo nel catalogo, tutte nella scheda.

---

### La riga descrive il file, che sta altrove

Il file dell'immagine sta nello storage dell'applicazione. La riga ne tiene la descrizione: tipo, nome, peso, la chiave
con cui ritrovarlo e la sua impronta.

L'impronta fa da versione per chi scarica l'immagine: se il file cambia, cambia lei. Due articoli possono avere la
stessa immagine, e quindi la stessa impronta; la chiave nello storage invece è di una riga sola.

---

### ⭐ Chi toglie l'immagine riceve la chiave del file

Database e storage non stanno nella stessa transazione. Il verbo che toglie un'immagine rende la chiave del suo file,
perché chi chiama lo cancelli dopo che la transazione è andata a buon fine: prima, un errore lascerebbe una riga che
nomina un file sparito.

Per la stessa ragione un articolo con delle immagini non si può cancellare: la cancellazione a cascata lascerebbe i
file nello storage senza una riga che li nomini. Prima si tolgono le immagini, una per una, dal verbo.

---

### Una principale, sempre

La prima immagine di un articolo nasce principale. Togliendo la principale lo diventa la prima che resta. Riordinando,
la principale è quella indicata, o la prima dell'elenco. Un articolo con delle immagini ne ha quindi sempre una
principale, e mai due.

L'ordine si dà per intero: chi riordina manda tutte le immagini dell'articolo, una volta ciascuna.

---

### Senza storico, e senza fermare l'articolo

Non ha versioni: una versione nominerebbe un file che non c'è più. Chi ha messo un'immagine e quando lo dice l'audit.

Le immagini sono anagrafica dell'articolo e non un suo uso: non lo rendono «usato», non ne fermano lo spegnimento, e si
cambiano anche ad articolo spento.

---

### Chi le scrive e chi le legge

Le scrivono solo i tre verbi, e li usa chi ha il livello di scrittura sull'articolo. L'applicazione ha la tabella in
sola lettura, aperta a ogni operatore come l'articolo.

Il cliente non legge la tabella: riceve le immagini dal negozio, per i soli articoli che vede.

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello di scrittura sull'articolo.
* `E_ARTICOLO_NOT_FOUND` — l'articolo non c'è.
* `E_ARTICOLO_IMMAGINE_FORMATO_NON_AMMESSO` — il tipo del file non è fra i formati ammessi.
* `E_ARTICOLO_IMMAGINI_ELENCO_NON_VALIDO` — l'elenco per l'ordine non porta tutte le immagini una volta sola, o la
  principale indicata non ne fa parte.
* `E_ARTICOLO_IMMAGINE_NON_TROVATA` — l'immagine da togliere non c'è.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la descrizione del file è incompleta.
* `E_COLONNA_NON_MODIFICABILE` — il cambio dell'articolo di un'immagine.

---

### Test

* `db/pgtap/catalogo/test-articolo-immagini-e-testi-v1.sql` (1-16, 21, 23) — i formati, chi scrive, l'aggiunta in coda, l'ordine, la principale, la chiave resa da
  chi toglie, ciò che il cliente riceve nella scheda e nel catalogo.
* `db/pgtap/shop/test-negozio-liste-operatore-v1.sql` (9) — le immagini contate nella lista degli articoli in vendita.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.

---

{% include-markdown "signature-core.md" %}
