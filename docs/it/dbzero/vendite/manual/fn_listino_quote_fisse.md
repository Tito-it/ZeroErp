## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_quote_fisse`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — le quote degli articoli semplici
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — le quote che sono kit
> * [config.listini_tipologie](/dbzero/config/tabelle/listini_tipologie) — quali tipologie sono quote fisse
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — il ritmo della quota
> * [vendite.fn_articolo_erogazioni](/dbzero/vendite/funzioni/fn_articolo_erogazioni) — come l'articolo si eroga
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — gli addebiti dei contratti
> * [vendite.fn_contratto_canone_pezzi](/dbzero/vendite/funzioni/fn_contratto_canone_pezzi) — i periodi di un canone
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — come il contratto si addebita

---

### 🎯 Scopo Principale

Elenca le quote fisse di una versione di listino: le voci che **ogni contratto** del listino paga da sé, senza averle scelte.

È la base dell'addebito dei contratti: dice quali quote un listino ha, con quale ritmo e con quale misura.

---

### Che cosa è una quota fissa

Un articolo la cui tipologia è marcata come quota fissa (`e_quota_fissa`). Nella versione può stare in due modi, e la funzione li mette
insieme, una riga per articolo:

* come **articolo semplice**, con la sua riga di prezzo accesa e l'unità di quella riga;
* come **kit**, se la versione ha i prezzi dei suoi componenti: l'unità è quella del kit.

Se un articolo semplice ha più righe in unità diverse se ne prende una, e quella con la periodicità viene prima.

---

### Quando una quota non si addebita da sé

La funzione non scarta niente: dice ciò che manca, e chi addebita decide.

* **Senza periodicità** il ritmo non c'è. All'attivazione la versione si ferma; può succedere dopo, se cambia il catalogo.
* **Senza un'erogazione a canone** come erogazione di default dell'articolo la fonte della quantità è vuota: la quota non parte da sé.

Per una quota a durata esce anche come si conta l'unità sul calendario.

---

### ⚠️ Non guarda se la versione è in vigore

Riceve una versione e ne elenca le quote, anche se è una bozza o è finita. Quale versione valga in un giorno lo decide chi chiama: chi
addebita legge anche le versioni passate, perché una quota tolta dal listino nuovo va addebitata fino a quando c'era.

---

### Test

Nessun test la nomina. La coprono quelli che provano gli addebiti:

* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — la quota fissa di un kit si addebita.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — la quota tolta e quella nuova, per chi blocca i prezzi e per chi segue.

---

### Note di migrazione

* 2026-12-17 — nasce quando i contratti cominciano a seguire il listino da una versione all'altra.

---

{% include-markdown "signature-core.md" %}
