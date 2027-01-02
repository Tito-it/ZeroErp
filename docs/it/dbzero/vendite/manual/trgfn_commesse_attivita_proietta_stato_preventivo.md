## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_attivita_proietta_stato_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la tabella su cui è montato
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il preventivo di cui si aggiorna lo stato
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — la regola: accettato o evaso
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento delle righe

---

### 🎯 Scopo Principale

Tiene lo stato del preventivo allineato a ciò che è andato in commessa: quando una riga di commessa nata da un preventivo appare, cambia
stato di emissione o sparisce, il preventivo si riproietta fra `ACCETTATO` ed `EVASO`.

---

### ⭐ Perché un trigger

Lo stato dell'ordine lo riproiettano le funzioni madri che scrivono i legami con le bolle. L'invio in commessa invece **non ha una madre
nel database**: lo orchestra il backend, riga per riga. La riga di commessa è l'unico punto che vede **ogni strada**:

* l'invio singolo e quello di massa;
* il ritiro all'annullo di un documento;
* l'annullo della commessa;
* la cancellazione di una riga.

---

### Quando non fa niente

Le righe senza documento e quelle di altri documenti escono subito. Un preventivo che chi scrive non vede non si tocca: il trigger gira
coi suoi diritti.

Durante l'invio di molte righe il preventivo diventa `EVASO` una volta sola, all'ultima: la proiezione scrive solo se lo stato cambia. Per
ogni riga rilegge però che cosa resta da mandare del preventivo.

---

### Test

* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — il preventivo che torna accettato e di nuovo evaso.

---

### Note di migrazione

* 2026-10-12 — nasce: prima l'invio di massa lasciava il preventivo accettato (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
