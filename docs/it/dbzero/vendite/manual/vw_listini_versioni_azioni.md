## 📘 Documentazione Concettuale – Vista `vendite.vw_listini_versioni_azioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni di cui dice le azioni
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni
>
> Approfondimento viste:
>
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — le azioni di una riga che c'è, rettifica compresa
>
> Approfondimento funzioni:
>
> * [script.fn_check_versione_listino_attivabile](/dbzero/script/funzioni/fn_check_versione_listino_attivabile) — la regola di «Attiva»
> * [script.fn_check_versione_listino_eliminabile](/dbzero/script/funzioni/fn_check_versione_listino_eliminabile) — la regola di «Elimina»
> * [script.fn_check_versione_listino_chiudibile](/dbzero/script/funzioni/fn_check_versione_listino_chiudibile) — la regola di «Chiudi»
> * [script.fn_check_listino_riga_scrivibile](/dbzero/script/funzioni/fn_check_listino_riga_scrivibile) — la regola «solo in bozza» delle scritture
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — chi può attivare, e da quale stato
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la vita di una versione

---

### 🎯 Scopo Principale

Dice, per ogni versione di listino, quali azioni si possono fare e, se non si possono, perché.

È ciò che l'interfaccia legge per accendere i pulsanti. Per ogni azione c'è il motivo, con la sua chiave di traduzione; un motivo vuoto vuol dire che
niente la vieta.

---

### Le azioni sulla versione

| Azione | Quando è spenta |
| --- | --- |
| **Attiva** (`ATTIVA_VERSIONE_LISTINO`) | la versione è spenta, non ha prezzi, ha una quota fissa a canone senza periodicità, o un prezzo in un'unità che non si converte per tutto il periodo |
| **Elimina** (`ELIMINA_VERSIONE_LISTINO`) | non è in bozza, o un documento la usa |
| **Chiudi** (`CHIUDI_VERSIONE_LISTINO`) | è in bozza; è finita, con una versione successiva; è finita, e una sua riga oggi non sarebbe ammessa |

Su una versione finita che è l'ultima del listino «Chiudi» è acceso: la riapre. Si legge **senza una data**: che la fine scelta non stia nel passato lo
giudica il verbo, quando la data c'è.

«Clona» non ha una voce: si copia da qualunque stato.

---

### Le scritture dentro la versione

| Azione | Che cosa scrive |
| --- | --- |
| **Aggiungi riga** (`AGGIUNGI_RIGA_LISTINO`) | una riga nuova |
| **Variazione %** (`VARIA_PREZZI_LISTINO`) | i prezzi delle righe, tutti o in parte |
| **Prezzi dei componenti** (`PREZZI_BUNDLE_LISTINO`) | i prezzi di un kit |
| **Periodicità del kit** (`PERIODICITA_KIT_LISTINO`) | il ritmo di un kit |

Si fanno tutte **solo in bozza**, con una regola sola: `VERSIONE_CHIUSA` se la versione è finita, `VERSIONE_NON_IN_BOZZA` se è attivata e non finita. Hanno
comunque una voce per ciascuna, perché il registro lega ogni azione alle sue colonne e al suo verbo.

Il prezzo sbagliato di una riga in uso si **rettifica**: quell'azione è della riga, e sta nell'altra vista.

---

### ⭐ Il motivo è quello dell'errore

La vista chiama le stesse regole con cui i verbi e i guard rifiutano, e ne prende il primo motivo. Il pulsante spento e il rifiuto non possono dire due
cose diverse.

---

### Che cosa non dice

* **Chi** può attivare, e da quale stato: lo dice la lista, con i permessi sul passaggio.
* Lo stato della versione.

Mostra i soli listini del proprio perimetro. Si filtra per listino o per versione.

---

### Test

* `db/pgtap/vendite/test-listino-versione-al-modello-v1.sql` — «Attiva» e il suo motivo.
* `db/pgtap/vendite/test-fn-elimina-versione-listino-v1.sql` — «Elimina».
* `db/pgtap/vendite/test-fn-chiudi-clona-versione-listino-v1.sql` — «Chiudi».
* `db/pgtap/vendite/test-listino-riga-scrivibile-v1.sql` — le quattro scritture.
* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — «Chiudi» sulla versione finita.

---

{% include-markdown "signature-core.md" %}
