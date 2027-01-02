## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_lotto_da_draft`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) · [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il lotto e le sue fatture
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) · [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) · [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — le fatture che si cancellano
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) · [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture) — log e note della fattura
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività che tornano libere
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — gli esiti, che diventano `ESCLUSO`
>
> Approfondimento funzioni:
>
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — il permesso del passaggio verso l'annullo
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — che cosa ferma l'annullo
> * [vendite.fn_cleanup_fatture_conservando](/dbzero/vendite/funzioni/fn_cleanup_fatture_conservando) — la pulizia, riservata
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) · [vendite.fn_lotto_sgancia_fatture](/dbzero/vendite/funzioni/fn_lotto_sgancia_fatture) — le fatture che escono dal lotto invece di sparire
> * [vendite.fn_cambia_stato_lotto](/dbzero/vendite/funzioni/fn_cambia_stato_lotto) — il verbo che scrive lo stato del lotto, dopo la pulizia
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — la sorella, che lascia il lotto vivo
> * [vendite.fn_select_attivita_fatturabili](/dbzero/vendite/funzioni/fn_select_attivita_fatturabili) — chi aveva bloccato le attività
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'uscita di un documento solo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le vie d'uscita da un lotto, e chi le può prendere

---

### 🎯 Scopo Principale

Annulla un lotto in stato **DRAFT**: elimina i documenti generati dalla bozza, libera le attività fatturabili e **chiude** il lotto
portandolo ad **ANNULLATA**.

⭐ **Un lotto annullato è vuoto** (decisione di Tid). Tutto ciò che il giro aveva in corso viene risolto o riportato allo
stato di prima: le fatture cancellate, le attività liberate, le corse dei task chiuse, e ogni documento **esce dal giro**. Da
lì nessun controllo ha bisogno di escludere un lotto annullato: non c'è più niente da segnalare.

⚠️ **Da non confondere con la sorella.** `vendite.fn_riporta_lotto_a_draft` fa la stessa pulizia ma **lascia il lotto vivo** e lo
rimette in bozza perché riparta. Questa lo **chiude**: il lotto non lavorerà più.

---

### Chi la chiama, con quale permesso e su quale lotto

È il verbo dell'endpoint «annulla lotto». Gira come proprietario (`SECURITY DEFINER`), fuori dalla row security, quindi
perimetro e permesso li controlla lei, all'ingresso e in quest'ordine:

1. **il perimetro**, sul lotto **e** su tutte le sue fatture, con una lettura sola: devono essere di un'azienda di chi agisce. Il
   controllo è doppio perché il modello non lega la fattura all'azienda del lotto. Fuori dal perimetro il lotto «non c'è»
   (`E_LOTTO_NON_TROVATO`, la stessa risposta di un lotto inesistente), anche se fuori è una fattura sola, e prima di dire
   qualunque cosa sul suo stato;
2. **il permesso** del passaggio verso lo stato d'annullo (`vendite.fn_guard_passaggio_lotto`). Viene dopo la lettura del lotto
   perché dipende dal suo stato. La riga `DRAFT → ANNULLATA` non dichiara un'azione, quindi conta il livello `TUTTO`
   sull'area `vendite`, lo stesso controllo dell'endpoint. Sotto il livello: `E_PERMESSO_NEGATO`.

Il permesso arriva **prima** della pulizia: un rifiuto non lascia lavoro fatto e poi annullato.

**Le porte.** Il verbo spegne all'ingresso la GUC del reset del lotto e quella delle righe contabili del fondo. La porta del
reset la riapre solo la pulizia, mentre lavora, e la richiude prima di uscire. Lo stato d'annullo che il verbo scrive dopo, con
`vendite.fn_cambia_stato_lotto`, lo giudica il guard di transizione del lotto.

---

### Quando si può annullare

Le condizioni stanno in `script.fn_check_lotto_annullabile`, la stessa regola che accende o spegne il pulsante.

* Il lotto dev'essere in **DRAFT**, su tutte e due le corsie: un giro giornaliero interrotto deve poter tornare indietro come
  uno massivo. Da `EMESSA` la strada è «riporta in lavorazione».
* Le fatture del lotto devono essere **pre-fiscali**, `DRAFT` o `EMESSA`, e senza numero. Restringerlo alle sole `DRAFT`
  renderebbe non annullabile un lotto tornato in bozza con dentro una fattura marcata critica, che resta `EMESSA`.
* Nessuna fattura deve avere un legame che la pulizia non toglie.

---

### Che cosa succede alle fatture e alle attività

La pulizia è tutta di `vendite.fn_cleanup_fatture_conservando`: cancella note di testata e di riga, riepiloghi IVA, righe, log,
legame col lotto e testate, e libera le attività fatturabili. Le passa il marchio del giro, perché libera anche le attività
agganciate al lotto che non sono mai diventate una riga.

I log **del lotto** (`fatturazione_lotti_log`) non si eliminano.

---

