## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_contratti_senza_prezzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — i contratti che seguono il listino
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione che finisce
>
> Approfondimento funzioni:
>
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — «Chiudi», prima del quale si avvisa
> * [vendite.fn_attiva_versione_listino](/dbzero/vendite/funzioni/fn_attiva_versione_listino) — «Attiva», prima del quale si avvisa
> * [vendite.fn_listini_in_scadenza_senza_successore](/dbzero/vendite/funzioni/fn_listini_in_scadenza_senza_successore) — l'avviso sui listini in scadenza
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — il listino che finisce, e il vuoto fra due versioni
> * [Gestione contratti](/guide/gestione-contratti) — il contratto segue il listino, salvo i prezzi bloccati

---

### 🎯 Scopo Principale

Dice quanti contratti restano senza prezzi se una versione di listino finisce un certo giorno, e da quale giorno.

Serve ad avvisare prima di «Chiudi», e prima di attivare una bozza che ha già una fine. Non vieta e non scrive niente: la decisione resta a
chi lavora.

---

### Quali contratti conta

* sono in vigore (lo stato di emissione del contratto);
* **seguono** quel listino: quelli a prezzi bloccati tengono la loro versione anche quando è finita, e non contano;
* durano oltre la fine proposta.

---

### Quando un contratto è coperto

Si guarda un giorno solo: il giorno dopo la fine, oppure l'inizio del contratto se viene dopo. Il contratto è coperto se quel giorno vale
un'altra versione accesa e attivata dello stesso listino, che comincia dopo questa. Una bozza non copre: non dà prezzi.

⚠️ La risposta dice il **primo** vuoto, non quelli che possono venire dopo.

---

### Esce sempre una riga

Zero contratti e nessun giorno se non resta scoperto nessuno, o se la fine proposta è vuota: una versione senza fine non lascia vuoti.

Il conteggio è di ciò che **vede chi chiede**: la sicurezza per riga dei contratti si applica.

---

### ⚠️ Che cosa oggi non copre

* «C'è una versione che copre dopo?» è scritto in modo diverso qui e in `vendite.fn_listini_in_scadenza_senza_successore`. Se fra due
  versioni c'è un vuoto, questa funzione conta i contratti scoperti mentre quell'avviso tace (LI-28).

---

### Test

* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — il contratto a prezzi bloccati non si conta fra chi resta senza prezzi.

---

{% include-markdown "signature-core.md" %}
