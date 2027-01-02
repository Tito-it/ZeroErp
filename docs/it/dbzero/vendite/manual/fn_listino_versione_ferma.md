## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_versione_ferma`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni che giudica
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_listini_versioni_guard_per_stato](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_per_stato) — il guard che la legge
> * [script.fn_check_versione_listino_chiudibile](/dbzero/script/funzioni/fn_check_versione_listino_chiudibile) — «Chiudi», che la legge
> * [vendite.fn_listino_versione_stato_visibile](/dbzero/vendite/funzioni/fn_listino_versione_stato_visibile) — lo stato che vede l'operatore
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — riaprire una versione finita

---

### 🎯 Scopo Principale

Dice se una versione di listino è **ferma**: finita, e con una versione successiva. Di una versione ferma non si cambia più niente, nemmeno
la fine.

---

### Le due condizioni

* La sua fine è **passata**, secondo il giorno operativo.
* Lo stesso listino ha una versione **successiva**: accesa, attivata, con un inizio dopo il suo. Una versione futura conta; una bozza no,
  perché non dà prezzi e può anche non diventare mai una versione vera.

---

### ⭐ Perché non basta che sia finita

Un listino può finire per errore, o essere prolungato in ritardo. Finché nessuno ha preso il suo posto, riaprire l'ultima versione non
contraddice niente: i suoi prezzi tornano in uso. Quando una versione successiva c'è, spostare la fine della precedente cambierebbe quale
prezzo valeva in giorni già passati: è storia.

---

### Che cosa non giudica

Non guarda lo stato della versione stessa: chi la chiama ha già lasciato passare la bozza. Risponde no anche per una versione che non c'è o
che chi chiede non vede: in quel caso parla qualcun altro.

---

### ⚠️ Che cosa oggi non copre

* «La versione successiva» ha tre scritture diverse: qui conta l'inizio dopo il proprio inizio, mentre l'avviso sulle scadenze e il conteggio
  dei contratti scoperti guardano la fine, ognuno a modo suo (LI-28).

---

### Test

* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — la finita che è l'ultima, quella con una bozza dopo, quella con una
  futura dopo; «Chiudi» e il guard rispondono di conseguenza.

---

### Note di migrazione

* 2026-12-16 — nasce col ritiro dello stato «chiusa», che rendeva ferma ogni versione finita.

---

{% include-markdown "signature-core.md" %}
