## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_righe_dettaglio`

> **Ultimo aggiornamento**: 9 dicembre 2026
>
> 👀 **Vedi anche**
>
Approfondimento tabelle:
>
[vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe)
> [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva)
> [catalogo.articoli](/dbzero/catalogo/tabelle/articoli)
> [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura)
> [config.iva](/dbzero/config/tabelle/iva)
>
Approfondimento funzioni:
> [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo)
> [vendite.fn_ricalcola_totali_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_totali_preventivo)

---
### 🎯 Scopo Principale
(latest review 02-05-2026)

`vendite.vw_preventivi_righe_dettaglio` arricchisce le righe preventivo con i
dati denormalizzati di articolo, unita' di misura operativa e aliquota IVA.
Include **importi calcolati** per evitare duplicazione della logica di display
nel backend/frontend.

> **Nota:** la vista NON e' la fonte autoritativa per i totali del preventivo.
> Per imponibile/IVA aggregati per aliquota usare la tabella
> [`vendite.preventivi_riepiloghi_iva`](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva)
> (single source of truth, mantenuta da trigger AFTER su `preventivi_righe`).

---

### JOIN principali

| Tabella | Dati esposti |
|---------|-------------|
| `catalogo.articoli` | codice, descrizione articolo |
| `catalogo.unita_misura` | codice UoM operativa |
| `config.iva` | codice IVA, descrizione IVA, aliquota_iva |

---

### 📑 Campi calcolati

| Campo | Formula | Uso previsto |
|-------|---------|--------------|
| `importo_riga` | `ROUND(quantita * prezzo_unitario * (1 - sconto/100), 2)` | **Display** della singola riga (UI tabella, stampe). Mai per somme aggregate. |
| `imponibile_riga_full` | `quantita * prezzo_unitario * (1 - sconto/100)` (no ROUND) | **Aggregazioni applicative** (vedi nota sotto). |

> **`importo_iva_riga` e' stato rimosso il 02-05-2026**: l'IVA per riga e'
> concettualmente errata. Il calcolo IVA va sempre fatto sull'aggregato per
> aliquota (regola fiscale: DPR 633/72 art. 21 + DM 24/12/93). Per consultare
> l'IVA del documento usare `vendite.preventivi_riepiloghi_iva`.

---

### ⚠️ Nota per somme aggregate (BE/FE)

Chi vuole sommare le righe lato applicativo (Python service o frontend)
**DEVE** usare `imponibile_riga_full` e applicare `ROUND(SUM, 2)` sull'aggregato:

```sql
-- ✅ CORRETTO: arrotonda la somma full-precision
SELECT ROUND(SUM(imponibile_riga_full), 2) AS imponibile_totale
  FROM vendite.vw_preventivi_righe_dettaglio
 WHERE preventivo_id = 42 AND attivo IS TRUE;

-- ❌ ERRATO: somma valori gia' arrotondati per riga (riproduce il bug
--           fiscale originale, scarti di centesimi su molte righe)
SELECT SUM(importo_riga) AS imponibile_totale
  FROM vendite.vw_preventivi_righe_dettaglio
 WHERE preventivo_id = 42 AND attivo IS TRUE;
```

Per i totali del documento (imponibile/IVA per aliquota) la via canonica e'
**sempre** leggere `vendite.preventivi_riepiloghi_iva` (mantenuta dal DB,
calcolo gia' fiscalmente corretto), evitando ogni aggregazione applicativa.

`importo_riga` resta utile solo per **mostrare** la riga in UI/stampa (il
suo ROUND riflette quello che l'utente vedra' nella stampa cartacea della
singola riga); non e' mai un input di aggregazione.

---

### Note operative

* Include sia righe **attive** che **inattive** (campo `attivo`): le inattive
  servono per consultare lo storico revisioni.
* Ordinamento del documento: `sezione_documento, riga_nr` — gli oneri dopo gli articoli (sotto).

---

### Esempio d'uso

```sql
-- Righe attive di un preventivo (display per riga)
SELECT articolo_codice, descrizione, quantita, prezzo_unitario,
       sconto_percentuale, importo_riga, iva_codice, iva_descrizione,
       iva_aliquota
  FROM vendite.vw_preventivi_righe_dettaglio
 WHERE preventivo_id = 42
   AND attivo IS TRUE
 ORDER BY sezione_documento, riga_nr;

-- Imponibile totale calcolato lato applicativo (full precision + ROUND)
SELECT ROUND(SUM(imponibile_riga_full), 2) AS imponibile_totale
  FROM vendite.vw_preventivi_righe_dettaglio
 WHERE preventivo_id = 42 AND attivo IS TRUE;

-- Riepilogo IVA per aliquota (preferito: gia' calcolato in DB)
SELECT iva_codice, iva_aliquota, imponibile, imposta
  FROM vendite.vw_preventivi_riepilogo_iva_dettaglio
 WHERE preventivo_id = 42
 ORDER BY iva_aliquota;
```

---

<!-- rev-2026-09-28-liste-righe -->
### 🔄 rev 2026-09-28 — brief-db-liste-righe-documento

**Diventa la sorgente delle righe del preventivo** (`20260928-17`, D-8.6): la lista configurabile `vendite.preventivo_righe` e il repository la leggono. In coda `data_consegna_richiesta_cliente`, `stato_approvazione_prezzo`, `pratica_approvazione_prezzo_id`, `is_composito_caso_a` (prima solo nella query Python). Tolto l'`ORDER BY` dal corpo: l'ordine lo chiede chi legge. L'imponibile di riga della riga non è più scritto qui: viene da [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga), la sede unica della formula (`20260928-17`). Stesso valore — provato su una griglia di 252 casi e sui dati di dev — ma una regola sola: prezzo o quantità assenti danno **nessun valore**, mai zero; sconto assente è nessuno sconto; l'arrotondamento resta a chi consuma. Gemelle: [vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio), [vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio).

---

### La sezione e le frecce (2026-12-09)

In coda cinque colonne:

| Colonna | Che cosa |
| --- | --- |
| `sezione_documento` | 1 articoli, 2 oneri, da [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento): la riga è un onere quando il suo articolo è un articolo-onere. Un servizio o un canone che non è un onere resta con gli articoli. È la prima chiave dell'ordine del documento, come su ordine, bolla e fattura |
| `sale_blocco_reason`, `sale_blocco_reason_key` | perché la freccia «su» è spenta: `GIA_IN_CIMA`, la riga è la prima della sua sezione. `NULL` = accesa |
| `scende_blocco_reason`, `scende_blocco_reason_key` | perché la freccia «giù» è spenta: `GIA_IN_FONDO`, la riga è l'ultima della sua sezione. `NULL` = accesa |

I motivi vengono da [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile),
la stessa check che il verbo [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia)
chiama e solleva: la freccia spenta e l'errore non possono dire cose diverse. Le due azioni sono iscritte nel
registro [config.azioni_riga](/dbzero/config/tabelle/azioni_riga). La vicina si cerca fra tutte le righe, attive o
no, e i buchi della numerazione non contano. Il «solo in bozza» non è un motivo di queste colonne: lo dice la
capability del documento.

---

{% include-markdown "signature-core.md" %}
