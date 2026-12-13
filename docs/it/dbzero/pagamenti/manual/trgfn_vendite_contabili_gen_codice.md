## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_gen_codice`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che riceve il numero
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro dell'emittente su cui la distinta è numerata
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la famiglia `DISTINTA_INCASSO`
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la sigla dell'emittente, che entra nel numero
>
> Approfondimento funzioni:
>
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — il motore dei registri che assegna il numero
> * [pagamenti.trgfn_vendite_contabili_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_emittente) — risolve l'emittente prima che il numeratore lo usi
>
> Guide:
>
> * [Numerazione documenti e codici](/guide/numerazione-documenti-e-codici) — il meccanismo dei registri

---

### 🎯 Scopo Principale

Assegna il codice alla distinta contabile quando nasce, prendendolo dal registro del suo
emittente: `DIS-<sigla>-<anno>-<7 cifre>`. Scrive insieme codice, registro e anno, che sono la
chiave del documento.

---

### Il numero viene dal registro dell'emittente

Il numeratore chiama il motore dei registri sulla famiglia `DISTINTA_INCASSO` e sul registro
dell'emittente della distinta, che il trigger dell'emittente ha già risolto. La **sigla**
dell'emittente entra come corpo del numero, e l'anno lo aggiunge il compositore, perché il
registro porta l'anno nel numero.

⭐ L'identità della distinta è la **stringa nuda**, unica: con un registro per emittente, due
emittenti produrrebbero lo stesso `…-2026-0000001`, e a distinguerli è la sigla.

* **Il momento è la nascita**: il codice è la maniglia con cui si lavora la distinta da subito.
  Una bozza annullata lascia un buco nella numerazione, ed è accettato.
* **L'anno viene da `data_contabile`**: una distinta datata 31 dicembre e inserita il 2 gennaio
  è dell'anno vecchio. Senza data il numeratore non fa niente, e parla il vincolo della colonna.
* **Registro, anno e codice si scrivono insieme**: scriverne uno senza gli altri lascerebbe la
  riga a raccontare un sezionale non suo.
* Un emittente senza il registro della famiglia ferma l'inserimento.

---

### Il codice fornito si rispetta

Se la distinta arriva con un codice già scritto, il numeratore non lo tocca, e registro e anno
restano vuoti. Serve alle fixture dei test; nessuna funzione del database passa il codice.

Le distinte numerate prima del registro, coi codici `VC_…` e `SIS_…`, restano così, con registro
e anno vuoti: hanno una forma diversa e non collidono.

---

### ⚠️ Che cosa oggi non copre

* **Il codice fornito lo rispetta per chiunque.** L'applicazione inserisce la tabella
  direttamente, e può scrivere un codice qualsiasi, anche un `DIS-…` che il registro non ha
  ancora emesso: quando il registro ci arriva, l'inserimento di quella distinta fallisce
  sull'unicità del codice.
* **Dopo la nascita il numero non è difeso.** Il numeratore scatta solo all'inserimento, e
  nessun guard ferma le modifiche: codice, registro e anno si riscrivono, e una distinta che
  cambia data contabile o emittente tiene l'anno e la sigla di prima.

---

### Codici errore

* `E_CONFIG_MANCANTE` — l'emittente non ha il registro della famiglia `DISTINTA_INCASSO`; lo
  solleva il motore dei registri.

---

### Test

* `db/pgtap/pagamenti/test-distinta-numerazione-registro-v1.sql` — la forma del numero e la
  composizione sui valori, il progressivo per emittente senza collisioni fra emittenti, i due
  anni da `data_contabile`, il codice fornito rispettato con registro e anno vuoti, e il
  presidio che le funzioni che creano distinte non passino il codice.
* `db/pgtap/pagamenti/test-fn-crea-distinta-correzione.sql` — la correzione numerata sullo stesso
  registro dell'originale, col progressivo successivo.

---

### Note di migrazione

* 2026-09-15 — il codice smette di nascere da un default di colonna (`VC_…`, e `SIS_…` sulle
  sistemazioni) e diventa un numero di registro.
* 2026-10-20 — la famiglia di numerazione si chiama `DISTINTA_INCASSO` (era `DISTINTA`).

---

{% include-markdown "signature-core.md" %}
