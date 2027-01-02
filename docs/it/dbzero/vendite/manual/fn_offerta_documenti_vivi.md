## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_documenti_vivi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — i contratti che ne nascono
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — gli ordini che ne nascono
>
> Approfondimento funzioni:
>
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — genera il contratto, se il posto è libero
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — genera l'ordine, se il posto è libero
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — accende o spegne i pulsanti
> * [script.fn_check_offerta_annullabile](/dbzero/script/funzioni/fn_check_offerta_annullabile) — un'offerta trasformata non si annulla
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — contratto e ordine in alternativa
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Risponde a «quest'offerta è già stata trasformata?»: elenca i contratti e gli ordini vivi che ne sono nati, ciascuno col suo tipo e il suo id. Nessuna riga vuol dire che l'offerta è ancora libera.

---

### Nato dall'offerta, e vivo

* **Nato dall'offerta** è il documento che la dichiara come provenienza. Non c'è un altro legame da guardare.
* **Vivo** è il documento non annullato. Un contratto o un ordine annullato conserva la sua provenienza, perché la storia resta, ma **non consuma** l'offerta: si può generarne un altro.

Un contratto cessato è vivo in questo senso: l'offerta ha avuto il suo esito.

---

### ⭐ Una sede sola

Chi genera, chi accende i pulsanti e chi annulla fanno tutti la stessa domanda. Se ciascuno la scrivesse a modo suo, un pulsante potrebbe essere acceso su un'operazione che il verbo rifiuta. Il criterio è lo stesso dei due indici unici che ammettono
un solo contratto vivo e un solo ordine vivo per offerta.

Di norma la risposta è una riga al più. È un elenco perché, se ce ne fossero due, l'operatore deve poterli vedere entrambi.

---

### Il perimetro di chi chiama

L'offerta e i documenti si leggono coi permessi di chi chiama: un'offerta che non vede non ha documenti. È coerente con chi la usa, che quell'offerta la sta già lavorando.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — l'offerta che torna libera dopo un annullo, e l'alternativa fra contratto e ordine.
* `db/pgtap/vendite/test-sorgente-testate-ordini-contratti-v1.sql` — la provenienza dei due documenti.
* `db/pgtap/vendite/offerte_commerciali/test-push-offerta-lucchetti-v1.sql` — i verbi la chiedono dopo aver bloccato l'offerta.

---

### Note di migrazione

* 2026-10-11 — nasce: prima anche un documento annullato occupava l'offerta per sempre (brief-db-annullo-documento-con-legami).
* 2026-11-06 — legge la provenienza comune invece della colonna `offerta_id` dei due documenti (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
