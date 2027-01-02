## 📘 Documentazione Concettuale – Tabella `vendite.resi_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — la testata
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla da cui la merce torna
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — che cosa rientra fisicamente
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — ciò che si rispedisce
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — ciò che non si rispedirà più
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — ciò che si accredita
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — a credito, o per riconsegna
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_resi_righe_guard_quantita](/dbzero/vendite/funzioni/trgfn_resi_righe_guard_quantita) — non più di quanto consegnato
> * [vendite.trgfn_resi_righe_guard_origine_coerente](/dbzero/vendite/funzioni/trgfn_resi_righe_guard_origine_coerente) — bolla e ordine d'accordo, e solo merce
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le righe solo in bozza
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità in unità base
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso della merce
> * [Le righe del documento](/guide/righe-del-documento) — righe, note e frecce

---

### 🎯 Scopo Principale

Le righe del reso: che cosa torna, di quale riga di bolla, e che cosa se ne farà.

---

### Da dove viene la merce

Ogni riga nomina la **riga di bolla** con cui la merce era uscita: è obbligatoria. La **riga d'ordine** è facoltativa, perché una bolla può non avere un ordine; quando c'è, serve a riaprire il residuo dell'ordine, e dev'essere quella che la riga di bolla evadeva.

Articolo e unità sono quelli della riga di bolla: il reso non inventa articoli. ⭐ Per questo la riga **non** passa dal controllo dell'articolo ammesso, ed è voluto: ciò che è uscito deve poter rientrare, anche se nel frattempo l'articolo non si vende più.

Un onere della bolla (trasporto, spese) non si rende.

---

### A credito, o per riconsegna

Lo dice il **tipo di reso**, riga per riga, e a pilotare il motore è il suo `riapre_residuo`, non un codice scritto nelle funzioni:

* **a credito** — la merce non torna al cliente;
* **per riconsegna** — la merce va rispedita: il residuo dell'ordine si riapre, e la riga entra nella coda delle riconsegne.

Che cosa succede dopo non è una colonna qui: sta nelle tabelle figlie. Una quantità si può rispedire in più volte, chiudere in parte e accreditare. Lo stato della riconsegna **si calcola** da quelle, non si memorizza.

---

### Non si rende più di quanto consegnato

La somma delle quantità rese sulla stessa riga di bolla, contando tutti i resi non annullati, bozze comprese, non supera la quantità consegnata (`E_RESO_QTA_SUPERA_CONSEGNATO`).

La quantità si scrive nell'unità operativa, e quella in unità base la calcola il database. Il controllo scatta quindi anche quando cambiano unità, fattore o articolo.

---

### Solo in bozza

Le righe si aggiungono, si cambiano e si tolgono finché il reso è in bozza (`E_RIGA_DOC_NON_BOZZA`). La conferma **carica** la merce: una riga cambiata dopo farebbe dire al reso una cosa e al magazzino un'altra. Un reso confermato si corregge annullandolo e facendone uno nuovo.

Una riga che ha note, rientri, riconsegne, rinunce o accrediti non si disattiva.

---

### Riga commerciale e rientro fisico

La riga è l'unità **commerciale**: tipo di reso, quantità, credito. Quale lotto o seriale rientra, e dove, lo dicono i suoi **rientri**.

---

### Perimetro

La vede e la scrive chi vede il reso, cioè chi opera per la sua azienda.

---

### ⚠️ Che cosa oggi non copre

* **La riga di bolla può non essere della bolla citata dal reso.** Nessun controllo del database lo impone: lo fa il backend. Chi legge prende strade diverse: lo stato della bolla e il cliente vengono dalla testata, la merce e l'accredito dalla riga. (RE-1)
* **Una riga disattivata continua a contare** nel tetto della quantità resa. (RE-7)

---

### Codici errore

* `E_RESO_QTA_SUPERA_CONSEGNATO`, `E_QTA_NON_POSITIVA` — dal controllo della quantità.
* `E_RESO_ORIGINE_INCOERENTE`, `E_RESO_RIGA_ONERE` — dal controllo dell'origine.
* `E_RIGA_DOC_NON_BOZZA` — il reso non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — la quantità base, il tetto, il giro completo della riconsegna.
* `db/pgtap/vendite/test-resi-righe-guard-origine-coerente-v1.sql` — la riga d'ordine che non torna.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere non si rende.
* `db/pgtap/rls/test-rls-resi-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-09-29 — «solo in bozza» lo garantisce il database; prima solo il backend (brief-db-magazzino-lotto-3-bis-carico-da-reso).

---

{% include-markdown "signature-core.md" %}
