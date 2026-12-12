> **Ultimo aggiornamento**: 12 dicembre 2026

### 📋 I documenti interni di magazzino — la famiglia

Tre documenti cambiano la merce senza un soggetto esterno: l'**inventario** (la conta), la
**rettifica** (una correzione con il segno) e il **trasferimento** (da un magazzino o da
un'ubicazione a un'altra). Hanno la stessa forma, una testata e le sue righe, e la stessa
vita: nascono in bozza, si confermano, si riaprono o si annullano, e solo la loro
**registrazione** li porta a «registrato», scrivendo i movimenti.

Un **registro** delle tre famiglie (`magazzino.fn_documento_interno_famiglia`) dice per
ognuna la tabella della testata e delle righe, la colonna di stato, il magazzino che fa da
perimetro (per il trasferimento quello di partenza) e la variabile con cui la registrazione
apre le sue porte. I verbi comuni ricevono la famiglia come primo argomento e leggono tutto
da lì: un nome di tabella non arriva mai da chi chiama.

### Chi nasce, chi si modifica

* **La nascita** ha un verbo per famiglia, per la testata e per la riga, perché i dati
  obbligatori sono diversi: il magazzino (partenza e arrivo, per il trasferimento), e per la
  riga l'articolo e la quantità che conta in quella famiglia.
* **Modifica, eliminazione, stato, righe** hanno un verbo comune alle tre famiglie.
* **Le colonne** che ogni gesto accetta stanno in una funzione sola
  (`magazzino.fn_documento_interno_colonne_ammesse`), per famiglia, parte e gesto. La
  provenienza del documento si sceglie alla nascita, come il magazzino (partenza e arrivo, per
  il trasferimento): il verbo di modifica non le accetta, e la tabella ne rifiuta il cambio
  (`E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE`, `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE`). Lo stato
  non è mai un campo: ha il suo verbo.
* **Lo scaffale di una riga è del magazzino del documento**: quello della testata per
  inventario e rettifica; nel trasferimento la partenza è del magazzino di partenza e l'arrivo
  di quello di arrivo. Lo dice la tabella delle righe quando la riga si scrive
  (`E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO`), non la registrazione.
* **Un trasferimento da un magazzino a sé stesso** sposta merce fra due scaffali, e nasce solo
  se il magazzino usa le ubicazioni (`E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`, alla
  nascita): senza, la riga non potrebbe indicarne e il documento non si registrerebbe mai. Per la
  stessa ragione le ubicazioni di quel magazzino non si spengono mentre un trasferimento così è
  aperto (`E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI`).

### ⭐ Lo stato lo decidono i controlli della tabella

* La **matrice** degli stati: dalla bozza si va a confermato o annullato, da confermato si
  registra o si torna in bozza; annullato e registrato non si lasciano. **Si annulla solo una
  bozza**: un confermato si riapre, poi si annulla.
* **Un documento registrato non si storna**: i suoi movimenti restano. Un errore si corregge
  con un documento nuovo: una rettifica, un altro inventario, il trasferimento inverso.
* **Registrato** lo scrive solo l'operazione di registrazione: chiesto al verbo dello stato è
  rifiutato (`E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE`). È una regola di strada e parla
  prima della matrice: chi chiede registrato da una bozza riceve questo rifiuto, non quello
  della transizione.
* **Le righe** si scrivono solo con la testata in bozza (`E_MAG_DOCUMENTO_RIGHE_CONGELATE`),
  e **la testata** si modifica solo in bozza (`E_MAG_DOCUMENTO_TESTATA_CONGELATA`): la prima
  regola la dice la tabella, la seconda il verbo di modifica.
* **Se si può registrare** lo dice una check sola,
  [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile),
  che il verbo solleva e che spegne il pulsante «Registra» col suo motivo. Per rettifica e
  trasferimento guarda anche la merce, movimento per movimento nell'ordine in cui la
  registrazione li scrive: un'uscita che non trova la merce, o la trova bloccata, e un seriale
  che entra dove c'è già o esce da dove non è, si dicono prima del clic, coi codici della
  registrazione. Lo spostamento fra due scaffali dello stesso magazzino non guarda i blocchi:
  la merce non lascia il magazzino.
* **Si elimina** solo un documento in bozza (`E_MAG_DOCUMENTO_NON_ELIMINABILE`), e le righe
  vanno con lui.
* La strada (registrato e cancellazione) la dice
  [magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada),
  la matrice
  [magazzino.trgfn_documento_interno_guard_transizione](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_transizione).

### ⭐ La data del documento, e i giorni già contati

La data è quella con cui la merce si muove sul registro, e si sceglie in bozza.

* **L'inventario vale alla chiusura del suo giorno**: si confronta con il registro fino a lì, e si
  registra solo quando il giorno è finito (`E_MAG_INVENTARIO_GIORNO_APERTO`).
* **Un inventario registrato chiude quel giorno per gli articoli contati**, in quel magazzino: una
  rettifica, un trasferimento (in partenza o in arrivo) o un altro inventario con quella data o una
  precedente non si registrano più (`E_MAG_REGISTRO_CHIUSO`). Gli articoli non contati restano
  liberi.
* La regola vale anche per bolle e resi, ed è scritta una volta sola in
  [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso).

### Lo storico: come un dato deciso, bozza compresa

Le testate e le righe dei tre documenti
([magazzino.inventari](/dbzero/magazzino/tabelle/inventari) e
[inventari_righe](/dbzero/magazzino/tabelle/inventari_righe),
[magazzino.rettifiche](/dbzero/magazzino/tabelle/rettifiche) e
[rettifiche_righe](/dbzero/magazzino/tabelle/rettifiche_righe),
[magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) e
[trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe)) sono storicizzate in
classe `C`: ogni cambio lascia una versione, anche in bozza. I documenti di vendita si
storicizzano invece dall'emissione, perché il loro stato sta in un vocabolario che dice quale
stato è la bozza. Qui lo stato è un testo con un controllo della tabella: i tre documenti
passano allo storico dall'emissione quando il dominio porterà il loro stato in un vocabolario.
La regola è nella guida [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle).

### Le note

Testate e righe delle tre famiglie hanno le loro partizioni di note, ma oggi nessun verbo le
scrive, e nessun controllo guarda lo stato del documento annotato.

### ⚠️ La registrazione apre le porte, nessun altro

La registrazione accende una variabile di transazione con l'id del documento (una per
famiglia, `zeroerp.magazzino_posting_inventario`, `_rettifica`, `_trasferimento`), e i
controlli della tabella aprono le due porte («registrato» e le righe fuori dalla bozza) solo
quando la variabile porta l'id di **quel** documento **e** scrive il proprietario delle
tabelle. Prima di uscire la registrazione la spegne. I verbi girano come il proprietario:
per questo ogni verbo su un documento che esiste **spegne la variabile della sua famiglia**
prima di scrivere. Accesa dall'applicazione davanti a un verbo, non apre niente.

La porta delle righe fuori dalla bozza ce l'ha il **solo inventario**, perché è l'unico che
registrando scrive sulle sue righe (la giacenza a sistema e il costo). Le righe di una
rettifica o di un trasferimento confermati restano ferme anche durante la loro registrazione.
