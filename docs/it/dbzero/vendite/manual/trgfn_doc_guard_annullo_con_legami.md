## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_doc_guard_annullo_con_legami`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — che cosa si riapre
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro
> * [vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette) — la porta
> * [vendite.trgfn_doc_guard_chiusura_sorgente](/dbzero/vendite/funzioni/trgfn_doc_guard_chiusura_sorgente) — il freno sulle righe già emesse
> * [vendite.fn_annulla_ddt](/dbzero/vendite/funzioni/fn_annulla_ddt) · [vendite.fn_annulla_ordine](/dbzero/vendite/funzioni/fn_annulla_ordine) · [vendite.fn_annulla_preventivo](/dbzero/vendite/funzioni/fn_annulla_preventivo) · [vendite.fn_annulla_contratto](/dbzero/vendite/funzioni/fn_annulla_contratto) · [vendite.fn_annulla_commessa](/dbzero/vendite/funzioni/fn_annulla_commessa) · [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — i verbi che confermano
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo che riapre si conferma

---

### 🎯 Scopo Principale

Impedisce di annullare in silenzio un documento che ha consumato qualcosa di un altro documento. Annullarlo restituisce ciò che aveva
consumato, e chi annulla deve vedere che cosa si riapre e confermare.

È un **avviso**, non un divieto: rifiuta il cambio di stato diretto e dice quanti legami ci sono. L'annullo vero passa dal verbo del
documento, che chiede la conferma.

---

### Su quali documenti

Bolla, ordine, preventivo, contratto, commessa e offerta. Su ogni strada che cambia lo stato: la scrittura diretta come il verbo.

Sull'**offerta** il legame è la revisione precedente: annullando l'ultima revisione viva, quella di prima torna emessa.

Il **reso** non ce l'ha, ed è voluto: un reso che ha già prodotto qualcosa non si annulla, e non c'è niente da confermare.

Che uno stato sia di annullo lo dice la bandiera `is_abortito` del vocabolario, non il nome dello stato: un secondo stato di annullo sarebbe
coperto da solo. Conta solo l'ingresso in quello stato.

---

### Il percorso, dal pulsante alla conferma

1. L'operatore preme «Annulla».
2. Il documento ha legami: il rifiuto dice che serve una conferma, e quanti sono.
3. La finestra mostra che cosa si riapre, riga per riga, da `vendite.fn_documento_legami`.
4. Alla conferma si chiama il verbo di annullo, passando **quanti legami si sono mostrati**.
5. Il verbo ritira ciò che va ritirato, apre la porta e cambia lo stato: qui il documento arriva senza consumi, e passa.

Se nel frattempo i legami sono cambiati, il verbo rifiuta con lo stesso codice e la finestra si ripresenta aggiornata: chi conferma
dichiara ciò che ha visto.

---

### Le due regole

* **Ciò che va ritirato rifiuta sempre**, porta aperta o no. È ogni legame che non è di sola provenienza: il consumo e, sulla commessa,
  l'onere. Il verbo lo ritira prima di cambiare stato; se ne resta uno, qualcosa si perderebbe in silenzio.
* **La sola provenienza** passa con la porta del ritiro aperta per **questo** documento, cioè dopo la conferma. È il caso dell'offerta da
  cui nascono un contratto o un ordine, e della revisione precedente di un'offerta: non si ritira.

---

### ⭐ Perché sulla tabella, e non nei servizi

Lo stato di una testata si cambia da molti posti, e con una regola nei servizi ne basta uno distratto perché il buco torni.

Un ritiro automatico chiuderebbe lo stesso buco, ma agirebbe a distanza: chi chiude l'ordine non vedrebbe che sta annullando anche delle
righe di commessa. Qui il ritiro non è mai silenzioso.

⚠️ Una riga di commessa ritirata resta annullata: riaprire il documento non la riporta indietro, la rifà l'invio in commessa.

---

### ⚠️ Parla dopo i divieti

Scatta dopo gli altri guard della testata: prima ciò che **vieta** (il passaggio di stato non ammesso, le righe di commessa già emesse, i
figli ancora vivi), poi ciò che **chiede conferma**. Altrimenti l'operatore confermerebbe per sentirsi dire che non poteva.

Viene però prima della copia delle bandiere di stato sulla riga, che chiude la sequenza.

---

### Gli argomenti del montaggio

Il documento, col codice della sua sorgente; la colonna di stato; il vocabolario degli stati. I sei codici ammessi sono `DDT_VENDITA`,
`ORDINE_VENDITA`, `PREVENTIVO`, `CONTRATTO`, `COMMESSA` e `OFFERTA_COMMERCIALE`: ogni altro valore è un montaggio sbagliato.

---

### Codici errore

* `E_DOC_ANNULLO_CON_LEGAMI` — l'annullo di un documento con legami, senza conferma. Il contesto dice quanti sono e quanti vanno
  ritirati.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — il montaggio è sbagliato.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — l'avviso, la conferma e la provenienza.
* `db/pgtap/vendite/test-ritiro-alla-chiusura-documento-v1.sql` — le righe di commessa del documento.
* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la bolla coi suoi ordini.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — la commessa.
* `db/pgtap/vendite/test-offerta-al-modello-v1.sql` — l'offerta.

---

### Note di migrazione

* 2026-10-11 — nasce come avviso comune. Prende il posto del ritiro automatico dalla commessa e della regola che stava sulla sola bolla,
  con il suo codice `E_DDT_ANNULLO_CON_LEGAMI`, ritirato.
* 2026-10-12 — entra la commessa.
* 2026-10-26 — entra l'offerta.

---

{% include-markdown "signature-core.md" %}
