## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_inventario`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — il documento
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_documento_interno](/dbzero/script/funzioni/fn_available_actions_documento_interno) — dove sta la regola: le chiavi della risposta, da dove vengono le azioni, «Registra»
> * [script.fn_available_actions_rettifica](/dbzero/script/funzioni/fn_available_actions_rettifica), [script.fn_available_actions_trasferimento](/dbzero/script/funzioni/fn_available_actions_trasferimento) — gli involucri delle altre due famiglie
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — le tre famiglie di documenti interni e la loro matrice

---

### 🎯 Scopo Principale

La capability di un inventario di magazzino per il dettaglio dell'API: quali azioni proporre, quali spegnere e perché, che cosa si può ancora modificare.

---

### ⭐ Un involucro, non una regola

Non ha una regola propria: chiama `script.fn_available_actions_documento_interno` con la famiglia `INVENTARIO`. La regola sta lì, una sola per le tre famiglie di documenti interni (inventario, rettifica, trasferimento).

L'involucro esiste perché il backend chiama la capability per **entità**, come per i documenti di vendita, e perché il giorno in cui l'inventario avesse una chiave in più si sdoppia l'involucro, non la regola.

Restituisce `NULL` se il documento non si legge: il «non trovato» lo dà il backend sulla testata.

---

### Test

`db/pgtap/magazzino/test-capability-documenti-interni-v1.sql` — le azioni stato per stato e la terna di «Registra», lette da questo involucro.

---

### Note di migrazione

* 2026-09-22 — nasce, insieme al corpo comune e all'involucro della rettifica.

---

{% include-markdown "signature-core.md" %}
