## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_posizione`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe di preventivo
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe d'ordine
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe di bolla
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — le righe di reso
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe di fattura
>
> Approfondimento funzioni:
>
> * [script.fn_righe_posizioni_applica](/dbzero/script/funzioni/fn_righe_posizioni_applica) — la sola strada che passa
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — le frecce
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#3-il-posto-della-riga) — il posto della riga

---

### 🎯 Scopo Principale

Impedisce di cambiare a mano la posizione di una riga di documento: la posizione la cambia solo il database, quando la riga si scambia con la vicina o quando se ne cancella un'altra.

---

### ⭐ Perché non basta l'indice

L'indice vieta due righe nello stesso posto, ma non sa se il nuovo ordine ha un senso. Un numero scritto da un modulo rimasto aperto,
vecchio di qualche minuto, rimetterebbe la riga dov'era prima che un altro la spostasse.

---

### La porta ha due chiavi

Passa solo chi ha acceso il segnale della posizione **per quel documento** ed è il proprietario della tabella. Il segnale da solo
non basta: l'applicazione potrebbe accenderlo.

Riscrivere lo stesso numero passa sempre: è il salvataggio normale della riga intera.

---

### Codici errore

* `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`: la posizione cambia fuori dalla porta. È un errore tecnico: indica un difetto del
  programma, non dell'operatore.
* `E_TRIGGER_ARGOMENTI_INVALIDI`: il trigger è montato male.

---

### Test

* `db/pgtap/vendite/test-righe-posizione-v1.sql` — i cinque montaggi, la scrittura diretta, il segnale acceso
  dall'applicazione, lo stesso numero riscritto.

---

{% include-markdown "signature-core.md" %}
