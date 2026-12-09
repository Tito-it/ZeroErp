## 📘 Documentazione Concettuale – Vista `vendite.vw_ordini_righe_dettaglio`

> **Ultimo aggiornamento**: 9 dicembre 2026

> 👀 **Vedi anche**
>
> • [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) · [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — le sorgenti
> • [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'importo di riga
> • Gemelle: [vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) · [vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) · [vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio)
>
> **Verifica:** `db/pgtap/vendite/test-vw-righe-dettaglio-sorgente-lista-v1.sql`

---

### 🎯 Scopo Principale

(vista nata il 2026-09-28, `20260928-18`; ultima revisione 2026-11-03, `20261103-65`)

**Le righe di un ordine**, con articolo, unità di misura, IVA, importo, evaso e
residuo: la sorgente della lista configurabile `vendite.ordine_righe` e del
repository del backend.

---

### ⭐ Perché esiste

Fino al 2026-09-28 le righe d'ordine esistevano solo come due query Python
(`ordini_repository.list_righe` e `get_riga`), con proiezioni già diverse fra
loro e due regole di dominio che al database non stavano da nessuna parte:
l'importo di riga e il calcolo di evaso e residuo. Decisione di Tid (D-8.6 del
brief-db-liste-righe-documento): per le righe di un documento la sede è una
vista, e il repository la legge.

---

### Colonne da sapere

| Colonna | Cosa |
| --- | --- |
| `importo_riga` | `round(script.fn_imponibile_riga(…), 2)`: per mostrare |
| `imponibile_riga_full` | lo stesso a precisione piena: per chi aggrega |
| `qta_evasa_operativa` | somma dei fulfillment (UoM base) ÷ `factor_to_base`, 6 decimali |
| `qta_residua_operativa` | ordinato − evaso, **mai negativo**, in UoM operativa |
| `data_consegna_richiesta_cliente` / `data_consegna_confermata` | la richiesta è del cliente, la confermata è la nostra promessa (si decide alla conferma: può essere vuota in bozza) |
| `e_onere` | la riga è un **onere** (addebito, non merce): `NOT script.fn_natura_e_merce` sulla natura congelata della riga. Lo legge il BE per la stampa (oneri **dopo** gli articoli) e la maschera; la regola non si ricostruisce fuori dal DB (dal 2026-11-03) |
| `causale_onere_id` | la causale dell'onere, letta dall'articolo; `NULL` sulla merce (dal 2026-11-03) |
| `is_composito_caso_a` | la riga ha componenti attivi: il FE mostra la freccia di espansione |
| `data_consegna_confermata_blocco` | perché la data confermata della riga **non** si cambia ora: `RIGA_ONERE` (la riga è un onere), `COLONNA_FERMA` (la data è nel lock vivo della tabella, ferma su ogni riga), `RIGA_FERMA` (una regola condizionale ferma la data su questa riga), `STATO_NON_AMMETTE` (lo stato dell'ordine) o `RIGA_SPEDITA` (la riga è già partita con un DDT, anche in parte). `NULL` = si cambia. Dalla stessa check del guard, `script.fn_check_ordine_riga_data_consegna_confermata` (dal 2026-10-11, `20261012-07`) |

⚠️ Un `factor_to_base` a zero dà evaso e residuo **NULL**, non una divisione per
zero. Sulla **riga-onere** evaso e residuo sono **NULL**: l'onere non si evade
(brief-db-addebito-trasporto-ordine §8.1). `e_onere` e `causale_onere_id` sono in
coda: `CREATE OR REPLACE VIEW` non sposta le colonne che ci sono.

---

### Regole

- **Tutte le righe**, anche le non attive: il filtro lo mette chi legge.
- **Nessun `ORDER BY`**: l'ordine lo chiede chi legge (per il documento,
  `riga_nr`).
- `security_invoker`: `ordini_righe` e i fulfillment sono in RLS.

---

### Sezione del documento (rev 2026-11-03)

Dal `20261103-51`, in coda `sezione_documento` (1 articoli, 2 oneri). L'ordine del
documento è `sezione_documento, riga_nr`: gli oneri dopo gli articoli, a video e in stampa, come
sulla fattura (`vw_fattura_righe_lista`).

### La sezione e le frecce (2026-12-09)

`sezione_documento` viene da [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento),
la sede unica della regola per preventivo, ordine, bolla e fattura: la riga è un onere quando il suo
articolo è un articolo-onere. Prima la vista la ricavava da `e_onere`, cioè dalla natura «non merce», che
manda fra gli oneri anche un servizio che onere non è. `e_onere` resta com'era.

In coda quattro colonne:

| Colonna | Che cosa |
| --- | --- |
| `sale_blocco_reason`, `sale_blocco_reason_key` | perché la freccia «su» è spenta: `GIA_IN_CIMA`, la riga è la prima della sua sezione. `NULL` = accesa |
| `scende_blocco_reason`, `scende_blocco_reason_key` | perché la freccia «giù» è spenta: `GIA_IN_FONDO`, la riga è l'ultima della sua sezione. `NULL` = accesa |

I motivi vengono da [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile),
la stessa check che il verbo [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia)
chiama e solleva: la freccia spenta e l'errore non possono dire cose diverse. Le due azioni sono iscritte nel
registro [config.azioni_riga](/dbzero/config/tabelle/azioni_riga). La vicina si cerca fra tutte le righe, attive o
no, e i buchi della numerazione non contano. Il «solo in bozza» non è un motivo di queste colonne: lo dice la
capability del documento.


### L'onere è già passato in una bolla? (rev 2026-11-03)

Dal `20261103-65`, in coda `onere_in_bolla`. Sulla **riga-onere** dice se l'onere è già partito
con una bolla; sulla merce è **NULL**. Il nome non dice «evaso» perché l'onere non si evade:
passa intero, una volta sola, nella prima bolla, e il suo legame con la riga di bolla è il suo «già
passato».

La regola è quella della copia (`vendite.fn_genera_ddt_da_ordine`): la riga che non ha più residuo
non entra nella bolla. Così il dialog «Genera DDT» e la copia non possono dirsi cose diverse.
Se la riga di bolla si ritira, il legame se ne va con lei (`vendite.fn_ddt_riga_ritira_legami`) e
l'onere torna da passare.

Il dialog «Genera DDT» la usa per mostrare la nota «l'onere passa intero nella prima bolla» solo
sugli oneri ancora da passare. Verifica: `db/pgtap/vendite/test-ordine-onere-in-bolla-v1.sql`.

---

{% include-markdown "signature-core.md" %}
