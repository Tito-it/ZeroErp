## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla e il suo ciclo
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da dove esce la merce
> * [config.transizioni_stati_ddt](/dbzero/config/tabelle/transizioni_stati_ddt) — i passaggi e il permesso che chiedono
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro in cui scrive
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la merce può uscire?
> * [vendite.fn_ddt_merce_da_movimentare](/dbzero/vendite/funzioni/fn_ddt_merce_da_movimentare) — che cosa muove la bolla
> * [vendite.fn_posta_ddt](/dbzero/vendite/funzioni/fn_posta_ddt) — scrive uscite e arrivi
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — lo storno dell'annullo
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso del passaggio
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura dello stato, comune a tutti i documenti
> * [vendite.fn_annulla_ddt](/dbzero/vendite/funzioni/fn_annulla_ddt) — l'annullo di una bolla con legami
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — i passaggi visti dall'operatore
> * [Gestione magazzino](/guide/gestione-magazzino) — uscite, arrivi e storni
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il verbo di stato, uguale per tutti i documenti

---

### 🎯 Scopo Principale

Il verbo con cui una bolla cambia stato. Controlla il permesso, scrive lo stato e, se il passaggio lo vuole, muove la merce nel registro di magazzino, tutto
insieme.

Restituisce i movimenti scritti, uno per riga; nessuna riga se il passaggio non tocca il magazzino.

---

### È l'unica strada

Nessuno scrive lo stato di una bolla direttamente: la porta lo rifiuta. Anche l'annullo con la conferma dei legami passa da qui, alla fine. Così non esiste una
bolla emessa senza il suo scarico, né uno scarico senza la sua bolla.

La bolla si prende in esclusiva e nel perimetro di chi agisce. Una bolla di un'altra azienda risponde come una che non c'è.

---

### Il permesso sta sul passaggio

Si controlla prima di scrivere qualunque cosa, e lo dice la riga del passaggio:

* **emettere**, e **annullare una bolla emessa**, chiedono l'azione `emetti_ddt`;
* spedire, consegnare e annullare una bozza non chiedono un'azione loro: il permesso sul documento lo controlla il backend;
* **consegnare un trasferimento** che muove merce chiede in più `registra_magazzino`, perché scrive gli arrivi;
* il passaggio da consegnata a resa, e il ritorno, sono **di processo**: li scrivono i verbi del reso, e chiesti qui sono rifiutati.

---

### Che cosa succede al magazzino

| Passaggio | Che cosa fa |
| --- | --- |
| emissione di una bolla che muove merce | controlla che la merce possa uscire, crea i prelievi mancanti, scrive un'uscita per prelievo |
| consegna di un trasferimento | scrive un arrivo per prelievo nel magazzino d'arrivo |
| annullo | storna tutto ciò che la bolla ha a registro |
| gli altri | niente |

**I prelievi automatici.** Quando da un articolo non c'è niente da scegliere (né lotto, né seriale, né ubicazioni) il prelievo lo crea il verbo, per l'intera quantità.
Per il resto deve averlo scritto l'operatore.

**All'emissione il magazzino parla per primo.** Il motivo della merce si solleva prima di scrivere lo stato, quindi prima di prezzi e indirizzi. Il pulsante «Emetti»,
invece, lo mette per ultimo. È la stessa lista di motivi: cambia solo quale si vede per primo.

---

### ⭐ L'annullo lo decide il registro

Lo storno non chiede se la bolla **oggi** muove merce. Quella risposta dipende dalla configurazione, che dall'emissione può essere cambiata. Chiede al registro quali
movimenti ha scritto la bolla, e li storna tutti. Nessun movimento, niente da stornare. Con lo storno tornano aperti anche i
blocchi che l'uscita aveva consumato.

⛔ Se dalla configurazione manca il tipo «bolla di vendita», l'annullo si ferma (`E_CONFIG_MANCANTE`). Saltare lo storno lascerebbe una giacenza falsa.

---

### ⚠️ Che cosa oggi non copre

* **La consegna di un trasferimento guarda la configurazione di oggi, non il registro.** Gli arrivi si scrivono se la causale di trasporto è **ancora** collegata al
  trasferimento fra magazzini. Se il collegamento cambia mentre la merce è in viaggio, la consegna riesce, non scrive arrivi e non dà errori: la merce è uscita da un
  magazzino e non entra nell'altro. Nemmeno la vista di controllo `dbops.vw_ddt_trasferimenti_consegnati_senza_arrivo` lo segnala, perché si fa la stessa domanda. Una
  bolla consegnata non si annulla. (DD-2)
* **La riconsegna di un kit che si muove per componenti non scarica niente**, perché la bolla nasce senza componenti. (DD-1)

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — bolla o stato mancanti.
* `E_DDT_NOT_FOUND` — la bolla non c'è, o è fuori dal perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — il vocabolario non ha quello stato, o lo ha spento.
* `E_DOC_GIA_NELLO_STATO` — la bolla è già in quello stato.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — il passaggio è dei verbi del reso.
* `E_PERMESSO_NEGATO` — manca l'azione che il passaggio chiede.
* `E_CONFIG_MANCANTE` — all'annullo manca il tipo di sorgente della bolla.

All'emissione si aggiunge il primo motivo della merce: magazzino mancante (`E_DDT_MAGAZZINO_OBBLIGATORIO`), prelievi incompleti (`E_DDT_PRELIEVI_INCOMPLETI`), lotto o
ubicazione sbagliati, giorno chiuso da un inventario, merce che non c'è o è bloccata per altri. Alla scrittura dello stato parlano i guard della tabella.

---

### Test

* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — lo scarico, i prelievi automatici, la giacenza, i blocchi, lo storno.
* `db/pgtap/magazzino/test-ddt-trasferimento-v1.sql` — uscita, viaggio, arrivo e annullo di un trasferimento.
* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — il permesso sul passaggio, e la porta.

---

### Note di migrazione

* 2026-09-28 — l'emissione scrive lo scarico (brief-db-magazzino-lotto-3-scarico-da-ddt).
* 2026-10-25 — permesso e scrittura dello stato passano alle funzioni comuni a tutti i documenti (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
