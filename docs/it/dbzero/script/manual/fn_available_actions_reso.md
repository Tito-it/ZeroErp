## 📘 Documentazione Concettuale – Funzione `script.fn_available_actions_reso`

> **Ultimo aggiornamento**: 12 dicembre 2026

> 👀 **Vedi anche**
>
> [config.transizioni_stati_reso](/dbzero/config/tabelle/transizioni_stati_reso) ·
> [vendite.trgfn_resi_guard_transizione](/dbzero/vendite/funzioni/trgfn_resi_guard_transizione) (lato write) ·
> [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) (mirror)

---

### 🎯 Scopo Principale

(rev 2026-07-13)

Capability del reso per il detail API, **data-driven** da `config.transizioni_stati_reso`. È il
lato-**lettura** simmetrico al guard `trgfn_resi_guard_transizione` (stessa matrice: uno valida, uno
espone), così il FE **non hardcoda** i pulsanti.

`STABLE`, `SECURITY INVOKER`. Ritorna JSONB: `available_actions` (transizioni ammesse col filtro
`manuale`, ordinate), `can_change_state`, `can_edit_testata`, `can_edit_righe`, `can_riconsegna`,
`non_editable_fields`, `stato_info_key`, `stato_codice`.

### Gli stati dal vocabolario

La funzione non nomina i codici degli stati: ogni significato viene da una colonna di
[config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso).

| Chiave o motivo | Da dove viene |
| --- | --- |
| i motivi dell'annullo | l'azione verso lo stato di **annullo** (`is_abortito` della destinazione) |
| i motivi della merce | l'azione verso lo stato di **emissione** (`emissione` della destinazione): la conferma |
| `can_edit_righe` | il lock delle righe, [`script.fn_doc_riga_modificabile`](/dbzero/script/funzioni/fn_doc_riga_modificabile)`('vendite.resi_righe', stato)`: la stessa risposta del trigger |
| `can_riconsegna` | lo stato corrente è quello di **emissione** |

I motivi della merce si calcolano in ogni stato: li legge la sola azione verso lo stato di
emissione, e da quali stati si conferma lo dice la matrice. Con il seed la conferma parte solo
dalla bozza.

`can_riconsegna` è la porta dei tre verbi della riconsegna,
[`vendite.fn_genera_ddt_riconsegna`](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna),
[`vendite.fn_chiudi_riconsegna_reso`](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) e
[`vendite.fn_riapri_riconsegna_reso`](/dbzero/vendite/funzioni/fn_riapri_riconsegna_reso), che fuori
dallo stato di emissione rifiutano con `E_RESO_NON_CONFERMATO`. Il drawer del reso accende la
ri-spedizione da questa chiave, non dal codice CONFERMATO.

Test: `db/pgtap/vendite/test-reso-stati-dal-vocabolario-v1.sql`, con le marche `iniziale` ed
`emissione` spostate.

### ⭐ La transizione ad ANNULLATO si spegne col motivo (20-08-2026, 12-12-2026)

Se un reso si può annullare lo dice
[script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile), la stessa
check da cui il verbo `vendite.fn_annulla_reso` solleva il primo motivo. Con un motivo, l'azione
`annulla` esce spenta col primo e porta l'array intero in `reasons`; per un accredito:

```text
enabled     = false
reason      = RESO_CON_ACCREDITI
reason_key  = vendite.reso.annulla_reason.con_accrediti
```

Gli altri due motivi sono il reso già ri-spedito (`RESO_RISPEDITO`,
`vendite.reso.annulla_reason.rispedito`) e la merce già ripartita (`RESO_MERCE_USCITA`,
`vendite.reso.annulla_reason.merce_uscita`).

**Perché disabilitata e non nascosta, e non lasciata accesa.** È la regola di
[linee-guida-sql §12](/linee-guida-sql) — *permesso ⇒ nascondi, **stato** ⇒
disabilita col motivo*: avere un accredito è uno **stato che cambia**, si disfa
l'accredito e l'annullo torna possibile. Nasconderla non direbbe perché;
lasciarla accesa manderebbe l'operatore a prendersi un 409 in faccia.

