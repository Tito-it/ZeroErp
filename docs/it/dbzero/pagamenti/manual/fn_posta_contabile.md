## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_posta_contabile`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che registra e chiude
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che diventano movimenti
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — dove nascono i movimenti
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — le bandiere `is_registrabile` e `is_registrata`
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — dove la registrazione porta ogni riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — il nucleo che fa il lavoro
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il rimedio a una riga registrata, che usa lo stesso nucleo
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — il saldo che i movimenti fanno cambiare
> * [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) — perché la chiusura è una conseguenza
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — sotto la distinta registrata le righe non si toccano più
> * [pagamenti.trgfn_vendite_contabili_righe_marca_fondo_eseguito](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_marca_fondo_eseguito) — come il fondo si accorge della registrazione
> * [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) — il mirror che dà al movimento distinta, fattura, cliente, rata e importo
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard di scope che giudica la fattura di ogni movimento
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Registrare è irreversibile, e dichiara la propria portata»

---

### 🎯 Scopo Principale

Il verbo della registrazione di una distinta contabile: controlla chi agisce, riceve la
dichiarazione di ciò che ha visto e affida il lavoro al nucleo
[fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna), che
trasforma in movimenti le righe abbinate e sospese e chiude la distinta. Una sola chiamata,
tutto o niente.

In parole semplici: fin qui il denaro arrivato era **dichiarato**, scritto su un documento di
lavoro. Da qui viene **registrato**, e da quel momento è un fatto che non si cambia: un errore
si rimedia ripensando la riga
([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe)).

---

### Il verbo fa la porta, il nucleo fa il lavoro

La registrazione la chiedono due gesti: chi registra una distinta (questo verbo) e il
ripensamento, che registra la distinta che ha appena aperto. Il lavoro è uno solo e sta nel
nucleo, che l'applicazione non esegue. Il verbo aggiunge ciò che serve a una persona:

1. **il permesso**, nella prima riga;
2. **le porte «GUC + proprietario» spente** per la sua transazione;
3. **la dichiarazione**, obbligatoria;
4. **il perimetro** sulla distinta;
5. poi il nucleo, a cui passa la dichiarazione.

Che cosa fa il nucleo (lucchetti, stato registrabile, validazione ripetuta, un movimento per
ogni riga abbinata o sospesa, ogni riga nel suo stato alla registrazione, la chiusura) lo
racconta la sua pagina.

---

### ⭐ La dichiarazione di chi registra: due coppie, obbligatorie

Chi preme «registra» ha davanti un elenco; fra quel momento e la registrazione la distinta può
cambiare. Registrare qualcosa di diverso da ciò che è stato approvato sarebbe
**irreversibile**, quindi chi registra **dichiara** che cosa aveva davanti, in due coppie:

* **righe e totale delle abbinate**: il denaro che va alle fatture;
* **righe e totale delle sospese**: il denaro che diventa da attribuire.

Con la quadratura del totale dichiarato all'arrivo, le due coppie fissano dove va tutto il
denaro della distinta. Il nucleo le confronta con ciò che trova sotto lucchetto, prima di
scrivere, e se una coppia non corrisponde rifiuta tutto
(`E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE`, col gruppo che non torna).

⛔ La dichiarazione è **obbligatoria**: un valore mancante è una chiamata rotta
(`E_PAGAMENTI_CHIAMATA_NON_VALIDA`). Una registrazione senza dichiarazione sarebbe un registrare
senza controllo credendo di averlo fatto.

