## 📘 Documentazione Concettuale – Funzione `script.fn_guard_livello_area`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — le aree, una per schema
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — l'eccezione utente sull'area
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — la regola che applica, la stessa del backend
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — la gemella, sull'oggetto
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il guard dell'azione di processo
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — un chiamante: il passaggio del lotto senza azione
> * [dbops.fn_pgtap_concedi_livello_area](/dbzero/dbops/funzioni/fn_pgtap_concedi_livello_area) — come un test concede il livello d'area
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — quale guard per quale verbo
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i verbi che chiedono il livello sull'area dei pagamenti

---

### 🎯 Scopo Principale

Il guard con cui un verbo di scrittura chiede che chi agisce abbia almeno un certo livello su un'area funzionale, senza un oggetto: si chiama nella prima riga del verbo, e se il livello non basta il verbo si ferma prima di toccare qualunque cosa.

---

### Quando si usa, e quando no

Serve ai verbi dietro un endpoint che decide **sull'area**, perché la sua view non dichiara un oggetto: il verbo chiede al database la stessa cosa, così chi arriva dall'interfaccia non riceve un rifiuto nuovo. Lo chiamano i verbi di scrittura dei pagamenti (distinte, righe contabili, sistemazioni, enti d'incasso, prenotazione delle fatture) e il guard del passaggio del lotto di fatturazione, quando la riga del passaggio non ha un'azione.

Se il verbo scrive su un oggetto si usa la gemella, `script.fn_guard_livello`. ⚠️ Le due non sono intercambiabili: la gemella guarda anche l'eccezione dell'utente sull'oggetto, che può restringere il livello dell'area. Con la gemella su un endpoint che decide sull'area, il database potrebbe dire no dove il backend dice sì.

Le operazioni di processo chiedono invece un'azione, con `script.fn_guard_azione`.

---

### Che cosa risponde

La regola la decide `script.fn_resolve_livello_area`, la stessa del backend: il contesto della veste, l'identità attiva, il super admin, l'eccezione dell'utente sull'area, il profilo.

| Situazione | Esito |
| --- | --- |
| il livello di chi agisce arriva al minimo | niente: il verbo prosegue |
| il livello è sotto il minimo | `E_PERMESSO_NEGATO`, lo stesso codice del backend |
| nessun utente in sessione, area o minimo mancanti | `E_PERMESSO_NEGATO`: nel dubbio, no |

Il rifiuto ha la stessa forma di quello della gemella: stesso codice, nessun segnaposto nel messaggio, e nel contesto l'area, il livello trovato e il minimo chiesto.

⚠️ **I livelli sono ordinati al contrario di come si leggono**: nel database `TUTTO` viene prima di `LETTURA`, che viene prima di `BLOCCATO`. «Arrivare al minimo» vuol dire avere un livello uguale o precedente.

Gira con i diritti di chi chiama, come la gemella: non legge niente da proprietario.

---

### ⚠️ Che cosa oggi non copre

**Il confronto col minimo è scritto nel corpo.** La regola «il livello arriva al minimo» ha la sua funzione, `script.fn_area_consente_azione`, ma questo guard la riscrive da sé, come la gemella sull'oggetto: una correzione fatta in un punto non arriva agli altri.

---

### Codici errore

* `E_PERMESSO_NEGATO` — livello sotto il minimo, oppure utente, area o minimo mancanti.

---

### Test

`db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — l'annullo del lotto con l'area delle vendite in sola lettura e l'annullo della sistemazione con l'area dei pagamenti in sola lettura rifiutano con `E_PERMESSO_NEGATO`.

---

### Note di migrazione

* 2026-11-25 — nasce con l'annullo della sistemazione e i verbi del reset del lotto, che passano a girare come proprietario e chiedono il livello d'area del loro endpoint.

---

{% include-markdown "signature-core.md" %}
