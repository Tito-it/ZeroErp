## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_cliente_fattura_da_abbinare`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, e il suo cliente
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che prende quel cliente
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_crea_riga_contabile](/dbzero/pagamenti/funzioni/fn_crea_riga_contabile) — la chiama
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la chiama
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — la chiama per ogni destinazione su una fattura
> * [pagamenti.trgfn_vendite_contabili_righe_guard_cliente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_cliente) — pretende che il cliente sia quello
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

Rende il cliente della fattura a cui si sta per abbinare una riga contabile, se la fattura esiste ed
è nel perimetro dell'utente indicato. È la sede unica di questa domanda per i gesti che danno una
fattura a una riga: aggiungere, abbinare, ripensare.

Fattura inesistente e fattura di un'altra azienda rispondono allo stesso modo,
`E_FATTURA_NON_TROVATA`. `p_chi` è il nome del verbo che chiama, per il registro degli errori.

---

### 🔐 Chi la esegue

Solo il proprietario: gira coi diritti del verbo che la chiama (`SECURITY INVOKER`), e
l'applicazione non la può eseguire.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il cliente ricavato e la
  fattura che non si trova, attraverso i verbi.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — riservata al proprietario.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3: la stessa domanda era scritta dentro
  `fn_ripensa_righe`.

---

{% include-markdown "signature-core.md" %}