⭐ **Il pulsante e il verbo leggono la stessa check.** Fino al 2026-12-12 la capability aveva
una copia dell'`EXISTS` del verbo, e il verbo rifiutava anche il reso ri-spedito e lo storno di
una merce già ripartita, col pulsante acceso. I pgTAP `test-annulla-reso-gate-accredito-v1` e
`test-check-reso-annullabile-v1` verificano il pulsante e il verbo nello stesso file.

⭐ **Niente flag di testata `ha_accrediti`**, che era la richiesta iniziale del
BE: la terna `enabled`/`reason`/`reason_key` esiste **per azione** ed è già letta
dal frontend, mentre un flag di documento spegnerebbe anche le transizioni che
non c'entrano.

⚠️ **La check gira con i permessi di chi chiama**, come la capability. Le righe del reso, i
ponti di ri-spedizioni e accrediti e i movimenti hanno la sicurezza di riga dell'azienda, la
stessa del reso: chi legge il reso legge anche ciò che la check guarda. Se un domani una di queste
tabelle avesse un perimetro più stretto del reso, chi non la vede leggerebbe «nessun motivo» e si
troverebbe il bottone acceso: lì servirebbe una lettura da proprietario, non un `COALESCE`.

**Precedenza fra motivi**: lo **specifico** batte il generico — i motivi dell'annullo, poi
`requires_righe`, poi la merce (la «Conferma»). Fra i motivi dell'annullo l'ordine lo dichiara la
check: ri-spedito, accreditato, merce. Oggi non si incontrano (le
transizioni `annulla` non dichiarano `requires_righe`, un reso con accrediti ha
per forza righe, e la check della merce con zero righe non parla), ma un ordine
non scritto è un ordine che il prossimo cambia senza accorgersene. Per questo la
precedenza è scritta **una volta**, nelle condizioni calcolate per ogni
transizione, e la leggono tutti e quattro i campi: `enabled`, `reason`,
`reason_key` e `reasons`.

### La «Conferma» porta i motivi interi (14-10-2026)

Quando a spegnere la «Conferma» è la merce (magazzino mancante, rientri
incompleti, rientro oltre l'uscito…), l'azione porta anche **`reasons`**:
l'elenco dei motivi di
[`script.fn_check_reso_merce`](/dbzero/script/funzioni/fn_check_reso_merce), ciascuno
coi suoi **`valori`**. È la stessa forma della «Emetti» della bolla, e il frontend
la legge già per tutti i documenti: con i valori il tooltip dice «Riga 2 del
reso: indicati 0 pezzi su 4» invece di mostrare i segnaposti `{0}`, `{1}`, `{2}`.
Il primo motivo (`reason`, `reason_key`) si ricava dallo stesso elenco, così le
due letture non possono separarsi. La chiave `reasons` c'è sempre e vale `null`
quando a spegnere l'azione non è la merce. Brief
`brief-db-reso-motivi-conferma-con-valori`.

### Mirror RIDOTTO del DDT

Rispetto a `fn_available_actions_ddt` **omette** `push_commessa` (nessun push reso in questa slice) e
il blocco `pdf` (i resi sono fuori dal motore stampa). Copia solo matrice→azioni + capability di
editing.

## Rev 2026-10-10 — la testata letta dal montaggio

`non_editable_fields` e `can_edit_testata` non sono più scritti nella funzione: li legge dal
montaggio del lock di testata
[`script.fn_doc_testata_in_stato`](/dbzero/script/funzioni/fn_doc_testata_in_stato). Restano
nella capability solo le colonne «sempre» (valide anche in bozza); dopo vengono quelle che il
lock blocca nello stato. Fuori bozza `can_edit_testata` è vero negli stati in cui una colonna
resta aperta (le note di un documento vivo, i dati di trasporto della bolla), falso a documento
chiuso. Brief `brief-db-testata-dopo-emissione`, fase 2.

## Rev 2026-12-06 — le regole condizionali del documento

La capability passa a [`script.fn_doc_testata_in_stato`](/dbzero/script/funzioni/fn_doc_testata_in_stato)
l'id del documento. Il lucchetto di colonna lo legge
[`dbops.fn_lucchetto_colonne`](/dbzero/dbops/funzioni/fn_lucchetto_colonne), la stessa sede del form:
oltre alle colonne ferme sempre, entrano in `non_editable_fields` quelle di una regola condizionale di
`dbops.lock_columns_conditional` che vale per **questo** documento. Brief
`brief-db-immutabilita-parla-per-prima` §10.12.
