## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_crea_sistemazione`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — il registro in cui l'atto nasce
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura di partenza, da cui l'atto prende azienda e cliente
>
> Approfondimento viste:
>
> * [pagamenti.vw_eccedenze_da_sistemare](/dbzero/pagamenti/views/vw_eccedenze_da_sistemare) — l'elenco da cui la decisione parte
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — il verbo che esegue l'atto
> * [pagamenti.fn_annulla_sistemazione](/dbzero/pagamenti/funzioni/fn_annulla_sistemazione) — il verbo che lo scarta
> * [pagamenti.trgfn_sistemazioni_guard_dati](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_dati) — il guard che giudica destinazione, documenti e motivo
> * [script.fn_get_fattura_intestazione](/dbzero/script/funzioni/fn_get_fattura_intestazione) — l'intestazione della fattura di partenza
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Approfondimento guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — le eccedenze: un elenco e un registro

---

### 🎯 Scopo Principale

Fa nascere un atto di sistemazione in `BOZZA` su un'eccedenza: un riporto, un rimborso o una
compensazione, per un importo, a partire da una fattura. Rende l'id dell'atto.

In parole semplici: una persona ha guardato l'elenco delle eccedenze e ha deciso che cosa
farne. Questa funzione scrive la decisione. Il denaro non si muove ancora: lo muove la
conferma.

---

### ⭐ Azienda e cliente non si scelgono

L'atto riceve la fattura di partenza, la destinazione, l'importo e, se servono, la fattura di
destinazione e il motivo. L'azienda e il cliente **non sono parametri**: la funzione li legge
dall'intestazione della fattura di partenza. È la stessa regola che il guard dell'atto già
pretende, quindi non c'è un secondo posto in cui deciderla: chi crea l'atto non può
attribuirlo a un'azienda o a un cliente diversi da quelli del documento.

Il motivo si scrive ripulito degli spazi in testa e in coda; un motivo vuoto vale «nessun
motivo».

---

### Ciò che giudica la tabella, non la funzione

La coerenza fra destinazione e documenti (il rimborso senza seconda fattura, la compensazione
con una, mai lo stesso documento due volte), il motivo obbligatorio del riporto e il
documento di destinazione di un altro cliente li dicono il guard e i vincoli della tabella,
coi loro codici. La funzione non li ripete: una seconda copia direbbe la stessa cosa con
parole diverse. Un atto non nasce già confermato: lo stato iniziale è quello della tabella.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non
da `PUBLIC`. L'applicazione legge il registro ma non lo scrive.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`, lo stesso della
  conferma e dell'annullo. Chi ha la sola lettura riceve `E_PERMESSO_NEGATO`.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: una fattura di partenza fuori dal perimetro di chi agisce risponde
  `E_FATTURA_NON_TROVATA`, come una che non esiste. La fattura di destinazione la giudica il
  guard dell'atto, che vuole la stessa intestazione della partenza.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — fattura di partenza nulla o non positiva, fattura di
  destinazione non positiva: nessuna interfaccia li produce (tecnico).
* `E_FATTURA_NON_TROVATA` — la fattura di partenza non esiste, non ha un'intestazione o è
  fuori dal perimetro di chi agisce.
* i codici del guard e dei vincoli dell'atto, se rifiutano la decisione.

---

### Test

* `db/pgtap/pagamenti/test-porta-pagamenti-verbi-v1.sql` — la forma del verbo; con la sola
  lettura `E_PERMESSO_NEGATO`; con `TUTTO` l'atto nasce in `BOZZA`, senza motivo, con azienda
  e cliente della fattura; la fattura di un'altra azienda «non c'è».
* `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql` e
  `db/pgtap/pagamenti/test-sistemazione-annullo-riporto.sql` — gli atti del giro nascono da qui.

---

### Note di migrazione

* 2026-12-14 — nasce. Fino ad allora l'atto lo scriveva l'applicazione direttamente nella
  tabella, ricavando da sé azienda e cliente; lo stesso giorno l'applicazione perde la
  scrittura diretta del registro.

---

{% include-markdown "signature-core.md" %}
