## 📘 Documentazione Concettuale – Funzione `vendite.fn_chiave_lucchetto_coppia_registro`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la sua azienda e la sua utility
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — quali documenti numera ogni registro
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_tipi_doc_fiscale_registri_guard_coppia_unica](/dbzero/vendite/funzioni/trgfn_tipi_doc_fiscale_registri_guard_coppia_unica) — il lato del collegamento, che prende il lucchetto
> * [vendite.trgfn_registri_fatturazione_guard_coppia_unica](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_guard_coppia_unica) — il lato del registro, che prende lo stesso lucchetto
> * [vendite.fn_registro_che_copre_coppia](/dbzero/vendite/funzioni/fn_registro_che_copre_coppia) — la domanda che il lucchetto protegge
>
> Guide:
>
> * [Numerazione dei documenti e dei codici](/guide/numerazione-documenti-e-codici) — i registri e la numerazione

---

### 🎯 Scopo Principale

`vendite.fn_chiave_lucchetto_coppia_registro` calcola il numero del lucchetto di transazione dei registri di
un'azienda. Un'azienda numera ogni coppia (tipo documento, natura) su un registro solo, e chi cambia quali coppie
coprono i suoi registri si mette in fila con questo lucchetto.

Resta **eseguibile dall'applicazione**: la chiamano guard che girano come chi scrive. Non legge tabelle, e le regole
di visibilità non ne cambiano la risposta.

---

### ⭐ Una sede sola per il numero

La regola si rompe da due lati: un collegamento che nasce, e un registro che passa a un'altra azienda o a un'altra
utility. Ognuno ha il suo guard, e tutti e due prendono questo lucchetto prima di cercare chi occupa già la coppia.
Se ciascuno calcolasse il numero a modo suo, i due lucchetti potrebbero divergere senza errore, e le due scritture
non si incontrerebbero più.

Il lucchetto da solo non basta: il guard del collegamento deve sapere **di quale azienda** è il registro, e lo legge
bloccando la riga del registro. Così un cambio in corso si aspetta, e il numero si calcola sull'azienda nuova.

Senza azienda il risultato è vuoto, e nessun lucchetto si prende.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/vendite/test-registro-coppia-lucchetti-v1.sql` — il registro si legge bloccandolo, prima del lucchetto;
  i due guard prendono il lucchetto prima di cercare l'occupante e non scrivono la chiave a mano; il numero distingue
  le aziende.

---

### Note di migrazione

* 2026-12-15 — nasce per dare una sede sola alla chiave, che i due guard scrivevano ciascuno nel proprio corpo
  (`brief-db-revisione-anagrafiche-fix`).

---

{% include-markdown "signature-core.md" %}
