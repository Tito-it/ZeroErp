## 📘 Documentazione Concettuale – Funzione `vendite.fn_listini_in_scadenza_senza_successore`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni che finiscono
> * [config.parameters](/dbzero/config/tabelle/parameters) — quanti giorni prima avvisare
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — quale versione è in vigore
> * [vendite.fn_listino_contratti_senza_prezzi](/dbzero/vendite/funzioni/fn_listino_contratti_senza_prezzi) — quanti contratti restano scoperti
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — come finisce un listino

---

### 🎯 Scopo Principale

Elenca le versioni di listino in vigore che stanno per finire senza che il listino abbia una versione successiva, con i giorni che restano.

È la sede unica della regola «in scadenza»: la leggono il filtro della lista dei listini, la colonna dei giorni nella lista delle versioni e
l'avviso delle scadenze, che così contano le stesse righe.

---

### Quando una versione è «in scadenza»

Tutte insieme:

* il listino e la versione sono accesi;
* la versione è quella **in vigore** alla data chiesta, di norma oggi;
* ha una fine, ed è entro i giorni di preavviso;
* il listino non ha un **successore**.

Una versione senza fine non scade. I giorni che restano si contano dalla data chiesta.

---

### ⭐ Una bozza non è un successore

Il successore è una versione accesa e **attivata** dello stesso listino, che comincia dopo la fine. Una bozza non dà prezzi: se bastasse
quella, l'avviso si spegnerebbe mentre i contratti che seguono il listino restano scoperti.

---

### I giorni di preavviso sono una preferenza

Li dice il parametro `LISTINI_SCADENZA_PREAVVISO_GIORNI`, letto con gli override della sessione: due persone possono vedere avvisi diversi. È
una preferenza di chi lavora, non una regola dei dati.

---

### ⚠️ Che cosa oggi non copre

* **Il vuoto fra due versioni.** Basta che il successore cominci dopo la fine, non che cominci il giorno dopo: una versione attivata che parte
  tre mesi più tardi spegne l'avviso, e in quei mesi i contratti che seguono il listino non hanno prezzi (LI-4).
* «C'è una versione che copre dopo?» ha qui una risposta diversa da quella di `vendite.fn_listino_contratti_senza_prezzi`, che guarda invece
  se il giorno scoperto è davvero coperto (LI-28).

---

### Codici errore

* `E_CONFIG_MANCANTE` — il parametro del preavviso manca, o non è un intero positivo.

---

### Test

* `db/pgtap/vendite/test-listini-in-scadenza-senza-successore-v1.sql` — dentro e fuori dal preavviso, il successore in bozza e quello
  attivato dal giorno dopo, una data diversa da oggi, una riga sola per versione.

---

### Note di migrazione

* 2026-10-31 — nasce dalla query del backend; i giorni di preavviso, scritti in due posti dell'applicazione, diventano un parametro.
* 2026-12-17 — una bozza smette di contare come successore.

---

{% include-markdown "signature-core.md" %}
