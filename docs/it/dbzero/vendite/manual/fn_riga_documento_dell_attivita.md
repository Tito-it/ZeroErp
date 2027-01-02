## 📘 Documentazione Concettuale – Funzione `vendite.fn_riga_documento_dell_attivita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa che prende la descrizione
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — l'attività che prende le note
>
> Approfondimento funzioni:
>
> * [config.fn_sorgente_livelli](/dbzero/config/funzioni/fn_sorgente_livelli) — dove stanno le righe di ogni tipo di documento
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — la descrizione e il nome del kit
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — le note di riga e di kit
>
> Guide:
>
> * [Righe del documento](/guide/righe-del-documento) — descrizione e note lungo la catena di vendita
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il documento e la sua riga

---

### 🎯 Scopo Principale

Building block che risponde a una domanda: questa attività di commessa **è** una riga di documento, e quale descrizione porta quella
riga? Da qui si sa da dove un'attività prende la descrizione e le note.

---

### ⭐ Essere la riga, non solo citarla

Un'attività può citare una riga di documento senza esserla. Il pezzo di un kit cita la riga del kit, ma porta l'articolo del
componente: se ne prendesse la descrizione, in fattura ogni pezzo si chiamerebbe come il kit intero.

Per questo la riga vale solo se ha **lo stesso articolo** dell'attività. Chi non è quella riga non riceve niente, e prende la
descrizione del proprio articolo.

---

### Le due domande che si fanno

* **Con l'articolo dell'attività**: «sei tu questa riga?». Dà la descrizione e autorizza a copiare le note di riga.
* **Con l'articolo del kit**: «è questa la riga del kit di cui sei un pezzo?». Dà il nome del kit e autorizza a copiare le note del
  kit, che in fattura vanno sulla sua testa.

---

### Nessuna riga, e riga con la descrizione vuota

Sono due risposte diverse.

* **Nessuna riga in uscita**: l'attività non è una riga di documento. È il pezzo di un kit, oppure la provenienza non ha una riga, o
  quel tipo di documento non ha una tabella di righe con l'articolo, o chi chiama non vede la riga.
* **Una riga con la descrizione vuota**: l'attività è quella riga, ma la riga non ne ha una sua, o il suo tipo non prevede la colonna
  (le righe di contratto). Le note si copiano lo stesso.

---

### Vale per ogni tipo di documento

Quale tabella leggere lo dice il catalogo dei tipi di sorgente, con `config.fn_sorgente_livelli`: un tipo nuovo non chiede di toccare
la funzione. Legge con gli occhi di chi chiama, non scrive e non solleva errori suoi.

---

### Test

* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — la descrizione della riga, il pezzo di un kit che tiene la sua, le
  note che non passano dal kit al pezzo.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — il nome e le note del kit fino alla fattura.

---

### Note di migrazione

* 2026-12-09 — nasce dalla regola che il pezzo di un kit non è la riga del kit (brief-db-righe-documento-posizione-descrizione-note).

---

{% include-markdown "signature-core.md" %}
