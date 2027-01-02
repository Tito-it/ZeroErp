## 📘 Documentazione Concettuale – Tabella `vendite.ordini_righe_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta base
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init) — scrive i componenti di una riga nuova
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente è della distinta
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — il componente obbligatorio non si toglie
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente in attesa di approvazione è fermo
> * [script.trgfn_componenti_calcola_quantita](/dbzero/script/funzioni/trgfn_componenti_calcola_quantita) — la quantità dal coefficiente
> * [script.trgfn_componenti_propaga_qta](/dbzero/script/funzioni/trgfn_componenti_propaga_qta) — la quantità quando cambia la riga
> * [script.trgfn_componenti_ricalcola_padre](/dbzero/script/funzioni/trgfn_componenti_ricalcola_padre) — il prezzo del kit
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — ferma la conferma con un prezzo non autorizzato
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'articolo composito sull'ordine
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti e la sua approvazione

---

### 🎯 Scopo Principale

I componenti di una riga d'ordine il cui articolo è un kit: una riga per componente della distinta, con la sua quantità e il suo prezzo, trattabile uno per uno.

Conta solo se l'articolo è un kit (`is_composito`). Un articolo che non lo è non ha righe qui: il suo prezzo sta sulla riga d'ordine.

---

### Una copia della distinta, non un rimando

Ogni componente cita la voce della distinta da cui viene e ne copia il coefficiente. La distinta può cambiare dopo: l'ordine tiene la sua.

Quando il componente nasce, la voce dev'essere nella distinta dell'articolo della riga, in vigore alla data dell'ordine. Una voce spenta o chiusa più tardi non ferma le modifiche che non toccano quel legame. Nella stessa riga un
componente compare una volta sola.

La copia dell'articolo componente è ridondante di proposito: si legge l'articolo senza passare dalla distinta, e un controllo la tiene uguale.

Ci sono **tutti** i componenti, anche quelli che la fattura non mostrerà. Come un componente si vede in fattura (`NASCOSTO`, `DESCRITTIVO`, `VALORIZZATO`) è una regola della presentazione, scritta sulla distinta: non decide quali
righe ci sono qui.

---

### Le quantità

La quantità del componente è quella della riga per il coefficiente, e la scrive il database. Se cambia la riga, i componenti la seguono.

L'unità di misura è quella **del componente**, non del kit, ed è obbligatoria: un kit può essere fatto di pezzi, metri e ore.

---

### Il prezzo del kit viene da qui

Il prezzo della riga è la somma dei prezzi dei componenti accesi per il loro coefficiente, e si ricalcola a ogni modifica.

⛔ Sulla riga di un kit il prezzo non si scrive a mano.

Ogni componente ha sempre un prezzo, con la sua provenienza: a mano, o dal listino con versione e riga. Accanto resta il contesto della ricerca (emittente, data, cliente, utility), per chi dovrà capire quel prezzo più avanti.

Quando l'ordine va in commessa, e quando si copia in bolla, i prezzi si prendono da qui, **senza richiederli al listino**: valgono quelli dell'ordine.

---

### Il componente obbligatorio

Un componente che la distinta dice obbligatorio non si spegne e non si toglie da solo (`E_DOC_COMPONENTE_OBBLIGATORIO`): se ne va solo con la sua riga. E non ha prezzo zero (`E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`).

Uno facoltativo può valere zero. Un prezzo **negativo** è ammesso per tutti e due: serve a uno sconto o a un abbuono dentro il kit.

---

### Il prezzo che aspetta un'approvazione

`stato_approvazione_prezzo` dice se il prezzo è in attesa, approvato o rifiutato; vuoto, nessuno l'ha messo in discussione.

* Un componente in attesa è fermo finché la pratica non si chiude (`E_COMPONENTE_PREZZO_PENDENTE`).
* Con un componente acceso in attesa o rifiutato l'ordine **non si conferma** (`E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO`).

⭐ Il secondo controllo vale solo per la conferma dalla bozza. Il rientro a confermato, quando una bolla si annulla, non conferma niente di nuovo e non si ferma.

---

### Solo in bozza

Fuori bozza i componenti non si aggiungono, non si cambiano e non si tolgono (`E_RIGA_DOC_NON_BOZZA`). In bozza, togliendo la riga del kit se ne vanno con lei.

---

### ⚠️ Che cosa oggi non copre

* **Lo zero passato alla nascita ha una frase povera.** Quando i componenti si scrivono con i prezzi decisi da chi chiama, lo zero su un obbligatorio lo ferma prima la funzione che li scrive, con un codice generico. Lo racconta
  [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init). (OR-4)

---

### Codici errore

* `E_DOC_RIGA_NON_COMPOSITO`, `E_DOC_COMPONENTE_NON_BOM`, `E_DOC_COMPONENTE_ID_INCOERENTE`, `E_DOC_COMPONENTE_BOM_NON_VALIDA` — il componente non corrisponde alla distinta del kit.
* `E_DOC_COMPONENTE_OBBLIGATORIO` — si spegne o si toglie un componente obbligatorio.
* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` — prezzo zero su un obbligatorio.
* `E_COMPONENTE_PREZZO_PENDENTE` — si cambia un componente col prezzo in approvazione.
* `E_RIGA_DOC_NON_BOZZA` — l'ordine non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-ordini-righe-componenti-v1.sql` — la tabella, i vincoli, la scrittura dei componenti.
* `db/pgtap/vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1.sql` — il componente in attesa e quello obbligatorio, su tutte le famiglie di documenti.
* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql` — la conferma ferma con un prezzo non autorizzato.
* `db/pgtap/rls/test-rls-ordini-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-05-13 — una riga per ogni componente della distinta; prima solo per quelli esposti in fattura.
* 2026-09-24 — un prezzo in attesa o rifiutato ferma la conferma dell'ordine.
* 2026-10-01 — l'esposizione in fattura passa da sì/no a tre modi.
* 2026-10-02 — l'unità di misura del componente è obbligatoria, e il ripiego su quella del kit è ritirato.

---

{% include-markdown "signature-core.md" %}
