## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_soggetto_documenti_fiscali_emittenti`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_soggetto_ha_documento_fiscale](/dbzero/anagrafiche/funzioni/fn_soggetto_ha_documento_fiscale) — ce n'è almeno uno?
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — la finestra di correzione, che giudica azienda per azienda
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Di **quali aziende** sono i documenti fiscali che portano già l'identità del soggetto: una riga per azienda, nessuna riga se
non ce ne sono. È la sede unica della condizione; che cosa conta come documento fiscale lo racconta la pagina di
`anagrafiche.fn_soggetto_ha_documento_fiscale`, che la legge.

---

### Quale azienda

* Il soggetto come **cliente** (fattura sul billing account di testata, o ricevuta dello shop): l'azienda del billing
  account. Vuota se il billing account non ne ha una, e allora vale come fuori dal perimetro di chiunque.
* Il soggetto come **azienda** che emette la fattura: il soggetto stesso.

---

### ⚠️ Gira coi permessi di chi la chiama

Le due funzioni che la leggono girano come il proprietario, e vedono ogni azienda. Chiamata direttamente dall'applicazione
risponderebbe sulle sole fatture visibili.

---

### Codici errore

Nessuno: un soggetto `NULL` o inesistente non ha righe.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-finestra-id-fiscale-v1.sql` (14, 15, 15-bis) — lo stesso documento, letto dalla sua
  azienda e da un'altra. La ricevuta non è provata.

---

{% include-markdown "signature-core.md" %}