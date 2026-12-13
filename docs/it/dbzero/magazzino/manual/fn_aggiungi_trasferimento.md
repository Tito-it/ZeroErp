## 📘 Documentazione Concettuale – Funzione `magazzino.fn_aggiungi_trasferimento`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la testata che nasce
>
> Approfondimento funzioni:
>
> * [magazzino.fn_guard_magazzino_nel_perimetro](/dbzero/magazzino/funzioni/fn_guard_magazzino_nel_perimetro) — il magazzino nel perimetro
> * [magazzino.fn_documento_interno_colonne_ammesse](/dbzero/magazzino/funzioni/fn_documento_interno_colonne_ammesse) — le colonne che accetta
> * [magazzino.fn_cambia_stato_documento_interno](/dbzero/magazzino/funzioni/fn_cambia_stato_documento_interno) — il gesto successivo: conferma, riapri, annulla
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il modello che questi verbi seguono

---

### 🎯 Scopo Principale

Il gesto «nuovo trasferimento» dell'operatore: la testata nasce in bozza, pronta a ricevere le righe. Ritorna l'id.

---

### Regole

Il magazzino di partenza e quello di arrivo sono argomenti, e tutti e due devono essere nel perimetro dell'operatore: è il verbo a controllarlo, per l'arrivo come per la partenza, e un magazzino fuori perimetro è «non trovato», senza dire quale dei due. Possono coincidere, per spostare la merce fra ubicazioni. Oltre a loro il verbo accetta la `data` e la provenienza; il verbo di modifica, dopo, accetta soltanto la `data`.

Che i magazzini siano attivi, che siano della stessa azienda, che la provenienza sia coerente e che la partenza stia nel perimetro lo dicono i controlli della tabella.

---

### ⚠️ Che cosa oggi non copre

Che partenza, arrivo e provenienza non cambino dopo la nascita lo dice soltanto la lista delle colonne dei verbi: la tabella non ha un blocco di colonna su di loro, a differenza del magazzino di inventari e rettifiche. È prevista la correzione: i blocchi di colonna su partenza, arrivo e provenienza.

---

### Codici errore

* `E_PERMESSO_NEGATO` — l'operatore non ha il livello «tutto» sul documento.
* `E_MAG_MAGAZZINO_NON_TROVATO` — un magazzino non esiste o è di un'altra azienda, senza dire quale dei due.
* `E_CAMPO_NON_AMMESSO` — un campo fuori lista; il codice lo nomina.
* `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI` — partenza e arrivo sono di due aziende diverse (dal guard della tabella).
* `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` — partenza e arrivo sono lo stesso magazzino, e il magazzino non usa le ubicazioni (dal guard della tabella; campo `magazzino_id_to`).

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
