## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_colonna_parte`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — le colonne dichiarate in `controparte_selector` e `altre_parti_selector`
>
> Approfondimento funzioni:
>
> * [script.fn_get_sorgente_controparte_sr_id](/dbzero/script/funzioni/fn_get_sorgente_controparte_sr_id) — la legge per la controparte
> * [script.fn_get_sorgente_altre_parti](/dbzero/script/funzioni/fn_get_sorgente_altre_parti) — la legge per le altre parti
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — la controparte di un documento

---

### 🎯 Scopo Principale

Che cosa porta una colonna di parte della tabella di un documento: un ruolo, un conto, un emittente fiscale, o niente. Lo legge dalla
chiave esterna della colonna, non dal suo nome.

---

### La risposta

* **Ruolo**, se la chiave esterna punta al ruolo del soggetto, oppure a una colonna che a sua volta è chiave esterna
  del ruolo: la specializzazione del ruolo, come il vettore. Il valore resta un id di ruolo.
* **Conto**, se punta al conto di fatturazione.
* **Emittente**, se punta all'emittente fiscale.
* **Niente**, se la colonna non esiste o non ha una chiave esterna di quelle.

Non solleva: decide chi chiama. E chi chiama **nomina le risposte che accetta**: la controparte accetta ruolo e
conto, le altre parti il solo ruolo, l'emittente tutte e tre. Una risposta in più qui non diventa una porta in più là.

---

### ⚠️ Le chiavi composte non contano

La colonna di ruolo di un ordine sta anche nella chiave composta verso il conto (ruolo, conto, utility), che lega le
due colonne ma non dice che cosa porta la prima. Conta solo la chiave a una colonna.

---

### Sede unica

È la sola sede per le colonne di parte che il catalogo delle sorgenti dichiara. Legge solo il catalogo di sistema.

---

### Test

* `db/pgtap/script/test-sorgente-controparte-v1.sql` — ruolo, conto, specializzazione, colonna senza chiave.
* `db/pgtap/script/test-sorgente-emittente-dal-catalogo-v1.sql` — l'emittente fiscale, e la controparte che non lo
  accetta.
* `db/pgtap/config/test-grammatica-catalogo-sorgenti-entita-v1.sql` — ogni colonna dichiarata nel catalogo porta ciò
  che deve.

---

### Note di migrazione

* 2026-12-23 — risponde anche «emittente», per la colonna che il catalogo dichiara come chi emette il documento.

---

{% include-markdown "signature-core.md" %}
