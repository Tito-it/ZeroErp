## 📘 Documentazione Concettuale – Trigger function `script.trgfn_notify_permessi_catalogo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — le aree
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — le azioni
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) — gli oggetti
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) — i profili
> * [config.profili_accesso_aree](/dbzero/config/tabelle/profili_accesso_aree) — i livelli d'area dei profili
> * [config.profili_accesso_azioni](/dbzero/config/tabelle/profili_accesso_azioni) — le azioni dei profili
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — i legami dei profili
>
> Approfondimento funzioni:
>
> * [script.fn_notify_permessi_catalogo](/dbzero/script/funzioni/fn_notify_permessi_catalogo) — l'avviso che manda
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la cache dei permessi fra una richiesta e l'altra

---

### 🎯 Scopo Principale

È la funzione dei trigger di avviso sulle tabelle del **catalogo dei permessi**: a ogni scrittura su una di esse avvisa il backend che deve svuotare la cache dei permessi.

Le tabelle sono quelle del catalogo che la catena dei permessi legge: aree, azioni, oggetti, profili e legami dei profili. Inserimento, modifica, cancellazione e svuotamento avvisano allo stesso modo.

---

### Un avviso per istruzione, non per riga

* Scatta **una volta per istruzione**, dopo di essa: un aggiornamento del seed che tocca molte righe produce un solo avviso per tabella.
* Scatta anche su un'istruzione che non tocca nessuna riga: un avviso in più, innocuo.
* Il nome della tabella lo prende da PostgreSQL, non da un argomento del trigger.

---

### ⭐ Il catalogo sì, le tabelle per utente no

Le tabelle per utente (override, identità, reparto) restano fuori. Gli override li scrive il pannello, che svuota già la cache dell'utente; il cambio di reparto ha il suo avviso, sul canale `cambio_reparto`. Una correzione fatta a mano su una di queste tabelle si accompagna con la leva manuale di [fn_notify_permessi_catalogo](/dbzero/script/funzioni/fn_notify_permessi_catalogo).

---

### Test

`db/pgtap/script/test-notify-permessi-catalogo-v1.sql`: l'avviso su ogni tabella del catalogo, uno per istruzione.

---

### Note di migrazione

* 2026-10-04 — nasce, perché le scritture sul catalogo fatte fuori dall'applicazione svuotino la cache dei permessi.

---

{% include-markdown "signature-core.md" %}
