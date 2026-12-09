## 📘 Documentazione Concettuale – Vista `vendite.vw_ddt_righe_dettaglio`

> **Ultimo aggiornamento**: 9 dicembre 2026

> 👀 **Vedi anche**
>
> • [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la sorgente
> • [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'importo di riga
> • Gemelle: [vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) · [vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) · [vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio)
>
> **Verifica:** `db/pgtap/vendite/test-vw-righe-dettaglio-sorgente-lista-v1.sql`

---

### 🎯 Scopo Principale

(vista nata il 2026-09-28, `20260928-19`)

**Le righe di un DDT**, con articolo, unità di misura, IVA e importo: la
sorgente della lista configurabile `vendite.ddt_righe` e del repository del
backend.

---

### ⭐ Perché esiste

Come per l'ordine: le righe del DDT esistevano solo come due query Python
(`ddt_repository.list_righe` e `get_riga`, già con proiezioni diverse), e
l'importo di riga era scritto lì. Decisione di Tid (D-8.6 del
brief-db-liste-righe-documento): la sede è una vista.

---

### ⭐ La riga senza prezzo

Il DDT è il documento dove è nata la regola **«prezzo assente → nessun
valore, non zero»** (V-2/DEC-6): una riga di solo trasporto non vale zero.
`importo_riga` e `imponibile_riga_full` sono **NULL** su quella riga, e la
regola vive in [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga),
per tutti i documenti.

---

### ⭐ La riga-onere

(rev 3-11-2026, `20261103-34`, brief `brief-db-addebito-trasporto-ordine` §7.3)

Dal 2026-11-03 la bolla puo' portare **oneri** (trasporto, spese) come righe.
Due colonne in coda:

- `e_onere` — la riga e' un onere: `NOT` [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce)
  sulla natura **congelata** della riga. La stampa mette gli oneri dopo gli
  articoli con questo dato (lo fa il backend), senza ricostruire la regola.
- `causale_onere_id` — la causale dell'onere, dall'articolo; vuota sulla merce.

`evasa` non cambia: un onere copiato dall'ordine porta il legame ed e' fermo
come ogni riga evasa; la correzione della quantita' evasa si spegne col motivo
`RIGA_ONERE` (`correggi_qta_evasa_blocco`).

---

### Regole

- **Tutte le righe**, anche le non attive: il filtro lo mette chi legge.
- **Nessun `ORDER BY`**: l'ordine del documento è `riga_nr`, lo chiede chi legge.
- Niente date di consegna: il DDT **è** la consegna.
- `security_invoker`: `ddt_righe` è in RLS.

---

{% include-markdown "signature-core.md" %}

### Sezione del documento (rev 2026-11-03)

Dal `20261103-52`, in coda `sezione_documento` (1 articoli, 2 oneri). L'ordine del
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

