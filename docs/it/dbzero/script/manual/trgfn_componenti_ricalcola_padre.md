## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_ricalcola_padre`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle cinque tabelle di componenti su cui è montata
>
> Approfondimento funzioni:
>
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il ricalcolo, con i suoi tre casi e la provenienza
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il guard della riga in attesa di approvazione, che vede anche questa scrittura
>
> Guide:
>
> * [Gestione Listini e Pricing](/guide/gestione-listini) — il prezzo di un kit dai suoi componenti

---

### 🎯 Scopo Principale

Dopo ogni inserimento, modifica o cancellazione di un componente di kit, ricalcola il prezzo della riga del kit
attraverso `script.fn_ricalcola_prezzo_padre_da_componenti`. Il prezzo della riga del kit è derivato dai componenti,
e nessuna modifica di un componente lo lascia indietro.

---

### Il trigger trova la riga, il ricalcolo lo fa la funzione

Il trigger legge dalla riga coinvolta (quella vecchia sulla cancellazione, la nuova negli altri casi) l'id della riga
del kit e passa alla funzione lo schema, le due tabelle e la colonna che le lega, ricevuti dal montaggio. Il prezzo
che ne esce segue i tre casi della funzione: zero senza componenti attivi, vuoto se un componente non ha prezzo,
altrimenti la somma di prezzo per coefficiente; con il prezzo, la funzione scrive la provenienza `COMPONENTI`.

È montato `AFTER INSERT OR UPDATE OR DELETE`, nella fase `_z90_`, sui componenti di preventivi, ordini, DDT,
contratti ed eccezioni d'offerta.

---

### La scrittura sulla riga del kit passa dai suoi trigger

L'aggiornamento della riga del kit attraversa i trigger di quella tabella: il ricalcolo dei totali del documento,
dove la tabella lo monta, e, su preventivi, contratti ed eccezioni d'offerta, il guard
`script.trgfn_righe_guard_pending`, che rifiuta un prezzo cambiato quando la riga è in attesa di approvazione.

---

### ⚠️ Che cosa oggi non copre

* **I componenti sotto una riga che non porta un prezzo proprio.** Su contratti ed eccezioni d'offerta una riga di
  adesione o di esclusione deve avere il prezzo vuoto. Nessun trigger dei componenti impedisce un componente sotto
  una riga così: il ricalcolo che questo trigger lancia ci scrive un prezzo, e l'operazione finisce nel rifiuto grezzo
  del vincolo della tabella.

---

### Test

* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — il montaggio e il prezzo del kit che segue i
  componenti.
* `db/pgtap/vendite/test-righe-e-componenti-le-altre-famiglie-v1.sql` — i montaggi sulle altre famiglie di documenti.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — le tabelle gemelle montano gli stessi trigger.

---

{% include-markdown "signature-core.md" %}
