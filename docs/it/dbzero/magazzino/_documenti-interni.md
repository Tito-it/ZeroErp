> **Ultimo aggiornamento**: 13 dicembre 2026

### 📋 I documenti interni di magazzino — la famiglia

Inventario, rettifica e trasferimento: la loro vita, che cosa si cambia e quando, la registrazione, i giorni
contati, il piano dell'inventario e il trasferimento su sé stesso sono raccontati nella guida
**[Il magazzino §6](/guide/gestione-magazzino#6-i-documenti-interni)**. Qui resta come lo schema li regge.

### Una famiglia, un registro

Un **registro** delle tre famiglie (`magazzino.fn_documento_interno_famiglia`) dice per ognuna la tabella della
testata e delle righe, la colonna di stato, il magazzino che fa da perimetro (per il trasferimento quello di
partenza) e la variabile con cui la registrazione apre le sue porte. I verbi comuni (modifica, eliminazione, stato,
righe) ricevono la famiglia come primo argomento e leggono tutto da lì: un nome di tabella non arriva mai da chi
chiama. La nascita ha un verbo per famiglia, per la testata e per la riga, perché i dati obbligatori sono diversi. Le
colonne che ogni gesto accetta stanno in `magazzino.fn_documento_interno_colonne_ammesse`, per famiglia, parte e
gesto; lo stato non è mai un campo.

### ⭐ Chi dice che cosa

| Regola | Sede | Codice |
| --- | --- | --- |
| la matrice degli stati | `fn_documento_interno_transizioni`, fatta rispettare da `trgfn_documento_interno_guard_transizione` | `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` |
| «registrato» solo dalla registrazione; si cancella solo una bozza | `trgfn_documento_interno_guard_stato_strada`, che parla prima della matrice | `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE`, `E_MAG_DOCUMENTO_NON_ELIMINABILE` |
| le righe solo in bozza | `trgfn_documento_interno_righe_guard_testata` | `E_MAG_DOCUMENTO_RIGHE_CONGELATE` |
| la testata solo in bozza | il verbo di modifica | `E_MAG_DOCUMENTO_TESTATA_CONGELATA` |
| magazzino e provenienza fermi | la tabella (`dbops.automation_lock_columns`) | `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE`, `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` |
| lo scaffale della riga è del magazzino del documento | `trgfn_documento_interno_righe_guard_ubicazione`, alla scrittura | `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` |
| da un magazzino a sé stesso solo con gli scaffali | `trgfn_trasferimenti_guard_stesso_magazzino`; gli scaffali non si spengono, `trgfn_magazzini_guard_usa_ubicazioni` | `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`, `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` |
| se si può registrare | [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile), sollevata dal verbo e letta dal pulsante | i codici della registrazione |
| il giorno dell'inventario e i giorni contati | la check di registrazione, e [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) | `E_MAG_INVENTARIO_GIORNO_APERTO`, `E_MAG_REGISTRO_CHIUSO` |

### Lo storico: come un dato deciso, bozza compresa

Testate e righe dei tre documenti sono storicizzate in classe `C`: ogni cambio lascia una versione, anche in bozza. I
documenti di vendita si storicizzano invece dall'emissione, perché il loro stato sta in un vocabolario che dice quale
stato è la bozza; qui lo stato è un testo con un controllo della tabella. La regola è nella guida
[Storicizzazione delle tabelle](/guide/storicizzazione-tabelle).

### ⚠️ La registrazione apre le porte, nessun altro

La registrazione accende una variabile di transazione con l'id del documento (una per famiglia,
`zeroerp.magazzino_posting_inventario`, `_rettifica`, `_trasferimento`), e i controlli della tabella aprono le due
porte («registrato» e le righe fuori dalla bozza) solo quando la variabile porta l'id di **quel** documento **e**
scrive il proprietario delle tabelle. Prima di uscire la registrazione la spegne. I verbi girano come il proprietario:
per questo ogni verbo su un documento che esiste **spegne la variabile della sua famiglia** prima di scrivere
(`fn_documento_interno_blocca`). Accesa dall'applicazione davanti a un verbo, non apre niente.

La porta delle righe fuori dalla bozza ce l'ha il **solo inventario**, perché è l'unico che registrando scrive sulle
sue righe (la giacenza a sistema e il costo). Le righe di una rettifica o di un trasferimento confermati restano ferme
anche durante la loro registrazione.

### Le note

Testate e righe delle tre famiglie hanno le loro partizioni di note, ma oggi nessun verbo le scrive, e nessun
controllo guarda lo stato del documento annotato.
