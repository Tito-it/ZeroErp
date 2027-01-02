## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_prezzo_listino_v2_esito`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il guscio che solleva; la sua pagina racconta gli stadi del prezzo
> * [vendite.fn_ddt_riga_componenti_init](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_init) — i componenti di un kit sul DDT, anche senza prezzo
> * [vendite.fn_contratto_kit_componenti](/dbzero/vendite/funzioni/fn_contratto_kit_componenti) — i componenti di un kit del contratto
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — gli addebiti dei contratti
> * [shop.fn_prezzo](/dbzero/shop/funzioni/fn_prezzo) — il prezzo nel negozio
> * [vendite.fn_get_contratto_attivo](/dbzero/vendite/funzioni/fn_get_contratto_attivo) — quale contratto vale
> * [vendite.fn_listino_versione_in_vigore](/dbzero/vendite/funzioni/fn_listino_versione_in_vigore) — quale versione vale
> * [script.fn_log_error_only](/dbzero/script/funzioni/fn_log_error_only) — la scrittura del log fuori dalla transazione
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — gli stadi del prezzo
> * [Gestione DDT](/guide/gestione-ddt) — la merce che viaggia senza prezzo

---

### 🎯 Scopo Principale

È il nucleo del calcolo dei prezzi: risolve il prezzo di un articolo per un cliente e, quando il prezzo non c'è, **lo dice** invece di
sollevare un errore.

Serve a chi può convivere con un prezzo assente. Sul DDT la merce si muove anche quando non si vende: conto visione, campionatura,
riparazione, trasferimento. Il negozio mostra un articolo che non ha ancora un prezzo. Chi prepara gli addebiti di un contratto deve poter
segnare che cosa non parte, senza fermare il resto.

---

### La regola del prezzo sta solo qui

Gli stadi, le eccezioni del contratto, il prezzo nel kit, le promo e le due strade di chi sa già la versione o il contratto sono raccontati
nella pagina del guscio, `vendite.fn_resolve_prezzo_listino_v2`, che riceve gli stessi parametri. Passare dall'uno all'altro è cambiare un
nome di funzione.

⛔ Chi modifica il calcolo lavora qui, mai nel guscio: le due funzioni danno lo stesso prezzo perché il corpo è uno.

---

### Le tre colonne dell'esito

Alle colonne del prezzo se ne aggiungono tre: il **codice** del motivo, il **contesto** e i **valori** che riempiono la frase del
messaggio. Se il codice è vuoto, il calcolo è arrivato in fondo; se c'è, il prezzo è vuoto.

⚠️ **Una riga esce sempre.** Chi la legge in una variabile controlla comunque di averla trovata: una lettura senza righe azzera le variabili
e prosegue, e un prezzo vuoto passerebbe per un prezzo risolto.

---

### ⭐ Un parametro sbagliato è un errore; un prezzo che non c'è è un esito

Resta un errore, e si solleva anche da qui, `E_PARAMETRO_INVALIDO`: argomenti fuori dominio, un billing account che non c'è, un contratto
indicato che non c'è o è di un altro billing account. Lì ha sbagliato chi chiama.

Diventa un esito ogni caso in cui il prezzo semplicemente non si trova, compreso **l'articolo escluso dal contratto**. L'esclusione dice che
quell'articolo non si *fattura* a quel cliente, non che non possa *viaggiare*: serve mandarlo in riparazione, o riprenderselo. Il divieto
non si allenta: se la causale del DDT è di vendita la riga resta senza prezzo, e il documento non si emette.

---

### ⛔ Perché non basta catturare l'errore

Il log degli errori si scrive con una **connessione separata, fuori dalla transazione**: la riga di log resta anche se tutto il resto si
annulla. Catturare l'eccezione attorno al guscio, in SQL o nel backend, nasconderebbe l'errore a chi chiama, ma il log sarebbe già scritto:
una riga per ogni tentativo, per ogni riga del documento.

