## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_righe_preview`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratto_righe_preview](/dbzero/vendite/funzioni/fn_contratto_righe_preview) · [vendite.fn_offerta_righe_preview](/dbzero/vendite/funzioni/fn_offerta_righe_preview) — gli ingressi, uno per documento
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione di listino che vale per il documento
> * [vendite.fn_espandi_listino_versione](/dbzero/vendite/funzioni/fn_espandi_listino_versione) — gli articoli di quella versione
> * [vendite.fn_documento_righe_eccezione](/dbzero/vendite/funzioni/fn_documento_righe_eccezione) — le righe scritte sul documento
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) · [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — la periodicità e il prezzo del canone
> * [script.fn_check_esclusione_articolo_documento](/dbzero/script/funzioni/fn_check_esclusione_articolo_documento) — perché un articolo non si può escludere
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) · [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le righe dei due documenti

---

### 🎯 Scopo Principale

Dà le righe di un contratto o di un'offerta come le vede chi apre il documento: gli articoli del listino, con sopra ciò che il documento
cambia, e per ognuna che cosa ci si può fare.

È il corpo comune delle due liste. Chi le mostra rende quello che riceve, senza dedurre niente. Il documento si nomina col codice della sua
sorgente: `CONTRATTO` o `OFFERTA_COMMERCIALE`.

---

### Ogni riga dice da dove viene e che cosa ammette

| Origine | Che cos'è | Azioni |
| --- | --- | --- |
| `DA_LISTINO` | un articolo del listino, senza eccezione | forza il prezzo, escludi, aderisci |
| `OVERRIDE` | un articolo del listino a un prezzo forzato | modifica, ripristina il prezzo del listino |
| `ADESIONE` | un articolo del listino che il documento prende, con quantità e periodicità | modifica, rimuovi l'adesione |
| `ESCLUSIONE` | un articolo del listino che il documento non vende | ripristina l'articolo. Un'esclusione non si modifica |
| `AGGIUNTA` | un articolo fuori listino | modifica, rimuovi |

«Escludi» può essere spento, e la riga porta il motivo: lo stesso con cui il guard rifiuterebbe.

⚠️ Che le righe si tocchino solo in bozza non si vede qui: è una regola del documento, non della riga.

---

### Da dove vengono le righe

1. **Il listino**: la versione che vale per il documento, espansa in articoli singoli e kit, con sopra i prezzi forzati, le adesioni e le
   esclusioni. Senza listino questa parte non c'è.
2. **Le aggiunte**: gli articoli fuori listino, ciascuno nell'unità di misura della sua riga, o in quella dell'articolo se la riga non la
   dice. I componenti di un kit vengono dal documento.

Ogni riga ha una chiave stabile: articolo e unità di misura per quelle del listino, l'id della riga per le aggiunte.

---

### Periodicità e prezzo del canone

* Su una riga scritta nel documento, periodicità e generazione del canone sono **quelle della riga**, così chi la modifica le rimanda
  com'erano e non le cancella.
* Su una riga che viene solo dal listino la periodicità è quella del listino, e fa da proposta per l'adesione. La generazione resta
  vuota: vale quella della testata.

Il prezzo di un'adesione a canone, coi prezzi dei componenti di un kit, è riportato al **periodo della riga**: è quello che il contratto
addebita. Accanto resta il prezzo del listino com'è.

---

### Con la visibilità di chi chiede

Un documento che non c'è, o è fuori perimetro, non ha righe. Nessun errore.

---

### ⚠️ Che cosa oggi non copre

* **Una riga il cui articolo è uscito dal listino non compare.** Prezzi forzati, adesioni ed esclusioni si mostrano solo sopra un articolo
  della versione di listino in uso. Se il contratto segue il listino e la versione nuova non ha più quell'articolo, la riga resta scritta
  sul documento ma questa lista non la fa vedere. Le aggiunte non hanno il problema (TR-4).

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il documento non è un contratto né un'offerta.

---

### Test

* `db/pgtap/vendite/test-contratto-righe-lista-v1.sql` — le righe e le azioni del contratto.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — l'offerta, e il confronto fra i due ingressi.
* `db/pgtap/vendite/test-righe-adesione-v1.sql` — l'adesione.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` · `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — la
  periodicità e il prezzo del canone.

---

### Note di migrazione

* 2026-10-04 — nasce dal corpo della lista del contratto, per servire anche l'offerta.
* 2026-10-29 — entra l'adesione.
* 2026-10-31 — entrano periodicità e generazione del canone.

---

{% include-markdown "signature-core.md" %}
