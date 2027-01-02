## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [config.transizioni_stati_contratti](/dbzero/config/tabelle/transizioni_stati_contratti) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — i legami che l'annullo riapre
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro, comuni a tutti i documenti
> * [vendite.fn_cambia_stato_contratto](/dbzero/vendite/funzioni/fn_cambia_stato_contratto) — il verbo che scrive lo stato
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — la fine di un contratto attivo
> * [vendite.fn_annulla_offerta](/dbzero/vendite/funzioni/fn_annulla_offerta) — lo stesso verbo per l'offerta
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — l'annullo e i legami
> * [Gestione contratti](/guide/gestione-contratti) — il ciclo del contratto

---

### 🎯 Scopo Principale

Annulla un contratto, dopo che l'operatore ha confermato che cosa l'annullo riapre. Restituisce quanti legami sono stati confermati.

È tutto in una transazione: se un controllo rifiuta, il contratto resta com'era.

---

### Si annulla la bozza, non il contratto attivo

La matrice ammette l'annullo solo dalla bozza. Un contratto attivo **si cessa**, con la sua data di fine: ha già dato prezzi e forse addebiti, e non si può far finta che non ci sia stato.

---

### Prima ciò che vieta, poi la conferma, poi lo stato

1. **Ciò che vieta.** Un contratto con righe di commessa già emesse verso una fattura non si annulla.
2. **La conferma.** Chi annulla dichiara **quanti** legami ha visto; se il numero non corrisponde a quelli di adesso l'annullo è rifiutato (`E_DOC_ANNULLO_CON_LEGAMI`). Così nessuno conferma
   un elenco che nel frattempo è cambiato. Senza legami non c'è niente da confermare.
3. **Il ritiro e lo stato.** Le righe di commessa non ancora emesse si annullano, e il contratto passa allo stato di annullo, che si legge dal vocabolario.

⭐ L'ordine conta: non si chiede di confermare un ritiro che il cambio di stato rifiuterebbe comunque.

---

### Quali sono i legami

* **L'offerta da cui il contratto nasce.** Annullato il contratto, l'offerta torna trasformabile: può generare un altro contratto, o un ordine. Il contratto annullato conserva la sua
  provenienza.
* **Le righe di commessa** che il contratto ha mandato e che nessuno ha ancora emesso.

---

### Il perimetro e il permesso

Un contratto che l'operatore non vede è come inesistente. L'annullo di una bozza non chiede un'azione sua: basta il permesso sui contratti, che controlla il backend.

La funzione gira coi diritti del proprietario perché la porta del ritiro dei legami si apre solo a lui; per questo controlla da sé il perimetro di chi chiama.

---

### ⚠️ Che cosa oggi non copre

* **Il contratto chiuso per fare posto a questo non si riapre.** Se la bozza è nata da un'offerta con la successione confermata, il contratto precedente è già stato accorciato. L'annullo non
  lo riporta com'era, e non lo elenca fra i legami (OC-5).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — il contratto non è indicato.
* `E_CONTRATTO_NON_TROVATO` — il contratto non c'è, o è fuori perimetro.
* `E_DOC_ANNULLO_CON_LEGAMI` — i legami confermati non sono quelli di adesso.
* `E_DOC_GIA_NELLO_STATO` — il contratto è già annullato.
* `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA` — il contratto non è in bozza.

---

### Test

* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — l'offerta come legame, la conferma che non corrisponde, l'offerta che torna trasformabile.
* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — il verbo nel modello del documento.

---

{% include-markdown "signature-core.md" %}
