## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_push_diagnosi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, con lo stato, la causale e il cliente
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe giudicate
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_ddt_da_pushare](/dbzero/vendite/funzioni/fn_list_ddt_da_pushare) — le righe da mandare in commessa, che deriva da qui
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — il pulsante dell'invio e il suo motivo
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — quanta merce resta da fatturare
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — se la riga è già in commessa o già fatturata
> * [vendite.fn_ddt_trigger_ordine_testata](/dbzero/vendite/funzioni/fn_ddt_trigger_ordine_testata) — quando fattura l'ordine dietro la bolla
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'invio a commessa visto dall'operatore

---

### 🎯 Scopo Principale

Dice, per ogni riga attiva di bolla, perché non può andare in commessa: nessun motivo se ci può andare, altrimenti quello che conta di più.
Con la risposta dà quanto mandarne.

Vale per una bolla sola o per tutte.

---

### ⛔ La fonte unica dell'eleggibilità

L'elenco che alimenta l'invio a commessa non ripete le regole: prende da qui le righe senza motivo. Il pulsante sulla bolla legge la stessa
risposta. Le righe che partono e quelle dichiarate pronte sono quindi le stesse per costruzione.

Una regola nuova si aggiunge qui, al suo posto nella precedenza. Altrove non c'è un posto dove metterla.

La funzione **spiega** l'esclusione, non la fa sparire: una riga che non può andare esce lo stesso, col suo motivo.

---

### I motivi, in ordine di precedenza

Se una riga ne ha più d'uno, vince il più alto in tabella. Per la bolla intera, chi legge prende il più alto fra quelli delle righe.

| Ordine | Motivo | Significa |
| --- | --- | --- |
| 1 | `DDT_ANNULLATO`, `DDT_RESO` | la bolla è annullata, o la merce è tornata tutta |
| 2 | `DDT_SOLO_TRASPORTO` | la causale non è fatturabile, o manca |
| 3 | `DDT_SENZA_BA` | la testata non ha il cliente, oppure chi legge non lo vede |
| 4 | `DDT_ROUTED` | la riga è già in commessa, o già fatturata |
| 5 | `DDT_MERCE_IN_VIAGGIO` | la bolla non è ancora allo stato in cui l'ordine fattura; senza ordine, non è ancora spedita |
| 6 | `DDT_FATTURA_DA_ORDINE` | l'ordine dietro fattura alla conferma: la bolla non fattura mai |
| 7 | `DDT_RICONSEGNA` | è una riconsegna: la merce è già contata sulla bolla d'origine |
| 8 | `DDT_NON_FATTURABILE` | la partita non si fattura |
| 9 | `DDT_NON_MISURABILE` | è un kit di cui non si ricostruisce la quantità |
| 10 | `DDT_SENZA_PARTITA` | la merce non è ancora partita |
| 11 | `DDT_CONTATORE` | non resta niente da fatturare: la quantità è già coperta |

I primi tre valgono per tutta la bolla, gli altri per la riga. I motivi della partita stanno **prima** del contatore perché una partita senza conto dà
quantità zero: il contatore scatterebbe per primo e coprirebbe la ragione vera.

---

### ⭐ Il cliente è quello della testata

Il cliente della riga è uno, quello scritto sulla bolla. Non si va a cercarlo sull'ordine: la bolla nata da un ordine lo ha già preso da lì quando è
nata. Un cliente che chi legge non vede vale come mancante.

---

### Quanto mandarne

La quantità è la più piccola fra quella della riga e ciò che la partita ha ancora da fatturare, e non scende sotto zero. Si calcola qui una volta: il
contatore la giudica, e l'elenco per la commessa la usa così com'è.

Con la risposta escono anche il cliente, la riga d'ordine da cui viene il prezzo (la prima, se ne evade più d'una) e lo stato della riga verso la
commessa: libera, già assegnata, già emessa.

---

### La riga-onere

Un onere (trasporto, spese) non è merce: non ha una partita. I motivi dal 7 all'11 non lo guardano, e la quantità è quella della riga. Che non vada due
volte lo garantisce il motivo 4.

Un onere scritto a mano non ha il legame con l'ordine, quindi il momento della fatturazione si legge dall'ordine dietro la **testata**: su una bolla di un
ordine che fattura alla conferma, quell'onere non andrebbe mai in commessa, e il motivo lo dice. Lo stesso controllo lo fa l'emissione, con la stessa funzione.

---

### ⚠️ La forma della lettura

La bolla chiesta e «tutte» sono due rami separati, per non leggere la tabella intera quando se ne chiede una. La partita si chiede per quella bolla, non
per tutte. Il corpo è registrato nel catalogo con le sue dipendenze, così una rinomina a monte è rifiutata invece di lasciare la funzione rotta. Gira con i
permessi di chi legge.

---

### Test

* `db/pgtap/script/test-fn-available-actions-ddt-reason-catch-all-v1.sql` — la stessa risposta da diagnosi, elenco e pulsante, le precedenze, il perimetro.
* `db/pgtap/vendite/test-fn-list-ddt-da-pushare-contatore-v1.sql` — la quantità e il contatore.
* `db/pgtap/vendite/test-fn-ddt-trigger-ordine-testata-v1.sql` — l'ordine dietro la testata.

---

### Note di migrazione

* 2026-07-19 — nasce per dire la ragione vera: prima ogni bolla non inviabile riceveva «dev'essere spedita o consegnata»
  (brief-db-ddt-reason-push-catch-all).
* 2026-09-21 — diventa la fonte unica, e l'elenco ne deriva (brief-db-partita-merce-per-documento).
* 2026-11-03 — la riga-onere ha il suo ramo (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