⚠️ **Due controlli che sembrano uno solo, e non lo sono.** La **quadratura** chiede *«ho letto
tutto quello che è arrivato?»* (tutte le righe contro il totale dichiarato all'arrivo). La
**dichiarazione** chiede *«sto registrando quello che mi hanno approvato?»* (le righe adesso
contro quelle che l'operatore ha contato un istante fa).

---

### ⭐ L'esito: dove è andato il denaro

Il verbo risponde con l'esito del nucleo: quanti movimenti sono nati, quante righe sono
diventate `POSTATA` e quante `DA_ATTRIBUIRE`, quante scartate sono rimaste com'erano, il totale
postato sulle fatture e il totale da attribuire, e l'esito (`POSTATA` se ha scritto movimenti,
`NULLA_DA_POSTARE` altrimenti).

«Niente da registrare» non è un errore: una distinta di sole scartate, o vuota, si chiude lo
stesso, con l'esito `NULLA_DA_POSTARE`. Il database scrive nel registro degli errori prima di
sollevare, e un pulsante premuto su una distinta senza denaro nostro lascerebbe un errore che
errore non è. Il messaggio per la persona lo mette chi legge l'esito.

Dopo la registrazione non resta niente indietro: ogni riga ha avuto il suo esito, e la distinta
è chiusa.

---

### ⛔ Ciò che non fa, ed è una scelta

* **Non crea, non modifica e non annulla fondi fattura**: il fondo però se ne accorge lo
  stesso, perché portare la sua riga a `POSTATA` fa scattare il trigger che porta l'atto a
  `ESEGUITO`.
* **Non tocca le rate**: l'abbinamento a una rata sta sulla riga, e il movimento nasce dalla
  riga così com'è.
* **Non scrive nel registro degli errori di suo**: lo fa l'helper quando solleva.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non
da `PUBLIC`. L'applicazione legge i movimenti ma non li scrive: un movimento nasce solo dalla
registrazione, cioè da questo verbo o dal ripensamento.

* **Il permesso** è la prima riga: l'azione `registra_distinta`
  ([script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione)). Chi non ce l'ha riceve
  `E_PERMESSO_NEGATO`, prima di ogni lettura.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: una distinta di un'azienda fuori dal perimetro di chi agisce risponde
  `E_CONTABILE_NON_TROVATA`, come una che non esiste
  ([script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope)
  sull'emittente della distinta).
* **Le fatture delle righe** passano dal guard di scope del movimento, che giudica chi agisce
  anche dentro il verbo: una riga abbinata alla fattura di un'azienda fuori dal suo perimetro
  fa tornare indietro la registrazione intera (`E_SCOPE_EMITTENTE`).
* ⚠️ **Le porte «GUC + proprietario» si spengono in entrata.** Dentro il verbo l'utente
  corrente è il proprietario, quindi una porta che chiede la GUC e il proprietario si
  aprirebbe con la sola GUC accesa da chi chiama: la funzione svuota
  `zeroerp.allow_contabile_riga_delete_override` e `zeroerp.maintenance_reset_lotto_draft`
  per la sua transazione.

---

### Codici errore

Dal verbo:

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `registra_distinta`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — distinta nulla o non positiva, o un valore della
  dichiarazione mancante: nessuna interfaccia li produce (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro di chi agisce.

Dal nucleo, che il verbo lascia passare (il dettaglio sta nella sua pagina):
`E_CONTABILE_NON_REGISTRABILE`, i motivi della validazione
(`E_CONTABILE_VALIDAZIONE_RIGHE_NON_LAVORATE`, `E_CONTABILE_TOTALE_DICHIARATO_NON_QUADRA`),
`E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE`, `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO`,
`E_CONTABILE_STATO_NON_CONFIGURATO`; dal guard di scope del movimento `E_SCOPE_EMITTENTE`.

---

### Test

* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — senza dichiarazione non si registra; una
  dichiarazione delle abbinate o delle sospese che non corrisponde è rifiutata e non registra
  niente; un movimento per ogni riga abbinata o sospesa, le abbinate a `POSTATA` e le sospese a
  `DA_ATTRIBUIRE` col movimento senza fattura; i totali e la quadratura; il saldo della fattura
  cala delle sole abbinate; la distinta chiusa con la conferma scritta; la seconda
  registrazione rifiutata; sotto la distinta registrata una riga non cambia stato; «niente da
  registrare» come esito, con la distinta chiusa lo stesso.
* `db/pgtap/pagamenti/test-porta-pagamenti-verbi-v1.sql` — la forma del verbo, il permesso,
  il perimetro e le GUC di porta spente.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione esegue il verbo e
  non il nucleo; legge i movimenti e non li scrive.

---

### Note di migrazione

* 2026-08-22 — nasce: è il punto in cui nasce il primo movimento
  del progetto. Fino ad allora nessuna funzione scriveva `pagamenti.vendite_movimenti`, e
  `fn_get_saldo_fattura` rispondeva *«residuo = totale»* per costruzione. La chiusura dopo la
  registrazione è una decisione di Tid dello stesso giorno; `data_conferma` e
  `user_conferma`, che esistevano vuote, le scrive da qui.
* 2026-09-18 — il controllo di stato
  legge `is_registrabile` al posto del letterale `'VALIDATA'`, con lo stesso codice e la
  stessa frase.
* 2026-12-14 — diventa un verbo: `SECURITY DEFINER`, l'azione `registra_distinta` in prima
  riga, il perimetro sulla distinta rimesso dalla funzione, le porte «GUC + proprietario»
  spente in entrata. Lo stesso giorno l'applicazione perde la scrittura diretta dei movimenti.
* 2026-12-14 — revisione pagamenti, giro 2b: il lavoro passa al nucleo
  `fn_registra_distinta_interna`, comune col ripensamento. La firma cambia: la dichiarazione,
  prima facoltativa e di una sola coppia (righe pronte e totale), diventa obbligatoria e di due
  coppie (abbinate, sospese); l'esito perde `righe_saltate` e guadagna `righe_da_attribuire`,
  `righe_scartate` e `totale_da_attribuire`. Le sospese diventano denaro da attribuire alla
  registrazione stessa, e la registrazione tardiva esce: con lei la GUC
  `app.registrazione_tardiva_riga_id`, che il verbo spegneva in entrata.

---

{% include-markdown "signature-core.md" %}
