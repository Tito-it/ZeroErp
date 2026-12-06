## 📘 Documentazione Concettuale – Funzione `magazzino.fn_aggiungi_riga_inventario`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari_righe](/dbzero/magazzino/tabelle/inventari_righe) — la riga che nasce
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — la testata a cui appartiene
>
> Approfondimento funzioni:
>
> * [magazzino.fn_documento_interno_blocca](/dbzero/magazzino/funzioni/fn_documento_interno_blocca) — la testata presa nel perimetro
> * [magazzino.fn_documento_interno_colonne_ammesse](/dbzero/magazzino/funzioni/fn_documento_interno_colonne_ammesse) — le colonne che accetta
> * [magazzino.fn_modifica_riga_documento_interno](/dbzero/magazzino/funzioni/fn_modifica_riga_documento_interno) — la modifica della riga
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il modello che questi verbi seguono

---

### 🎯 Scopo Principale

Il gesto «aggiungi una riga contata» di un inventario: la riga nasce dentro la sua testata, che deve essere in bozza. Ritorna l'id della riga.

---

### Regole

L'articolo e la quantità contata sono argomenti; ubicazione, lotto, seriale e costo unitario si passano insieme. La quantità di sistema non è un campo: la scrive la registrazione.

Che la testata sia in bozza, le quantità e che lotto e seriale siano dell'azienda del documento li dicono i controlli della riga, alla scrittura. La posizione no: che l'ubicazione sia del magazzino del documento, e che lotto e seriale siano quelli che l'articolo pretende o vieta, lo giudica la registrazione, con la stessa verifica che usa la primitiva del registro. Una riga in bozza può quindi nominare una posizione che non regge: lo dice il pulsante «Registra» spento, con il suo motivo.

Una posizione si conta una volta sola: una seconda riga con lo stesso articolo, ubicazione, lotto e seriale è rifiutata dall'unicità della tabella.

---

### ⚠️ Che cosa oggi non copre

Lotto e seriale hanno il guard dello stesso emittente, l'ubicazione no: una riga in bozza può nominare l'ubicazione di un'altra azienda, che solo la registrazione rifiuta. È prevista la correzione: il guard dello stesso emittente anche sull'ubicazione.

---

### Codici errore

* `E_PERMESSO_NEGATO` — l'operatore non ha il livello «tutto» sul documento.
* `E_MAG_DOCUMENTO_NON_TROVATO` — la testata non esiste o è fuori dal perimetro.
* `E_CAMPO_NON_AMMESSO` — un campo fuori lista; il codice lo nomina.
* `E_MAG_DOCUMENTO_RIGHE_CONGELATE` — la testata non è in bozza.
* `E_MAG_INVENTARIO_RIGA_POSIZIONE_DUPLICATA` — la posizione è già contata in un'altra riga dell'inventario: lo traduce il backend dalla violazione di `uq_mag_inventari_righe_posizione`.

---

### Test

`db/pgtap/magazzino/test-verbi-documenti-interni-v1.sql` (il permesso, il perimetro, i campi, gli stati e la variabile della registrazione accesa dall'applicazione); `db/pgtap/magazzino/test-documenti-interni-guard-v1.sql` (la matrice, le righe congelate e l'eliminazione, attraverso i verbi).

---

### Note di migrazione

* 2026-11-23 — nasce quando i documenti interni passano dai verbi: prima testate, righe e stati li scriveva il backend, direttamente sulle tabelle (`brief-db-magazzino-tutte-le-scritture-dal-verbo`).

---

{% include-markdown "it/dbzero/magazzino/_verbi-di-scrittura.md" %}

---

{% include-markdown "it/dbzero/magazzino/_documenti-interni.md" %}

---

{% include-markdown "signature-core.md" %}
