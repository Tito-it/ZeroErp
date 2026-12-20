## 📘 Documentazione Concettuale – Funzione `script.fn_check_listino_congelabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni fra cui si sceglie quella con cui partire
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — il vocabolario che dice quale stato è la bozza
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — sceglie la versione che questa check giudica
> * [vendite.trgfn_offerte_commerciali_guard_transizione](/dbzero/vendite/funzioni/trgfn_offerte_commerciali_guard_transizione) — rifiuta l'emissione dell'offerta col primo motivo
> * [vendite.trgfn_contratti_freeze_listino_versione](/dbzero/vendite/funzioni/trgfn_contratti_freeze_listino_versione) — rifiuta l'attivazione del contratto col primo motivo
> * [script.fn_available_actions_offerta](/dbzero/script/funzioni/fn_available_actions_offerta) — spegne «Emetti» col motivo
> * [script.fn_available_actions_contratto](/dbzero/script/funzioni/fn_available_actions_contratto) — spegne «Attiva» col motivo
> * [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) — dice se la versione è finita
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — versioni, stati e congelamento
> * [Gestione delle offerte commerciali](/guide/gestione-offerte-commerciali) — l'emissione dell'offerta
> * [Gestione dei contratti](/guide/gestione-contratti) — l'attivazione del contratto

---

### 🎯 Scopo Principale

Dice perché un'offerta commerciale non si può emettere, o un contratto attivare, per mancanza di una versione di
listino con cui partire; se la versione c'è, risponde con un elenco vuoto.

La stessa risposta la leggono i pulsanti «Emetti» dell'offerta e «Attiva» del contratto, che si spengono col motivo, e
i guard di quelle due transizioni, che rifiutano col primo motivo: pulsanti e guard non possono dissentire. La check non
solleva errori di dominio.

---

### La versione giudicata è quella operativa

La versione con cui il documento parte la sceglie `vendite.fn_listino_versione_operativa`: quella fissata sul documento,
se c'è, altrimenti quella in vigore alla più tarda fra la data operativa di oggi e la decorrenza indicata, cioè l'inizio
del contratto quando deve ancora cominciare. La congelano l'offerta e il contratto a prezzi bloccati; gli altri contratti
seguono il listino, ma senza una versione non hanno prezzi.

Un documento senza listino non produce motivi: è il negoziato puro del contratto, e lo giudica il guard che congela la
versione.

---

### I motivi, in ordine

| Ordine | Motivo | Quando | Per chi |
| --- | --- | --- | --- |
| 1 | `LISTINO_SENZA_VERSIONE_IN_VIGORE` | nessuna versione del listino è in vigore quel giorno | offerta e contratto, ognuno col proprio codice |
| 2 | `LISTINO_VERSIONE_NON_ATTIVA` | la versione fissata è ancora in bozza, oppure è finita | solo offerta |

* Una versione **futura** si congela: non è un motivo.
* Il secondo motivo non vale per il contratto, che tiene la versione che l'offerta accettata gli ha portato anche se nel
  frattempo è finita.
* La bozza si riconosce dallo stato iniziale del vocabolario delle versioni, la fine dalla data di fine della versione.

I motivi sono esclusivi: la check risponde al più con uno. Ogni motivo porta la reason_key, un dettaglio col listino, la
data o la versione giudicata, e i valori vuoti, perché le frasi sono chiuse.

---

### Il documento è un selettore

Il primo parametro dice quale documento si giudica: `OFFERTA_COMMERCIALE` oppure `CONTRATTO`, i codici delle sorgenti.
Un altro valore è un errore del chiamante, non del dato.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il documento indicato non è né un'offerta commerciale né un contratto.
* `E_OFFERTA_EMISSIONE_SENZA_VERSIONE_LISTINO`, `E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO`,
  `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-offerta-emissione-congela-listino-v1.sql`, `test-fn-available-actions-offerta-v1.sql` — l'emissione
  dell'offerta e il pulsante che si spegne.
* `test-contratto-segue-listino-v1.sql`, `test-listino-versione-in-vigore-v1.sql`,
  `test-listino-versione-finita-dalle-date-v1.sql` — la versione in vigore, la decorrenza del contratto e la versione
  finita.
* `test-rubinetto-primo-motivo-v1.sql` — i guard sollevano il primo motivo.

---

{% include-markdown "signature-core.md" %}
