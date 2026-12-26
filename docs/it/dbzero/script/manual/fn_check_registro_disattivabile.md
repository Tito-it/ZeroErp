## 📘 Documentazione Concettuale – Funzione `script.fn_check_registro_disattivabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro che si vuole spegnere
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori, la figlia che trattiene quasi sempre
>
> Approfondimento funzioni:
>
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — il guard generico che rifiuta davvero lo spegnimento, uno per figlia
> * [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — l'altro divieto sullo stesso registro
> * [script.fn_check_famiglia_documento_disattivabile](/dbzero/script/funzioni/fn_check_famiglia_documento_disattivabile) — lo stesso divieto, un piano più sopra
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — registri e contatori
> * [Automazione DB](/guide/automazione-db) — l'automazione che monta i guard di disattivazione dalle chiavi esterne

---

### 🎯 Scopo Principale

Dice perché un registro di numerazione non si può spegnere; se si può, risponde con un elenco vuoto.

La legge l'**elenco dei registri**, che spegne il cestino della riga e mostra il motivo invece di far scoprire il
vincolo premendo. A rifiutare lo spegnimento non è lei: sono i guard generici di disattivazione che l'automazione monta
sul registro, uno per ogni tabella che lo referenzia.

---

### ⭐ Ogni figlia che trattiene è un motivo

Ogni tabella con una chiave esterna verso il registro riceve dall'automazione un guard di disattivazione. La check
ripete, figlia per figlia, la domanda che quel guard farebbe, col codice che quel guard solleverebbe:

| Figlia | Motivo | Trattiene se |
| --- | --- | --- |
| `vendite.commesse` | `HA_COMMESSE` | esiste una commessa sul registro |
| `vendite.ddt` | `HA_DDT` | esiste un documento di trasporto |
| `vendite.fatture` | `HA_FATTURE` | esiste una fattura |
| `vendite.ordini` | `HA_ORDINI` | esiste un ordine |
| `vendite.registri_fatturazione_progressivi` | `HA_PROGRESSIVI` | esiste un contatore **acceso** |
| `vendite.resi` | `HA_RESI` | esiste un reso |
| `vendite.tipi_doc_fiscale_registri` | `HA_MAPPING_TIPO_DOC` | esiste un abbinamento col tipo di documento fiscale |
| `pagamenti.vendite_contabili` | `HA_DISTINTE` | esiste una distinta di incasso |

⚠️ La domanda è quella del guard, non una scelta della check. Una figlia che ha la colonna `attivo` trattiene con le
sole righe accese, e il codice è `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`: è il caso dei contatori. Una figlia che non ce l'ha
trattiene con la sola esistenza, e il codice è `E_ATTIVO_BLOCK_CHILDREN_EXIST`. Un motivo che chiedesse righe accese dove
il guard conta l'esistenza direbbe «si può spegnere» dove il guard rifiuta.

Ne discendono due durezze da sapere. Basta un documento numerato perché esista un contatore acceso, quindi il cestino è
quasi sempre spento su un registro che ha lavorato. E un documento che non si cancella (una commessa, una distinta
numerata) trattiene il registro per sempre.

---

### ⭐ L'ordine è quello dei guard

I guard di disattivazione scattano in ordine di nome, e il loro nome segue il nome della tabella figlia. I motivi
seguono lo stesso ordine, così il primo motivo mostrato è esattamente il rifiuto che l'operatore riceverebbe premendo: un
ordine diverso farebbe dire al pulsante «ha fatture» e all'errore «ha DDT» sullo stesso registro.

Una figlia nuova riceve il guard dall'automazione senza annunciarlo: l'elenco delle figlie qui è scritto a mano perché
ogni motivo ha la sua reason_key, e un test confronta i guard montati con quelli coperti dalla check.

---

### Che cosa porta ogni motivo

La reason_key sta sotto `amministrazione.registri_fatturazione.disattiva_blocco`. Non ci sono **valori**: le frasi dei
due codici non hanno segnaposti. Il **dettaglio** porta il registro, il suo codice e quante righe della figlia lo
trattengono.

---

### ⚠️ Gira coi privilegi del proprietario, e qui è obbligatorio

Le tabelle dei documenti hanno la RLS per emittente. Un conteggio fatto coi privilegi di chi chiama non vedrebbe i
documenti di un altro emittente e risponderebbe «si può spegnere» proprio nel caso da bloccare. Per questo la funzione è
`SECURITY DEFINER`, e un registro inesistente è davvero inesistente, non solo invisibile.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — identificativo assente o non positivo, oppure registro inesistente: qui si solleva
  invece di rispondere vuoto.
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, `E_ATTIVO_BLOCK_CHILDREN_EXIST` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-fn-check-registro-disattivabile-v1.sql` — un registro senza figlie si spegne; un contatore acceso lo trattiene e
  la check dice la stessa cosa del rifiuto; la check copre tutti i guard montati; l'ordine fra contatori e distinte; una
  distinta trattiene anche a contatore spento.
* `test-bersaglio-guard-attivo-v1.sql` — i motivi non portano valori, perché le frasi dei due codici non ne hanno.

---

### Note di migrazione

* 2026-08-31 — documenti di trasporto, ordini e resi prendono il registro, e con lui il loro guard e il loro motivo.
* 2026-09-02 — le commesse prendono il registro.
* 2026-09-17 — le distinte di incasso prendono il registro: prima figlia fuori dallo schema `vendite`.

---

{% include-markdown "signature-core.md" %}
