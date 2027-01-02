## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_ritira_legami`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — che cosa si riapre: l'elenco che chi annulla conferma
> * [vendite.trgfn_doc_guard_annullo_con_legami](/dbzero/vendite/funzioni/trgfn_doc_guard_annullo_con_legami) — l'avviso, su ogni strada che cambia lo stato
> * [vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette) — che cosa il ritiro può toccare
> * [vendite.fn_ddt_riga_ritira_legami](/dbzero/vendite/funzioni/fn_ddt_riga_ritira_legami) — i legami di una riga di bolla
> * [vendite.fn_ritira_commessa_attivita_da_sorgente](/dbzero/vendite/funzioni/fn_ritira_commessa_attivita_da_sorgente) — le righe di commessa di un documento
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — l'accredito di un reso
> * [vendite.fn_annulla_commessa_attivita](/dbzero/vendite/funzioni/fn_annulla_commessa_attivita) — un onere della commessa
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — lo stato del preventivo che si riapre
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo che riapre si conferma
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — da dove viene una riga

---

### 🎯 Scopo Principale

Controlla la conferma di chi annulla un documento e ritira ciò che il documento aveva consumato, così che torni disponibile a monte.
Restituisce quanti legami sono stati confermati.

È il passo comune ai verbi di annullo di bolla, ordine, preventivo, contratto, commessa e offerta. Non cambia lo stato del documento:
lo fa il verbo, subito dopo.

---

### ⭐ Prima ciò che vieta, poi ciò che chiede conferma

L'ordine dei passi è la regola:

1. **I divieti.** Si chiedono alle stesse verifiche che usano i guard della testata, e si solleva il primo motivo. Chi annulla non deve
   confermare un ritiro che il cambio di stato rifiuterebbe comunque.
2. **La conferma.** Chi annulla dichiara **quanti legami ha visto**. Se nel frattempo il numero è cambiato, o non l'ha dichiarato, la
   funzione rifiuta con lo stesso avviso del guard, e la finestra si ripresenta aggiornata.
3. **Il ritiro.**

Un documento senza legami non chiede conferma e non ritira niente.

---

### Che cosa torna disponibile

| Si annulla | Che cosa si ritira |
| --- | --- |
| la bolla | i legami delle sue righe con l'ordine e col reso: la merce torna da spedire |
| l'ordine | le righe si staccano dal preventivo, e lo stato del preventivo si ricalcola |
| la commessa | ogni riga non ancora emessa, col verbo del suo genere: quella venuta da un documento o da un consumo torna da mandare in commessa; la rettifica annulla l'accredito, e il reso torna da accreditare; l'onere si annulla con lei |
| bolla, ordine, preventivo e contratto | anche le righe di commessa non ancora emesse nate dal documento |
| l'offerta | niente: la revisione precedente torna emessa dopo l'annullo |

Un legame di **sola provenienza**, come l'offerta da cui nasce un contratto, si conferma ma non si ritira: è storia.

Il ritiro delle righe di commessa di un documento prende solo le righe di quel documento; quando si annulla una commessa, prende solo le
righe di quella commessa. Ogni ritiro lascia il suo motivo nel registro.

---

### ⚠️ La porta resta aperta fino al cambio di stato

Il ritiro apre una porta valida per **questo** documento e per la transazione in corso. Serve a staccare righe che fuori bozza sono
ferme e, subito dopo, al guard dell'annullo, per lasciar passare i legami di sola provenienza. Per questo la funzione la lascia aperta: la chiude
il verbo, dopo il cambio di stato. Un verbo di annullo nuovo deve fare altrettanto.

Che cosa la porta lascia passare è un elenco chiuso
([vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette)):

* il cambio di stato della testata di bolla, ordine, preventivo, contratto e offerta;
* per la bolla, la cancellazione dei suoi legami con ordini e resi;
* per l'ordine, il distacco delle righe dal preventivo, e nessun'altra colonna.

La porta vale solo per chi scrive coi privilegi del proprietario delle tabelle, cioè i verbi. Accendere la stessa variabile
dall'applicazione non apre niente.

---

### ⛔ Si chiama solo da un verbo di annullo

Da sola lascerebbe il lavoro a metà: i legami ritirati e il documento ancora vivo. Permesso, perimetro e blocco della testata li mette il
verbo, non questa funzione.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca l'id, o il documento non è fra i sei.
* `E_DOC_ANNULLO_CON_LEGAMI` — i legami confermati non sono quelli di adesso.
* I codici dei divieti, dalle verifiche di ogni documento: per esempio `E_SORGENTE_CON_RIGHE_EMESSE` quando una riga di commessa nata
  dalla bolla è già emessa.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — la conferma, il ritiro e la porta sui documenti.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` · `db/pgtap/vendite/test-annullo-commessa-rettifica-v1.sql` — la commessa e l'accredito.
* `db/pgtap/vendite/test-ritiro-alla-chiusura-documento-v1.sql` — le righe di commessa del documento.
* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — l'offerta e la revisione precedente.

---

### Note di migrazione

* 2026-10-11 — nasce con la conferma dell'annullo, al posto del ritiro automatico e silenzioso dalla commessa.
* 2026-10-12 — entra la commessa, e i divieti passano davanti alla conferma.
* 2026-10-26 — entra l'offerta.

---

{% include-markdown "signature-core.md" %}
