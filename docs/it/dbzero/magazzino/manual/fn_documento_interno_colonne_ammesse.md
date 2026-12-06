## 📘 Documentazione Concettuale – Funzione `magazzino.fn_documento_interno_colonne_ammesse`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [magazzino.fn_documento_interno_famiglia](/dbzero/magazzino/funzioni/fn_documento_interno_famiglia) — il registro delle famiglie
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il controllo che usa la lista

---

### 🎯 Scopo Principale

Le colonne che i verbi dei documenti interni accettano, per **famiglia**, **parte** (testata o riga) e **gesto** (crea o modifica): la sede unica della lista, che leggono i verbi e il backend.

---

### Che cosa c'è nella lista

**Testata, alla nascita**: la data, la descrizione (inventario), il magazzino di arrivo (trasferimento) e la provenienza. **Testata, in modifica**: la data per tutte e tre le famiglie, e la descrizione solo per l'inventario, che è l'unica famiglia ad averla; la provenienza e l'arrivo restano fuori, perché si scelgono alla nascita.

**Riga**, alla nascita e in modifica: le colonne della riga, articolo compreso. Che lotto e seriale siano dell'azienda del documento lo dicono i controlli della tabella, alla scrittura; che l'ubicazione sia del magazzino, e che lotto e seriale siano quelli che l'articolo pretende o vieta, lo giudica la registrazione.

---

### ⛔ Che cosa non c'è mai

Lo stato (ha il suo verbo), il magazzino della testata e la testata della riga (sono l'identità della nascita), la quantità di sistema (la scrive la registrazione), le note strutturate e le colonne che scrive il sistema. Su una combinazione che non esiste non c'è lista, e un verbo che la usa non ammette niente.

---

### ⚠️ Che cosa oggi non copre

Che provenienza, partenza e arrivo non cambino dopo la nascita lo dice soltanto questa lista: la tabella blocca il magazzino di inventari e rettifiche, ma non le colonne della provenienza delle tre famiglie né partenza e arrivo del trasferimento. È prevista la correzione: i blocchi di colonna su quelle colonne, così che la tabella regga la regola anche senza il verbo.

---

### Test

`db/pgtap/magazzino/test-verbi-documenti-interni-v1.sql`.

---

### Note di migrazione

* 2026-11-23 — nasce dalle liste di colonne che stavano nel backend (`brief-db-magazzino-tutte-le-scritture-dal-verbo`).

---

{% include-markdown "it/dbzero/magazzino/_documenti-interni.md" %}

---

{% include-markdown "signature-core.md" %}
