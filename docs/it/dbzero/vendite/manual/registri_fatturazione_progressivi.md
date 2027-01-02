## 📘 Documentazione Concettuale – Tabella `vendite.registri_fatturazione_progressivi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la serie e la politica di azzeramento
> * [dbops.porte_manutenzione_passaggi](/dbzero/dbops/tabelle/porte_manutenzione_passaggi) — la traccia di chi passa dalla porta di manutenzione
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore, che li scrive
> * [vendite.fn_seme_secchio_progressivo](/dbzero/vendite/funzioni/fn_seme_secchio_progressivo) — da che numero parte un contatore nuovo
> * [vendite.fn_blocca_sequenza_progressivo](/dbzero/vendite/funzioni/fn_blocca_sequenza_progressivo) — la fila della sequenza
> * [vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_progressivi_guard_non_arretra) — il guard che non li lascia arretrare
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il solo verbo che li fa scendere
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — i contatori nel quadro della numerazione

---

### 🎯 Scopo Principale

Tiene i contatori dei registri di numerazione: per ogni registro, anno e serie, l'ultimo numero consegnato e la data
dell'ultimo documento numerato.

---

### La chiave: registro, anno, serie

Ogni combinazione è un «secchio» che conta per conto suo.

⚠️ **L'anno è quello del secchio, non del documento.** Per un registro che azzera ogni anno è l'anno solare; per uno che
non azzera mai vale zero, e il secchio è uno solo. L'anno del documento sta sul documento, ed è sempre quello solare.

⭐ **Ogni asse di questa chiave deve stare anche nell'unicità del documento** che riceve il numero. Altrimenti il contatore
consegna numeri che il documento non sa distinguere. Per questo non c'è il mese: nessun documento lo porta. Un asse in
più, anche se fermo a un valore solo, è un difetto pronto a scattare il giorno in cui qualcuno lo usa.

---

### ⛔ Un contatore va solo avanti

Se scendesse, il documento dopo riceverebbe un numero **già dato**, e l'unicità del documento non sempre se ne
accorgerebbe: i documenti nati prima dei registri hanno il registro vuoto, e una riga vuota contro una piena non collide
mai. La regola sta sulla tabella e non nel motore, perché una scrittura diretta dal motore non passa.

| Scrittura | Che cosa succede | Codice |
| --- | --- | --- |
| l'ultimo numero scende | rifiutata | `E_CONTATORE_NON_ARRETRA` |
| l'ultima data scende o si svuota | rifiutata: è il pavimento del cancello delle date | `E_CONTATORE_NON_ARRETRA` |
| un contatore scritto a mano sotto il seme | rifiutato | `E_CONTATORE_SOTTO_IL_SEME` |
| la cancellazione, anche per cascata dal registro | rifiutata | `E_DELETE_NOT_ALLOWED` |
| il cambio di registro, anno o serie | rifiutato | `E_CONTATORE_CHIAVE_IMMUTABILE` |

Si confrontano i valori: un salvataggio identico passa.

* ⭐ **Un registro che ha numerato non si cancella**: la cascata si ferma sui suoi contatori.
* ⚠️ Un contatore troppo alto lascia un buco nella progressione, ed è il prezzo accettato. Uno troppo basso ridà un
  numero.

---

### Le due porte

* **Il recupero dei numeri di fattura.** Su un registro della famiglia `FATTURA` l'ultimo numero e l'ultima data possono
  scendere insieme alla coda di fatture liberate, mai sotto il seme (`E_CONTATORE_SOTTO_IL_SEME`). La porta si apre solo
  dall'interno del verbo. Su un registro di un'altra famiglia non esiste.
* **La manutenzione.** Apre al solo migratore, e ogni passaggio lascia una traccia. Per l'applicazione resta chiusa anche
  se ne accende l'interruttore.

Registro, anno e serie non cambiano da nessuna delle due.

---

### Da che numero parte un contatore

Dal suo **seme**: il numero più alto degli altri contatori dello stesso registro e della stessa serie con cui si potrebbe
scontrare. Senza nessuno con cui scontrarsi è zero, e il primo numero è 1: è il caso dell'anno nuovo sotto l'azzeramento
annuale.

Il seme ha una sede sola. Lo leggono il motore quando crea un contatore e il guard quando un contatore è scritto a mano,
tutti e due dentro la stessa fila.

---

### L'ultima data: la memoria della sequenza

È la data più alta fra i documenti numerati da quel contatore, e il cancello la usa per rifiutare un documento datato
prima.

* ⭐ **Sta qui e non si cerca fra le fatture.** Le fatture hanno le regole di visibilità per riga: chi ne vede solo una
  parte leggerebbe un massimo vuoto, e il cancello direbbe «via libera» proprio quando non sa. Questa tabella non le ha, e
  la risposta è completa per chiunque.
* **Vuota vuol dire «non è ancora uscito niente»**, quindi nessun vincolo. Non è lo stesso vuoto di prima: là era «non lo
  vedo», qui è «non è successo».
* ⚠️ **Si legge attraverso gli anni**, non dalla sola riga dell'anno. Un documento retrodatato al 31 dicembre finirebbe
  altrimenti nel contatore dell'anno scorso e aprirebbe un numero in un anno già chiuso. Per la stessa ragione la fila
  della sequenza non porta l'anno.
* Si scrive per ogni famiglia, ma il cancello la usa solo per quelle che presidiano la data: oggi la fattura.

---

### Cambiare la serie di un registro

Il motore cerca il contatore con la serie risolta del documento. Cambiando la serie predefinita di un registro i contatori
vecchi restano sulla serie vecchia, e il documento dopo ne apre uno nuovo: parte da 1 e senza pavimento di date. È così
che si apre una serie, e non si spostano righe a mano.

---

### Spegnere un contatore

Lo stato acceso o spento è libero: spegnere i contatori è il passo che il modello chiede prima di spegnere il registro.
⚠️ Il motore **non** lo guarda: un contatore spento continua a numerare.

---

### ⚠️ Che cosa oggi non copre

* **Il contatore ritrovato.** Se un registro cambia politica di azzeramento e poi torna a quella di prima, il motore
  riprende il contatore vecchio da dove era rimasto: il seme vale solo per un contatore che nasce. Il guard non lo ferma,
  perché quel contatore sale. Gli effetti sono nella pagina del
  [registro](/dbzero/vendite/tabelle/registri_fatturazione) (NU-1).

---

### Codici errore

Sono nella tabella di «Un contatore va solo avanti». Il contesto dice quale colonna arretra.

---

### Test

* `db/pgtap/vendite/test-registri-progressivi-non-arretrano-v1.sql` — le scritture dirette che si fermano, da chi la
  porta non la deve aprire, e il seme.
* `db/pgtap/vendite/test-registri-progressivi.sql` — l'azzeramento annuale, l'ultima data, il pavimento attraverso gli
  anni, le due serie indipendenti.
* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` — il contatore che scende dalla porta del recupero.
* `db/pgtap/vendite/test-chiave-contatore-assi-dichiarati-v1.sql` — la chiave a tre assi.

---

### Note di migrazione

* 2026-09-01 — il mese esce dalla chiave. Era fermo a zero e nessun documento lo portava: se un giorno servisse, torna
  insieme alla colonna sui documenti.
* 2026-12-22 — la regola «solo avanti» passa dal motore alla tabella.

---

{% include-markdown "signature-core.md" %}
