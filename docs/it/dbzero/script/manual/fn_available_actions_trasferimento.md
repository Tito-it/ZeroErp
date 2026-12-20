## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_trasferimento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — il documento
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno) — dove sta la regola: le chiavi della risposta, da dove vengono le azioni, «Registra»
> * [script.fn_available_actions_inventario](/dbzero/script/funzioni/fn_available_actions_inventario), [script.fn_available_actions_rettifica](/dbzero/script/funzioni/fn_available_actions_rettifica) — gli involucri delle altre due famiglie
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — le tre famiglie di documenti interni e la loro matrice

---

### 🎯 Scopo Principale

La capability di un trasferimento interno di magazzino per il dettaglio dell'API: quali azioni proporre, quali spegnere e perché, che cosa si può ancora modificare.

---

### ⭐ Un involucro, non una regola

Non ha una regola propria: chiama `script.fn_available_actions_documento_interno` con la famiglia `TRASFERIMENTO`. La regola sta lì, una sola per le tre famiglie di documenti interni (inventario, rettifica, trasferimento).

L'involucro esiste perché il backend chiama la capability per **entità**, come per i documenti di vendita, e perché il giorno in cui il trasferimento avesse una chiave in più si sdoppia l'involucro, non la regola.

Restituisce `NULL` se il documento non si legge: il «non trovato» lo dà il backend sulla testata.

---

### Test

`db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql` — «Registra» spento col motivo della merce, letto da questo involucro.

---

### Note di migrazione

* 2026-12-12 — nasce: il corpo comune accettava il trasferimento dal 2026-09-28, l'involucro mancava.

---

{% include-markdown "signature-core.md" %}
