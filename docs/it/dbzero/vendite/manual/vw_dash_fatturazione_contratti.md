## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_contratti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il documento
> * [config.stati_doc_contratti](/dbzero/config/tabelle/stati_doc_contratti) — lo stato e il suo significato
> * [config.motivi_fermo](/dbzero/config/tabelle/motivi_fermo) — la classe e l'azione dei due motivi
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — l'unione delle aree, da cui si legge
> * [vendite.vw_dash_aperto_documenti](/dbzero/vendite/views/vw_dash_aperto_documenti) · [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — le due lenti
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratti_addebiti_maturati](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati) — da dove viene il giudizio
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — i due motivi, per chi non sviluppa
> * [Gestione contratti](/guide/gestione-contratti) — come il contratto si addebita

---

### 🎯 Scopo Principale

I contratti nei cruscotti della fatturazione: una riga per contratto, che dice se ha tutto in commessa oppure è fermo, e perché.

L'area si conta e basta: un contratto non ha un totale, e i valori in euro sono vuoti. Non ha nemmeno un mese di competenza.

---

### ⭐ Il giudizio viene dalla regola che manda i canoni

Un contratto è in pari quando, al giro di oggi, non c'è niente da mandare in commessa e niente che non possa partire. Lo dice la stessa funzione che manda
gli addebiti: il cruscotto e l'invio non possono pensarla diversamente.

Si giudicano i contratti **attivi** e **cessati**, che sono quelli che l'invio legge. Una **bozza** non si giudica: passato avanti e motivo restano vuoti. Un
contratto annullato non compare.

---

### I due motivi

| Motivo | Quando | Classe |
| --- | --- | --- |
| `CANONE_NON_GENERABILE` | un canone non può partire: manca la periodicità, la quota fissa non si eroga più a canone, la durata non ha un calendario, manca il prezzo alla data | anomalia: si rivede il contratto |
| `CANONE_NON_GENERATO` | un addebito maturato (canone, una tantum, storno) non è ancora in commessa | recuperabile: si manda |

Se ci sono tutti e due vince il primo: l'invio da solo non lo risolve. Le righe di un contratto fuori dalla bozza sono ferme, e il rimedio non sta nella
riga.

⚠️ **Alcune anomalie non si spengono.** Un contratto cessato con una riga che non può partire resta un'anomalia, perché non si riapre. Una quota fissa
senza periodicità nel listino rende anomalo ogni contratto di quel listino che non la esclude: è un difetto del listino, e la segnalazione è giusta.

---

### La data da cui si conta l'anzianità

Di norma è l'inizio della validità: «in essere da». Se il contratto è fermo è l'addebito più vecchio che aspetta, e **mai dopo oggi**: lo storno di una
cessazione programmata ha la competenza nel futuro.

---

### Che cosa ne segue nelle due lenti

* **Situazione aperta**: un contratto attivo con tutto in commessa esce, e rientra quando matura il periodo dopo. Le bozze restano; i cessati sono chiusi, e non
  ci sono.
* **Backlog**: i contratti fermi entrano, anche uno cessato con uno storno da mandare.

---

### Per ordinare per numero

Anno, serie e progressivo sono sempre vuoti: il contratto prende il codice dal catalogo dei formati, non da un registro. Le colonne ci sono perché l'unione le
chiede a ogni area.

---

### Chi vede che cosa

Ogni operatore vede i contratti delle sue aziende.

---

### Test

* `db/pgtap/vendite/test-vw-dash-contratti-giudizio-v1.sql` — il giudizio, i due motivi e le due lenti.
* `db/pgtap/vendite/test-vw-dash-fatturazione-v1.sql` · `db/pgtap/vendite/test-vw-dash-aperto-v1.sql` · `db/pgtap/vendite/test-vw-dash-backlog-v1.sql` — l'area dentro
  le altre viste.

---

### Note di migrazione

* 2026-07-07 — una riga per contratto: prima ce n'era una per ogni mese.
* 2026-10-31 — il giudizio si accende. Era sospeso finché non esisteva l'invio dei canoni: senza, ogni contratto sarebbe stato fermo per sempre.

---

{% include-markdown "signature-core.md" %}