### ⭐ La fattura recuperata e già stampata esce dal lotto

Dopo un recupero dei numeri la fattura tiene i PDF già stampati, segnati come superati: sono la traccia di un documento
che può essere già uscito. Cancellarla li porterebbe via, e il database lo rifiuta.

L'annullo quindi non la cancella. Quali sono lo dice `vendite.fn_fatture_da_conservare`; la pulizia svuota tutto il lotto e
cancella le altre; poi `vendite.fn_lotto_sgancia_fatture` toglie quelle dal lotto, con l'evento `LOTTO_TESTATE_SGANCIATE` nel
giornale.

La fattura uscita resta una bozza vuota, senza numero e senza importi, coi suoi PDF. Il lotto annullato è vuoto.

---

### ⭐ Ogni documento esce dal giro

Ogni esito di `vendite.fatturazione_lotti_esiti` non ancora `ESCLUSO` diventa `ESCLUSO`, col motivo «Annullo del lotto» e il
codice. Chi e quando li scrive il database. Vale per **tutti** gli esiti, anche quelli andati bene: senza più fatture, un
documento «completato» direbbe il falso. Chi era già uscito tiene il suo motivo e il suo timbro.

Il giornale del lotto riceve una riga informativa (`ANNULLO_LOTTO`) col numero di documenti usciti, se ce ne sono.

⚠️ La sorella `vendite.fn_riporta_lotto_a_draft` **non** lo fa, ed è giusto: il suo lotto resta vivo, e il giro successivo
riscrive gli esiti da sé.

---

### Le corse dei task si chiudono con un esito

Tutte le corse attive, di tutti gli step, passano ad `ANNULLATO`: senza, un lotto annullato resterebbe fra gli errori vivi del
cruscotto. ⛔ Non si spengono con `attivo`: quel flag dice «questo è il tentativo valido», e caricarlo anche di «il lotto non
lavora più» vorrebbe dire due domande su un flag solo.

---

### ⛔ `stato_lotto` non si tocca

Il lotto passa ad `ANNULLATA` e lo stato operativo a `CHIUSO`. Lo stato della corsa resta com'era: racconta com'è andata
l'elaborazione, e che il lotto sia chiuso lo dicono già le altre due colonne. Scriverci `COMPLETATO` direbbe «la corsa è finita
bene» di un giro fallito o interrotto.

---

### I contatori

`deleted_fatture` conta le sole fatture cancellate, non quelle uscite dal lotto. Il numero di documenti usciti dal giro **non** è
fra i contatori: il backend legge il risultato per posizione, e una colonna in più sarebbe un cambio di contratto. Lo dice la
riga `ANNULLO_LOTTO` del giornale.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste, oppure il lotto o una sua fattura sono fuori dal perimetro di chi agisce.
* `E_PERMESSO_NEGATO` — manca il livello `TUTTO` sull'area `vendite`.
* `E_LOTTO_NON_ANNULLABILE` e gli altri motivi di `script.fn_check_lotto_annullabile`: esce il primo, con l'elenco completo
  e il lotto nel contesto.
* `E_CONFIG_MANCANTE` — il vocabolario non ha uno stato d'annullo.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: il verbo è `SECURITY DEFINER`; con
  l'area a `LETTURA` risponde `E_PERMESSO_NEGATO`; il lotto di un'altra azienda risponde `E_LOTTO_NON_TROVATO` e resta
  com'era; col permesso l'annullo riesce anche con la GUC accesa davanti, e dopo il verbo la GUC è vuota.
* `db/pgtap/vendite/test-annulla-lotto-non-riscrive-stato-v1.sql`,
  `db/pgtap/vendite/test-annulla-lotto-task-runs-v1.sql`, `db/pgtap/vendite/test-annulla-lotto-vuoto-v1.sql`,
  `db/pgtap/vendite/test-annullamento-chiude-la-vita-v1.sql` — che cosa fa l'annullo.
* `db/pgtap/vendite/test-annulla-lotto-dopo-recupero-v1.sql` — il lotto misto dopo un recupero: la fattura stampata esce
  vuota coi suoi PDF, le altre si cancellano; una stampa valida o un consumo di plafond fermano l'annullo.

---

### Note di migrazione

* 2026-08-02 — vale anche per la corsia giornaliera, e per le fatture `EMESSA` oltre che `DRAFT`.
* 2026-09-04 — chiude le corse dei task.
* 2026-09-07 — smette di scrivere `COMPLETATO` su `stato_lotto`.
* 2026-09-23 — fa uscire dal giro ogni documento (deciso da Tid).
* 2026-11-25 — `SECURITY DEFINER`: il perimetro su lotto e fatture all'ingresso, il permesso del passaggio prima della
  pulizia e con la ricaduta sull'area, le porte spente all'ingresso.
* 2026-12-25 — la fattura recuperata con soli PDF superati esce dal lotto invece di fermare l'annullo (deciso da Tid).

---

{% include-markdown "signature-core.md" %}