Il log lo scrive il database, quindi solo il database può smettere di scriverlo. Da qui un nucleo che non solleva affatto, invece di un
guscio che ingoia.

---

### Ogni esito porta gli input della chiamata

Il contesto contiene sempre tutti i parametri ricevuti, più i dati dello stadio che si è fermato. Il diario degli errori è la sola traccia da
cui ricostruire un caso, e deve bastare da solo: senza l'articolo si saprebbe quale mappa mancava, ma non per che cosa. Ci sono anche la
classe d'utenza, la versione e il contratto indicati: senza, due chiamate diverse lascerebbero due righe uguali.

---

### ⛔ Mai un prezzo da una versione in bozza

Chi indica la versione di listino riceve, se è in bozza, l'esito `E_PREZZO_LISTINO_VERSIONE_BOZZA` e non un ripiego allo stadio successivo,
che nasconderebbe il chiamante sbagliato. Una bozza si modifica ancora: il prezzo preso da lì non sarebbe riproducibile.

Un'opzione «anche la bozza» non c'è: chi indica la versione la prende da `vendite.fn_documento_listino_operativo`, che le bozze le esclude
già. Nascerebbe col primo chiamante che la chiede davvero.

---

### ⚠️ Che cosa oggi non copre

* **Un esito pulito con un prezzo vuoto.** Un contratto con il tipo della variazione globale e senza il valore dà un prezzo vuoto, e il codice
  dell'esito è vuoto anche lui. Chi si fida del solo codice scrive una riga senza prezzo: succede dove il prezzo può mancare, mentre ordini e
  preventivi si fermano sul prezzo obbligatorio (LI-1).
* **Un prezzo negativo** non è un esito: esce come risolto (LI-3).
* **Due eccezioni sullo stesso articolo.** Un contratto può avere un'AGGIUNTA insieme a un OVERRIDE o a un'ESCLUSIONE, e qui se ne legge una
  senza un ordine dichiarato (LI-5).
* **L'articolo che manca nella versione indicata** non è un esito: il calcolo passa al listino della categoria senza dirlo. È il
  comportamento dichiarato, pensato per le anteprime; chi lo usa guarda l'origine.
* **I valori dei messaggi** sono in gran parte identificativi, non codici (LI-8).

---

### Codici errore

Solleva solo `E_PARAMETRO_INVALIDO`. Restituisce come esito `E_ARTICOLO_ESCLUSO_DA_CONTRATTO`, `E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C`,
`E_LISTINO_VERSIONE_NON_ATTIVA`, `E_PREZZO_LISTINO_VERSIONE_BOZZA`, `E_PREZZO_LISTINO_RIGA_NON_TROVATA` e `E_CATEGORIA_LISTINO_NON_MAPPATA`.
Quando escono lo dice la pagina del guscio.

---

### Test

* `db/pgtap/vendite/test-fn-resolve-prezzo-listino-esito-v1.sql` — nucleo e guscio danno lo stesso prezzo; un prezzo che manca dà una riga
  col codice; molte risoluzioni fallite non scrivono niente nel log degli errori.
* `db/pgtap/vendite/test-guard-listino-riga-coerente-v1.sql` e `db/pgtap/vendite/test-listino-stati-dal-vocabolario-v1.sql` — la versione in
  bozza.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — il contratto indicato.
* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — i prezzi del kit anche dopo la fine della versione fissata.

---

### Note di migrazione

* 2026-08-19 — nasce dal corpo del risolutore, per le righe di DDT senza prezzo. Tolto il ramo «billing account senza categoria»: la categoria
  è obbligatoria, e se un giorno mancasse si uscirebbe con `E_CATEGORIA_LISTINO_NON_MAPPATA`.
* 2026-09-28 — la versione in vigore non si sceglie più qui: la dice `vendite.fn_listino_versione_in_vigore`.
* 2026-10-16 — la versione indicata in bozza diventa un esito; prima si leggeva senza guardarne lo stato.
* 2026-12-16 — entra il contratto indicato da chi chiama.

---

{% include-markdown "signature-core.md" %}
