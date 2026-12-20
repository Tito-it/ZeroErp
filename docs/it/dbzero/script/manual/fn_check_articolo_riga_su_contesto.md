## 📘 Documentazione Concettuale – Funzione `script.fn_check_articolo_riga_su_contesto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — le regole, documento per documento
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — il contesto che riceve
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — la riga intera, che parte da questa
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — «è merce», per ordine e bolla
> * [catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi) — il picker

---

### 🎯 Scopo Principale

I motivi per cui un articolo non può stare in una riga di un documento già letto: per un articolo
e il contesto di un documento, l'elenco ordinato dei motivi, `[]` se l'articolo è ammesso.

Le regole, il loro ordine e i codici sono quelli scritti in
[script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga): questa funzione è
il suo corpo, staccato dalla lettura del documento. La check di riga la chiama dopo aver costruito
il contesto; il picker costruisce il contesto una volta e la chiama per ogni articolo trovato. Una
regola, due chiamanti.

---

### Il contesto viene da una sola funzione

* Il contesto si costruisce **solo** con
  [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto): la
  grammatica delle chiavi è quella. Un contesto senza documento solleva `E_PARAMETRO_INVALIDO`.
* `p_natura_vendita_id`: la natura congelata della riga, se il chiamante la passa; altrimenti
  quella dell'articolo, come per una riga che ancora non esiste.
* `p_scelta_nuova`: solo una scelta nuova fa dell'articolo ritirato un motivo.
* Articolo nullo o inesistente: nessun motivo, parla la FK.

---

### Un motivo costruito una volta, messo al suo posto

Il kit senza una distinta da oggi in poi
([catalogo.fn_articolo_padre_di_distinta_da_oggi](/dbzero/catalogo/funzioni/fn_articolo_padre_di_distinta_da_oggi))
è il secondo motivo di preventivo, ordine, bolla e delle righe di offerta e contratto che vendono
(`E_ARTICOLO_KIT_SENZA_COMPONENTI`). Si costruisce una volta, e i due rami lo aggiungono ognuno al
suo posto, dopo il solo componente.

---

### Ordine e bolla: la merce e l'articolo-onere

Ordine e bolla ammettono la merce e l'articolo-onere (quello con una causale d'onere). Un servizio
che non è un onere resta fuori con `E_RIGA_NATURA_NON_AMMESSA`. «È merce» è il building block
[script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce), sulla natura giudicata.
Che l'onere sia un addebito e non un bene lo garantisce l'articolo
([catalogo.trgfn_articoli_guard_onere_natura](/dbzero/catalogo/funzioni/trgfn_articoli_guard_onere_natura)).

---

### ⚠️ Che cosa oggi non copre

* Su offerta e contratto il motivo della tipologia fuori dalla utility viene da
  `script.fn_check_riga_erogazione`, che lo costruisce **senza `reason_key`**: concatenato
  nell'elenco, è l'unico motivo che non porta la chiave che l'interfaccia traduce.

---

### Test

* `db/pgtap/script/test-ammissione-articoli-onere-righe-v1.sql` — l'articolo-onere su ordine e
  bolla.
* `db/pgtap/vendite/test-contratto-righe-lista-v1.sql` — i motivi delle righe di contratto.
* `db/pgtap/vendite/test-guard-esclusione-figlio-bundle-v1.sql` — l'esclusione del componente di
  un kit.

---

### Note di migrazione

* 2026-10-14 — nasce staccando i motivi dalla lettura del documento, per il picker; nasce qui il
  documento `PROMO_ARTICOLO`.
* 2026-11-03 — ordine e bolla ammettono anche l'articolo-onere.

---

{% include-markdown "signature-core.md" %}
