## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_offerte_commerciali_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la tabella su cui è montato
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — il vocabolario, da cui il guard legge il significato degli stati
> * [config.stati_doc_offerte_transizioni](/dbzero/config/tabelle/stati_doc_offerte_transizioni) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_offerta](/dbzero/vendite/funzioni/fn_cambia_stato_offerta) — il verbo del cambio di stato, che passa da qui
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne i pulsanti con gli stessi motivi, nello stesso ordine
> * [script.fn_check_listino_congelabile](/dbzero/script/funzioni/fn_check_listino_congelabile) — se c'è una versione di listino da congelare
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — quale versione si congela
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — i prezzi in attesa o rifiutati
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — gli indirizzi che non sono del cliente
> * [script.fn_check_righe_documento](/dbzero/script/funzioni/fn_check_righe_documento) — le righe che non sono più ammesse
> * [script.fn_check_offerta_kit_con_componenti](/dbzero/script/funzioni/fn_check_offerta_kit_con_componenti) — i kit negoziati senza componenti
> * [script.fn_check_offerta_annullabile](/dbzero/script/funzioni/fn_check_offerta_annullabile) — i documenti vivi nati dall'offerta
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il significato di uno stato lo dice il vocabolario
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — il ciclo dell'offerta

---

### 🎯 Scopo Principale

Il guard del cambio di stato dell'offerta commerciale: giudica ogni passaggio, all'emissione congela la versione di listino, e scrive la data del passaggio.

---

### ⭐ Non riconosce mai uno stato dal suo codice

Ogni regola chiede a una colonna del vocabolario che cosa **significa** lo stato di partenza o di arrivo (`iniziale`, `emissione`, `accettazione`, `rifiuto`, `is_abortito`, `is_superato`). I codici servono solo ai messaggi. Spostata una marca nel vocabolario, il guard la
segue.

---

### Le regole, nell'ordine

Se lo stato non cambia, non fa niente.

1. **Il passaggio è nella matrice**, acceso (`E_OFFERTA_TRANSIZIONE_NON_AMMESSA`).
2. **Il rientro dal superamento.** Da uno stato superato si esce solo se non resta una revisione viva (`E_OFFERTA_RIENTRO_CON_REVISIONE_VIVA`). Il passaggio esiste per l'automatismo «annullo la revisione, l'offerta precedente torna viva», ma un passaggio ammesso vale per
   chiunque scriva: la condizione sta qui.
3. **L'emissione**, cioè il passaggio dalla bozza allo stato di emissione: il listino deve avere una versione con cui partire, e quella versione si **congela**. È quella già indicata, o quella in vigore oggi.
4. **I prezzi.** Verso l'emissione e verso l'accettazione non ci sono prezzi in attesa o rifiutati, sulle eccezioni o sui componenti accesi.
5. **Di nuovo l'emissione**: gli indirizzi sono del cliente, le righe sono ancora ammesse, e ogni kit col prezzo negoziato ha i suoi componenti.
6. **L'annullo.** Un contratto o un ordine ancora vivo nato dall'offerta si annulla prima.
7. **La data del passaggio**, secondo il significato dello stato d'arrivo.

I controlli sono gli stessi che spengono i pulsanti, nello stesso ordine: pulsante e guard non possono dissentire.

---

### Perché il kit senza componenti si ferma qui

Il prezzo negoziato di un kit è la somma dei suoi componenti. Senza, non avrebbe da dove ricomporsi, e nell'ordine tornerebbe quello del listino. Non si può chiedere alla nascita della riga, perché i componenti arrivano dopo di lei; e fuori bozza l'offerta non si corregge più.
Un kit senza quantità sarebbe esente, perché i componenti non li può avere; ma oggi un kit si vende solo a quantità fissa.

---

### ⚠️ Il rientro non è un invio al cliente

Quando un'offerta superata torna emessa arriva nello stato di emissione, ma non dalla bozza. Le regole dell'emissione e quella dei prezzi **non** la toccano: un prezzo rimasto non autorizzato fermerebbe l'annullo della revisione, cioè una via d'uscita.

---

### Le date

| Lo stato d'arrivo è | Si scrive |
| --- | --- |
| emissione | `data_emissione`, solo se è ancora vuota |
| accettazione | `data_accettazione` |
| rifiuto | `data_rifiuto` |
| annullo | `data_annullamento` |

⭐ `data_emissione` non si riscrive: il rientro è un secondo ingresso in quello stato, e cancellerebbe il giorno in cui l'offerta è stata davvero mandata al cliente.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_OFFERTA_TRANSIZIONE_NON_AMMESSA` | il passaggio non è nella matrice |
| `E_OFFERTA_RIENTRO_CON_REVISIONE_VIVA` | si esce dal superamento con una revisione viva |
| `E_OFFERTA_EMISSIONE_SENZA_VERSIONE_LISTINO` | si emette e il listino non ha una versione in vigore |
| `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA` | si emette con una versione indicata che è in bozza, o finita. Una futura si congela |
| `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO` | si emette o si accetta con un prezzo non autorizzato |
| `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` | si emette con un indirizzo di un altro cliente |
| `E_DOC_RIGA_NON_AMMESSA` | si emette con una riga non più ammessa |
| `E_OFFERTA_EMISSIONE_KIT_SENZA_COMPONENTI` | si emette con un kit negoziato senza componenti accesi |
| `E_OFFERTA_ANNULLO_CON_DOCUMENTI_VIVI` | si annulla con un contratto o un ordine vivo |

---

### Test

* `db/pgtap/vendite/test-offerta-guard-dal-vocabolario-v1.sql` — le date dal significato, una marca spostata, e nessun codice di stato nel corpo.
* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_state_machine.sql` — la matrice.
* `db/pgtap/vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1.sql` — la versione congelata.
* `db/pgtap/vendite/test-offerta-emissione-kit-con-componenti-v1.sql` — il kit senza componenti.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-rientro-padre-revisione-annullata.sql` — il rientro.

---

{% include-markdown "signature-core.md" %}
