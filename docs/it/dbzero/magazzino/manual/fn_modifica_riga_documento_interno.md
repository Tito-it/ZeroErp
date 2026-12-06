## 📘 Documentazione Concettuale – Funzione `magazzino.fn_modifica_riga_documento_interno`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — una delle tre testate
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) — una delle tre testate
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — una delle tre testate
>
> Approfondimento funzioni:
>
> * [magazzino.fn_documento_interno_famiglia](/dbzero/magazzino/funzioni/fn_documento_interno_famiglia) — il registro da cui legge tabelle e colonne
> * [magazzino.fn_documento_interno_blocca](/dbzero/magazzino/funzioni/fn_documento_interno_blocca) — la testata presa nel perimetro
> * [magazzino.fn_documento_interno_transizioni](/dbzero/magazzino/funzioni/fn_documento_interno_transizioni) — la matrice degli stati
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il modello che questi verbi seguono

---

### 🎯 Scopo Principale

Il gesto «modifica la riga» di un documento interno, comune alle tre famiglie: la famiglia è il primo argomento, e tabelle e colonne il verbo le legge dal registro.

---

### Regole

La riga si individua dentro il suo documento: una riga di un altro documento è «non trovata», come una che non esiste. Si manda il delta, con le colonne della lista «modifica» della riga.

Che la testata sia in bozza, le quantità e che lotto e seriale siano dell'azienda del documento li dicono i controlli della riga, alla scrittura. La posizione no: che l'ubicazione sia del magazzino, e che lotto e seriale siano quelli che l'articolo pretende o vieta, lo giudica la registrazione. Sull'inventario una posizione si conta una volta sola: una modifica che porta la riga sulla posizione di un'altra riga è rifiutata dall'unicità della tabella. Ritorna la riga con le colonne modificabili.

---

### ⚠️ Che cosa oggi non copre

Lotto e seriale hanno il guard dello stesso emittente, l'ubicazione no: una riga in bozza può nominare l'ubicazione di un'altra azienda, che solo la registrazione rifiuta. È prevista la correzione: il guard dello stesso emittente anche sulle ubicazioni delle righe.

---

### Codici errore

* `E_PERMESSO_NEGATO` — l'operatore non ha il livello «tutto» sul documento, o la famiglia non esiste.
* `E_MAG_DOCUMENTO_NON_TROVATO` — il documento non esiste o è fuori dal perimetro.
* `E_MAG_DOCUMENTO_RIGA_NON_TROVATA` — la riga non c'è o è di un altro documento.
* `E_CAMPO_NON_AMMESSO` — un campo fuori lista; il codice lo nomina.
* `E_MAG_DOCUMENTO_RIGHE_CONGELATE` — la testata non è in bozza.
* `E_MAG_INVENTARIO_RIGA_POSIZIONE_DUPLICATA` — sull'inventario, la posizione è già contata in un'altra riga: lo traduce il backend dalla violazione di `uq_mag_inventari_righe_posizione`.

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
