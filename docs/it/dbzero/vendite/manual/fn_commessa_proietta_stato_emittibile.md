## 📘 Documentazione Concettuale – Funzione `vendite.fn_commessa_proietta_stato_emittibile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa che diventa pronta
> * [vendite.stati_commessa](/dbzero/vendite/tabelle/stati_commessa) — dice qual è lo stato emittibile
>
> Approfondimento funzioni:
>
> * [vendite.fn_rendi_commessa_emittibile](/dbzero/vendite/funzioni/fn_rendi_commessa_emittibile) — la chiama dopo aver approvato le righe dell'invio
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — lo stesso passaggio, chiesto dall'operatore
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — giudica matrice e condizioni
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — i passaggi di processo

---

### 🎯 Scopo Principale

Porta la commessa nello stato emittibile dopo un invio riuscito della push. È l'ultimo passo del ponte fra i documenti e la
fatturazione.

---

### ⭐ È la conseguenza dell'invio, non una scelta

L'operatore che rende pronta una commessa chiede un passaggio, e gli serve l'azione `cambia_stato_commessa`. Qui nessuno sceglie: la
push ha mandato e approvato le sue righe, e la commessa è pronta di conseguenza. Il permesso è quello della push, e lo controlla il
backend.

---

### Lo stato lo sceglie il vocabolario

Lo stato di arrivo è quello attivo con `emittibile` vero in `vendite.stati_commessa`, e deve essere uno solo. Zero o due sono un
errore di configurazione: la funzione non indovina.

Una commessa già emittibile resta com'è. Per le altre, matrice e condizioni le giudica il guard di transizione: da una commessa
chiusa o annullata il passaggio non c'è, e serve almeno una riga approvata da emettere.

---

### ⚠️ Che cosa oggi non copre

* **Il perimetro.** Gira coi diritti del proprietario, come le proiezioni gemelle degli altri documenti, e non controlla che la
  commessa sia dell'azienda di chi chiama. L'applicazione la può eseguire direttamente (CO-11).
* **La commessa che non c'è.** Non solleva niente: esce in silenzio (CO-11).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la commessa.
* `E_CONFIG_MANCANTE` — gli stati emittibili attivi non sono esattamente uno.
* Dal guard di transizione: `E_COMMESSA_STATO_TRANSIZIONE_INVALIDA` e i codici delle condizioni per diventare pronta.

---

### Test

* `db/pgtap/vendite/test-commessa-al-modello-v1.sql` — la commessa sul modello comune dei documenti.

---

### Note di migrazione

* 2026-10-26 — nasce quando il cambio di stato dell'operatore comincia a chiedere un permesso: il passaggio della push si separa
  (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
