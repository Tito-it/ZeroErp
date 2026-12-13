## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_documento_interno_guard_transizione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari](/dbzero/magazzino/tabelle/inventari) — dove è montato
> * [magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) — dove è montato
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — dove è montato
>
> Approfondimento funzioni:
>
> * [magazzino.fn_documento_interno_transizioni](/dbzero/magazzino/funzioni/fn_documento_interno_transizioni) — la matrice che legge
> * [magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada) — la metà di stato e di strada (cestino e porta `POSTED`), che parla prima
> * [magazzino.trgfn_documento_interno_righe_guard_testata](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_testata) — il gemello sulle righe
> * [magazzino.fn_posta_inventario](/dbzero/magazzino/funzioni/fn_posta_inventario) — chi apre la porta per l'inventario
> * [magazzino.fn_posta_rettifica](/dbzero/magazzino/funzioni/fn_posta_rettifica) — chi apre la porta per la rettifica
> * [magazzino.fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — chi apre la porta per il trasferimento
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — «chi scrive è un verbo»
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.2, il predicato della capability è quello del guard

---

### 🎯 Scopo Principale

**Fa rispettare la matrice degli stati** dei documenti interni di magazzino — inventari,
rettifiche e trasferimenti. Una funzione sola per le tre famiglie: ogni tabella le passa il
nome della propria colonna di stato. È montata prima dell'aggiornamento della colonna di stato,
con i trigger `trg_inventari_a10_guard_transizione_upd`,
`trg_rettifiche_a10_guard_transizione_upd` e `trg_trasferimenti_a10_guard_transizione_upd`.

Il cestino e la porta `POSTED` non stanno più qui: li tiene la metà di stato e di strada,
[magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada).

---

### ⭐ Chi parla prima

I trigger della stessa tabella girano in ordine di nome, e la fase nel nome decide chi parla
per primo:

| Fase | Trigger | Cosa dice |
| --- | --- | --- |
| a05 | `trg_<tabella>_a05_guard_stato_strada_upd_dlt` | il cestino (si elimina solo una bozza) e la porta `POSTED` (solo dall'operazione, dentro un verbo) |
| a10 | `trg_<tabella>_a10_guard_transizione_upd` | questa funzione: la matrice |

Le regole di stato e di strada parlano prima della chiave inesistente e della matrice. La
conseguenza è voluta: chi scrive `POSTED` fuori dall'operazione riceve
`E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` **da qualunque stato di partenza**, anche da uno da
cui la matrice non ammetterebbe la transizione. La matrice parla solo dopo, quando la strada è
quella giusta.

---

### ⭐ La matrice non sta qui: la legge

Il guard non contiene la matrice: la legge da
[magazzino.fn_documento_interno_transizioni](/dbzero/magazzino/funzioni/fn_documento_interno_transizioni),
la stessa sede da cui la capability del drawer disegna i pulsanti. I lettori sono **due**:
una matrice scritta nel corpo del guard avrebbe costretto il frontend a scriverne una seconda
copia (linee-guida-sql §12.2 punto 1). Il cestino e la porta `POSTED` non sono regole della
matrice: le dice la metà a05.

In sintesi la matrice dice: una bozza (`DRAFT`) si conferma o si annulla; un documento
confermato (`CONFIRM`) si registra (solo dall'operazione) o torna in bozza, e per annullarlo
si riapre prima; `POSTED` e `CANCEL` sono terminali. Riscrivere lo stesso stato non è una transizione.

Il ritorno in bozza esiste perché il piano dell'inventario si legge in `CONFIRM` e le righe si
correggono in `DRAFT`: senza, l'unica uscita da una riga sbagliata sarebbe annullare e rifare.

---

### Il cestino e la porta `POSTED`

Non sono regole della matrice: li descrive la pagina della metà a05,
[magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada).
Si elimina solo una bozza; `POSTED` lo scrive solo l'operazione, dentro un verbo.

---

### ⭐ Matrice in una funzione, non in una tabella

Gli stati sono un vincolo `CHECK` a valori chiusi, senza attributi. Se un giorno serviranno
stati configurabili, cambierà dove sta la matrice, non chi la fa rispettare.

---

### Codici errore

* `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` — transizione fuori matrice; la frase nomina i due
  stati. È l'unico codice di questa funzione.

Della metà a05 (`magazzino.trgfn_documento_interno_guard_stato_strada`), che parla prima:

* `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` — `POSTED` senza l'impostazione
  dell'operazione, o fuori da un verbo, da qualunque stato di partenza.
* `E_MAG_DOCUMENTO_NON_ELIMINABILE` — cancellazione di un documento che non è in bozza.

---

### Test

* `db/pgtap/magazzino/test-documenti-interni-guard-v1.sql` — il test 5: `DRAFT -> POSTED`
  riceve la porta, perché la strada (a05) parla prima della matrice.
* `db/pgtap/magazzino/test-capability-documenti-interni-v1.sql` — il test 3: la matrice
  coincide col guard sulle nove transizioni che non vanno a `POSTED`; il test 3b: verso
  `POSTED`, da tutti e tre gli stati, parla la porta prima della matrice.

---

### Note di migrazione

* 2026-12-08 — la funzione si divide in due: il cestino e la porta `POSTED` passano a
  `magazzino.trgfn_documento_interno_guard_stato_strada` (a05), qui resta la sola matrice (a10),
  con un argomento e i trigger rinominati `trg_<tabella>_a10_guard_transizione_upd`, montati sul
  solo aggiornamento della colonna di stato. Verso `POSTED` parla prima la porta, poi la matrice.
* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§3 D-L2-h, §6-ter C3, C13), con
  la matrice scritta nel corpo.
* 2026-09-22 — `brief-db-magazzino-lotto-2-bis-be-fe` (R-1): la matrice esce dal corpo e passa
  a `fn_documento_interno_transizioni`. Comportamento, codici e frasi invariati.
* 2026-09-25 — `brief-db-magazzino-verbi-con-permesso` (D-V1): la porta `POSTED` chiede anche
  che a scrivere sia il proprietario. Prima bastava l'impostazione di registrazione.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
