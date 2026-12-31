# Guida — Soggetti e Ruoli Anagrafici

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> **Destinatari**: sviluppatori database, backend e analisti funzionali
>
> **Vedi anche** — schemi DB:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — l'identità anagrafica (la persona o l'azienda)
> * [anagrafiche.dati_societari](/dbzero/anagrafiche/tabelle/dati_societari) — i dati camerali e il canale di fatturazione elettronica
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — i titoli IVA del soggetto, uno per emittente
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il collegamento soggetto ↔ ruolo
> * [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato) — per ogni ruolo, se è acceso e se si sceglie per il nuovo
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — il ponte verso un account utente
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — la specializzazione del ruolo CLIENTE, una per billing account
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la specializzazione del ruolo EMITTENTE FISCALE
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il legame fra un billing account e il suo emittente
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori), [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori), [anagrafiche.gestori](/dbzero/anagrafiche/tabelle/gestori), [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp), [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — le altre specializzazioni, col ruolo che non si sposta
> * [anagrafiche.soggetti_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_conti_bancari) — i conti legati al soggetto
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — i conti legati al ruolo
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti del soggetto, col ruolo come contesto
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — il logo dell'azienda, la foto della persona
> * [config.tipi_soggetto](/dbzero/config/tabelle/tipi_soggetto) — la natura base (PF, PG, ENC)
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — la natura di dettaglio e le regole che porta con sé
> * [config.forme_giuridiche_tipi_soggetto_dettaglio](/dbzero/config/tabelle/forme_giuridiche_tipi_soggetto_dettaglio) — le forme giuridiche ammesse da ogni natura
> * [config.tipi_titolo_iva_tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_titolo_iva_tipi_soggetto_dettaglio) — i titoli IVA ammessi da ogni natura
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il catalogo dei ruoli
> * [config.tipi_ruoli_nature_ammesse](/dbzero/config/tabelle/tipi_ruoli_nature_ammesse) — la matrice natura ↔ ruolo
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) — la nascita di una persona fisica, coi suoi dati societari se ne ha
> * [anagrafiche.fn_crea_soggetto_pg](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pg) — la nascita di una società o di un ente
> * [script.fn_ragione_sociale_completa](/dbzero/script/funzioni/fn_ragione_sociale_completa) — il nominativo del soggetto (la ragione sociale, oppure cognome e nome): la colonna generata `ragione_sociale_completa`, la lista delle domande d'iscrizione e il contatto di default che `fn_crea_soggetto_pf` crea lo leggono da qui
> * [anagrafiche.fn_scrivi_dati_societari](/dbzero/anagrafiche/funzioni/fn_scrivi_dati_societari) — crea o aggiorna i dati societari, a stato intero
> * [anagrafiche.fn_elimina_dati_societari](/dbzero/anagrafiche/funzioni/fn_elimina_dati_societari) — toglie i dati societari, se la natura lo consente
> * [anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto) — i motivi che impediscono un cambio di natura
> * [anagrafiche.fn_nature_proponibili_soggetto](/dbzero/anagrafiche/funzioni/fn_nature_proponibili_soggetto) — le nature proponibili per un soggetto, con i motivi delle escluse
> * [anagrafiche.trgfn_soggetti_guard_cambio_natura](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_cambio_natura) — il guard che rifiuta il cambio di natura col primo motivo
> * [anagrafiche.trgfn_soggetti_guard_ruoli_accesi](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_ruoli_accesi) — il soggetto si spegne solo coi ruoli spenti
> * [anagrafiche.trgfn_specializzazione_guard_soggetto_acceso](/dbzero/anagrafiche/funzioni/trgfn_specializzazione_guard_soggetto_acceso) — una specializzazione si accende solo su un soggetto acceso
> * [anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_id_fiscale_bloccato), [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale), [anagrafiche.fn_ha_livello_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_ha_livello_correzione_id_fiscale) — quando codice fiscale, partita IVA e paese non si cambiano più, perché la finestra di correzione è chiusa, e chi ha il livello per correggere
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — i motivi per cui un codice fiscale non corrisponde ai dati della persona
> * [anagrafiche.trgfn_soggetti_guard_cf_coerente](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_cf_coerente) — il guard che rifiuta il codice fiscale incoerente col primo motivo
> * [script.fn_codice_fiscale_cognome](/dbzero/script/funzioni/fn_codice_fiscale_cognome), [script.fn_codice_fiscale_nome](/dbzero/script/funzioni/fn_codice_fiscale_nome), [script.fn_codice_fiscale_data](/dbzero/script/funzioni/fn_codice_fiscale_data), [script.fn_codice_fiscale_luogo](/dbzero/script/funzioni/fn_codice_fiscale_luogo) — le parti del codice fiscale, dai dati della persona
> * [script.fn_codice_fiscale_controllo](/dbzero/script/funzioni/fn_codice_fiscale_controllo) · [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il carattere di controllo, e il codice calcolato che il modulo propone
> * [anagrafiche.fn_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_verifica_soggetto), [anagrafiche.fn_check_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_check_verifica_soggetto) — la verifica del soggetto nato da un'iscrizione, e chi può farla
> * [anagrafiche.fn_imposta_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_imposta_immagine_soggetto), [anagrafiche.fn_togli_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_togli_immagine_soggetto), [anagrafiche.fn_check_immagine_soggetto_modificabile](/dbzero/anagrafiche/funzioni/fn_check_immagine_soggetto_modificabile) — l'immagine del soggetto, e chi può cambiarla
> * [anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo) — le nature di dettaglio che un ruolo ammette oggi: la matrice e il privato, in un posto solo
> * [anagrafiche.fn_nature_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_ammesse_per_ruolo) — la matrice delle macro-tipologie, letta in un posto solo
> * [anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa](/dbzero/anagrafiche/funzioni/trgfn_soggetti_ruoli_guard_natura_ammessa) — la natura ammessa per il ruolo richiesto
> * [anagrafiche.fn_titolo_iva_ammesso](/dbzero/anagrafiche/funzioni/fn_titolo_iva_ammesso) — la natura ammette il tipo di titolo IVA?
> * [script.fn_get_or_create_soggetto_ruolo](/dbzero/script/funzioni/fn_get_or_create_soggetto_ruolo) — il ruolo di un soggetto, creato se manca
> * [anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo) — come nasce una specializzazione: il ruolo e la sua riga in un colpo solo
> * [anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore), [anagrafiche.fn_crea_vettore](/dbzero/anagrafiche/funzioni/fn_crea_vettore), [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) — le madri del fornitore, del vettore e del PSP
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) — l'emittente di un billing account, come soggetto-ruolo
> * [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) — lo stesso emittente, per chiave reale
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — gli emittenti nel perimetro dell'utente, come soggetto-ruolo
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — gli stessi emittenti, per chiave reale
>
> **Vedi anche** — guide correlate:
>
> * [Glossario termini utility](/glossario/glossario-utility)
> * [Guida Generazione di un Cliente](/guide/generazione-cliente) — il cliente, il billing account e il suo emittente
> * [Gli emittenti fiscali](/guide/emittenti-fiscali) — come nasce un emittente, e per quale lavora ogni operatore
> * [Guida Gestione Istanze Utility](/guide/gestione-delle-istanze-utility)
> * [Guida Gestione dei Contatti](/guide/gestione-dei-contatti)
> * [Guida Gestione degli Indirizzi](/guide/gestione-degli-indirizzi)
> * [Guida Gestione Conti Bancari](/guide/gestione-conti-bancari)
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove i titoli IVA del soggetto cambiano l'aliquota
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth)

---

## Introduzione

In Zero ERP l'anagrafica si basa su un principio semplice: **una persona (o un'azienda)
esiste una volta sola, e può avere più ruoli**. ACME S.r.l. può essere cliente e fornitore
allo stesso tempo; Mario Rossi può essere cliente e, con lo stesso soggetto, una risorsa
umana dell'azienda.

Il modello separa l'**identità** (chi è la persona o l'azienda) dai **ruoli** (che cosa fa
nel sistema). L'identità porta i dati fiscali e la natura giuridica, e con la natura le
regole che li governano; i ruoli portano i dati che servono solo a quel ruolo.

**Cosa troverai in questa guida:**

* il soggetto, la sua natura e che cosa la natura decide;
* l'identificativo fiscale, che a un certo punto non si cambia più;
* il cambio di natura e i dati societari, coi verbi che li scrivono;
* i ruoli, le loro specializzazioni e i due modi di riferirli;
* perché il soggetto non ha un emittente fiscale;
* quali controlli scattano subito e quali al COMMIT.

Questa guida è il **prerequisito** delle altre guide anagrafiche (clienti, contatti,
indirizzi, conti bancari, istanze): le altre danno per compreso il modello descritto qui.

---

## Il modello in sintesi

```text
soggetti (chi è) ── natura di dettaglio (config.tipi_soggetto_dettaglio)
    │
    ├── dati_societari      (al più una riga; li ammette o li pretende la natura)
    ├── soggetti_titoli_iva (i titoli IVA, ciascuno presso un emittente)
    ├── indirizzi, contatti, conti bancari del soggetto
    │
    └── soggetti_ruoli (che cosa fa nel sistema: un ruolo per tipo)
            │
            ├── specializzazione del ruolo (clienti, fornitori, emittenti_fiscali, …)
            ├── indirizzi, contatti, conti bancari del ruolo
            └── identita_digitali (l'accesso al software, se serve)
```

* **Soggetto** = l'identità: nome o ragione sociale, codice fiscale, partita IVA, paese, natura.
* **Ruolo** = la funzione nel sistema. Un soggetto ha al più un ruolo per tipo, e più ruoli di tipo diverso.
* **Specializzazione** = la tabella con i dati che servono solo a quel ruolo.

---

## Il soggetto

Un **soggetto** è una persona fisica o giuridica registrata nel sistema. Contiene i dati
**indipendenti dal ruolo**: nome e cognome o ragione sociale, codice fiscale e partita IVA,
il paese, la natura, i flag del regime PA (`cliente_pa`, `split_payment`). Un soggetto da solo
non è ancora un cliente o un fornitore: lo diventa quando riceve un ruolo.

Il soggetto ha un **codice** che il database genera alla nascita e che poi non si cambia
(`E_CODICE_NON_MODIFICABILE`). Codice fiscale e partita IVA sono unici **per paese**: la chiave
è il paese più una colonna calcolata dai due identificativi. Il database li scrive in una forma
sola, maiuscole e senza spazi, e un campo vuoto è vuoto: lo stesso codice scritto in minuscolo
è lo stesso codice. Il doppione lo rifiuta la chiave, e i due verbi di creazione lo dicono con
`E_ADMIN_CF_DUPLICATO`. Lo stesso codice fiscale può stare su due soggetti con partite IVA diverse:
la persona e la sua ditta individuale sono due soggetti. Le colonne e i vincoli sono nella
[scheda del soggetto](/dbzero/anagrafiche/tabelle/soggetti).

### Nasce con un verbo

Un soggetto nasce con uno dei due verbi di creazione, scelti per macro-tipologia:

* [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) per le persone fisiche;
* [anagrafiche.fn_crea_soggetto_pg](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pg) per società ed enti.

Un verbo che riceve una natura dell'altra famiglia la rifiuta (`E_SOGGETTO_CREAZIONE_NATURA_ERRATA`):
una ditta individuale è una persona fisica, e nasce col primo. Nella stessa chiamata il
verbo crea il contatto del soggetto (col tipo [proposto](/guide/gestione-dei-contatti#il-tipo-proposto), se il
chiamante non lo dice) e, se la natura li pretende o se ne riceve almeno un campo,
i dati societari (con [anagrafiche.fn_scrivi_dati_societari_alla_nascita](/dbzero/anagrafiche/funzioni/fn_scrivi_dati_societari_alla_nascita)).
Per una società o un ente il nome del contatto è quello del referente, se chi crea lo indica;
altrimenti è la ragione sociale.

Chi crea un soggetto scrive anche il suo contatto e i suoi indirizzi: gli serve `TUTTO` sul soggetto,
sul contatto e sull'indirizzo ([Permessi §4.3](/guide/architettura-permessi-e-autorizzazioni)).
A video la regola vale prima di cominciare: senza la scrittura su contatto o indirizzo il «Nuovo»
delle liste (soggetti, clienti, fornitori, vettori, PSP, reseller) e il «Crea nuovo» della ricerca del soggetto
sono spenti, e dicono quale manca. Il «Salva» della nascita è spento allo stesso modo.

Anche il soggetto che nasce da un'iscrizione da sé passa da questi due verbi: la domanda non ha una
strada sua.

### La natura decide le regole

Ogni soggetto ha una **natura**, su due livelli:

| Livello | Tabella | Che cosa è |
| --- | --- | --- |
| Base | `config.tipi_soggetto` | la macro-tipologia: persona fisica, persona giuridica, ente |
| Dettaglio | `config.tipi_soggetto_dettaglio` | la natura vera e propria (privato, ditta individuale, società di capitali, …) |

Sul soggetto si scrive il **dettaglio**, e il dettaglio porta con sé le regole del soggetto:

* **codice fiscale e partita IVA**: se sono obbligatori, e il loro formato. Una natura col
  formato della partita IVA «non applicabile» non ha partita IVA;
* **dati societari**: vietati, facoltativi od obbligatori (`NONE`, `OPTIONAL`, `REQUIRED`);
* **sesso**: con la stessa scala. Si indica solo per le persone fisiche;
* **regime PA**: se la natura ammette `cliente_pa` e `split_payment`;
* **forme giuridiche**, **titoli IVA** e **tipi di indirizzo** che la natura ammette, ciascuno
  con la sua matrice in `config`.

I valori di ogni natura stanno nella [scheda della natura di dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio).
Nella configurazione di oggi, per esempio, un privato ha il codice fiscale, nessuna partita IVA
e nessun dato societario, mentre una società di capitali ha la partita IVA e i dati societari
obbligatori.

La validazione di codice fiscale e partita IVA distingue tre aspetti:

* **presenza**: il campo deve essere compilato? Lo dice la natura;
* **formato**: il valore ha la forma giusta? Si controlla per il paese del soggetto, e le
  regole scritte oggi sono quelle italiane;
* **coerenza**: il codice fiscale di una persona corrisponde ai suoi dati? Vale per il codice
  fiscale italiano di una persona fisica (il privato e la ditta individuale): vedi sotto.

#### Il codice fiscale corrisponde alla persona

Il codice fiscale italiano di una persona è fatto dai suoi dati: tre lettere del cognome, tre
del nome, anno, mese e giorno di nascita (il giorno aumentato di 40 per le donne), il codice del
comune di nascita, il carattere di controllo. Il database lo confronta coi dati scritti sul
soggetto, per ogni strada di scrittura, e rifiuta il primo che non torna:
`E_CF_INCOERENTE_COGNOME`, `E_CF_INCOERENTE_NOME`, `E_CF_INCOERENTE_DATA_NASCITA`,
`E_CF_INCOERENTE_SESSO`, `E_CF_INCOERENTE_LUOGO_NASCITA`, col campo del dato nel contesto.

* Si confronta **solo il dato presente**: un soggetto senza data o senza comune di nascita non ha
  niente da confrontare su quella parte. Il sesso `X` non si confronta.
* **L'omocodia** è ammessa: quando due persone avrebbero lo stesso codice, l'Agenzia delle entrate
  scrive alcune cifre come lettere, e il confronto le legge come cifre.
* **Il luogo**: per chi è nato in Italia è il codice del comune; per chi è nato all'estero, il
  codice dello stato del comune di nascita. Il luogo si giudica solo se il codice scritto è un
  codice che il catalogo conosce: chi è nato in un comune soppresso o fuso ha il codice di allora,
  che il catalogo dei comuni di oggi non ha. È un limite: un codice inventato con un luogo che il
  catalogo non conosce passa questo confronto, e resta fermo dagli altri e dal carattere di
  controllo. Lo chiuderebbe la storia dei codici catastali, che oggi il catalogo non ha.
* **Quando si controlla**: alla nascita del soggetto, e in modifica solo quando cambia il codice
  o uno dei dati che lo compongono. Un soggetto scritto prima della regola con un codice
  incoerente si salva come prima, finché non si toccano quei dati.
* **Il codice vero e incoerente**: l'Agenzia delle entrate ha assegnato codici che non seguono la
  regola, e il codice giusto è quello della tessera. Lo scrive il **super admin**, come corregge
  l'identificativo fiscale; chi si iscrive da sé con un codice così passa dall'operatore.
* Fuori dall'Italia il codice si accetta come scritto.

Il confronto ha una sede sola, [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente),
che rende i motivi senza sollevare; il guard dei soggetti solleva il primo.

**Il codice proposto.** Il modulo del soggetto può proporre il codice dai dati della persona. Lo
calcola il database, con le stesse parti del confronto e lo stesso carattere di controllo
([script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato)): un
codice calcolato è sempre coerente coi dati da cui nasce. Servono cognome e nome con almeno una
lettera, il sesso `M` o `F` (con `X` il giorno non si sa scrivere), la data e il comune di nascita;
ogni dato che manca è un rifiuto col suo campo (`E_CF_CALCOLO_*`). Chi è nato all'estero riceve il
codice dello stato, come nel confronto. Il calcolo rende il codice base: la variante omocodica la
assegna l'Agenzia delle entrate e si scrive a mano, e se il codice è già di un altro soggetto lo dice
il controllo dei duplicati, non il calcolo. Un comune che il catalogo non sa codificare ferma il
calcolo (`E_CF_CALCOLO_LUOGO_SENZA_CODICE`): il codice si scrive a mano.

La natura sul soggetto può mancare, ma solo finché non la si scrive, e fino ad allora il soggetto
non riceve ruoli: **una natura scritta non si
toglie** (`E_CAMBIO_NATURA_VERSO_NESSUNA`), per nessuno. Senza natura i controlli che dipendono da
lei tacciono, tranne quelli su un dato fiscale che la natura dovrebbe ammettere: un flag del
regime PA acceso o un titolo IVA vigente sono rifiutati (`E_DATO_FISCALE_SENZA_TIPO_SOGGETTO`), e
un ruolo non si assegna (`E_RUOLO_NATURA_TIPO_DET_NULL`): prima la natura, poi i ruoli. Fa
eccezione il processo automatico, il cui soggetto non è un'anagrafica e resta senza natura (la
regola sta in [La compatibilità natura ↔ ruolo](#la-compatibilita-natura-ruolo)).

**Il sesso non ha mai un valore di comodo.** Lo sceglie chi lo vede: `M` o `F`, oppure `X`
quando serve ma non si può stabilire (un dato storico, un codice fiscale estero o non
riconoscibile). Un campo vuoto vuol dire «non serve», ed è ammesso solo dove la natura lo
prevede. Una ditta individuale è una persona con un'attività in proprio: il sesso si può
indicare, ma non è richiesto.

### ⛔ L'identificativo fiscale, una volta scritto, non si cambia

Codice fiscale, partita IVA e **paese** del soggetto sono la sua chiave: cambiarli farebbe di un
soggetto un altro. Un campo vuoto si riempie; un valore scritto non si cambia e non si svuota.
Chi ci prova riceve `E_SOGGETTO_ID_FISCALE_IMMUTABILE`, col campo nel contesto, prima di ogni
altro controllo sullo stesso salvataggio.

Il motivo è che l'identificativo fiscale è ciò che i documenti fiscali stampano: correggerlo dopo
vuol dire cambiare l'intestatario di ciò che è già stato emesso. Per questo c'è una **finestra di
correzione**: finché nessun documento fiscale porta l'identificativo, l'errore di battitura si
corregge senza chiamare un amministratore.

Dentro la finestra corregge l'operatore col livello `TUTTO` sui soggetti, se il soggetto è solo
della sua azienda. La finestra è chiusa, e la correzione è rifiutata col suo motivo, quando:

* un documento fiscale porta già l'identificativo: una fattura che l'ha copiato o numerato, anche
  in bozza, dal lato del cliente o da quello dell'azienda che la emette, oppure una ricevuta
  (`E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`). Una bozza che non l'ha ancora copiato non conta;
* il soggetto non è solo dell'azienda di chi corregge: un suo billing account è di un'altra azienda, o il
  soggetto è un'azienda che l'operatore non ha nel perimetro. Un identificativo che usano più aziende lo corregge chi
  le ha tutte;
* un billing account del soggetto è padre o figlio del billing account di un altro soggetto: quel
  legame regge proprio perché i due hanno lo stesso identificativo
  (`E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI`).

Se il documento, il billing account o l'azienda che chiude la finestra è fuori dal perimetro di chi corregge, il motivo è
generico (`E_MODIFICA_RISERVATA_AMMINISTRATORE`): non dice che cosa la chiude, né che c'entra un'altra azienda.

Svuotare un valore scritto resta fuori dalla finestra. Fuori dalla finestra corregge solo il super
admin, per il quale la finestra non c'è.

La regola sta in un posto solo,
[anagrafiche.fn_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_id_fiscale_bloccato), e i
motivi della finestra chiusa in
[anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale),
da cui il gestionale spiega perché un campo è spento.
[anagrafiche.fn_soggetto_id_fiscale_bloccato](/dbzero/anagrafiche/funzioni/fn_soggetto_id_fiscale_bloccato)
dice per un soggetto e una colonna se il campo è ancora modificabile: è la stessa condizione con
cui il form mostra i campi in sola lettura.

Limiti dichiarati:

* la finestra si giudica quando si corregge. Una correzione e il passo del lotto che copia
  l'identificativo nella bozza, se corrono nello stesso istante, non si vedono a vicenda;
* i documenti del fornitore non chiudono la finestra: oggi il database non ne ha di fiscali;
* il legame fra billing account di due soggetti si controlla quando si scrive il billing account. Il
  super admin che corregge uno dei due soggetti lo lascia com'è, e deve scioglierlo lui;
* un solo billing account padre per cliente e azienda: «stesso cliente» vuol dire anche due soggetti
  con lo stesso identificativo, e la regola si controlla quando si scrive il billing account. Una
  correzione che porta l'identificativo di un soggetto uguale a quello di un soggetto di un altro
  stato, quando ciascuno ha già un billing account padre sulla stessa azienda, lascia due padri dello
  stesso cliente. Vale per l'operatore dentro la finestra e per il super admin; i due padri si
  riportano a uno a mano.

### Il soggetto da verificare

Un soggetto nato da un'**iscrizione da sé** ha dati che nessun operatore ha guardato: lo dice il
segno `da_verificare`. Finché è acceso il soggetto **non riceve né documenti fiscali né merce**: la
fattura non si emette (`E_FATTURA_SOGGETTO_DA_VERIFICARE`), la bolla non si emette
(`E_DDT_SOGGETTO_DA_VERIFICARE`) e la ricevuta dello shop non nasce
(`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`). Vale per il privato e per la partita IVA. L'ordine invece si
accetta, anche quello che il cliente conferma da sé nel [negozio dell'area clienti](/guide/negozio-area-clienti):
le bozze e il lavoro vanno avanti, si fermano la consegna e il documento fiscale. Che cosa ferma ogni
freno, e su quale conto guarda, lo dice la nota
[Il soggetto da verificare](../dbzero/anagrafiche/_soggetto-da-verificare.md). Il cruscotto della
competenza lo dice prima del giro: la riga del documento da emettere porta il segno del soggetto,
non si prende, e un pulsante porta alla scheda del soggetto da verificare ([Cruscotti fatturazione](/guide/cruscotti-fatturazione), «Quando qualcosa si ferma»).

Il segno lo accende solo la nascita del soggetto da una domanda d'iscrizione, alla conferma col link
o all'approvazione dell'operatore, e lo spegne solo la verifica, [anagrafiche.fn_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_verifica_soggetto). Ogni
altra scrittura che lo cambia è rifiutata (`E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO`), anche il salvataggio
del form; un salvataggio che lo riscrive com'era passa. I soggetti che crea l'operatore nascono
verificati.

La verifica la fa un operatore col livello `TUTTO` sul cliente, e solo se la sua azienda ha un conto
del soggetto: lo verifica l'azienda che lo serve (`E_SOGGETTO_VERIFICA_FUORI_AZIENDA`). Un soggetto che
nessuna azienda serve, perché non ha ancora un conto, lo verifica il SUPER_ADMIN; quando un'azienda lo
serve, la regola vale anche per lui. La stessa
regola la legge il gestionale da
[anagrafiche.fn_check_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_check_verifica_soggetto),
per proporre o nascondere il gesto. Quando un operatore crea un cliente su un soggetto da
verificare, il gestionale gli propone la verifica, ma resta un gesto suo. Verificare un soggetto già
verificato non cambia niente. Chi l'ha verificato e quando lo dice lo storico dei soggetti.

Approvare una domanda d'iscrizione non verifica il soggetto: sono due gesti. Una nuova domanda su un
soggetto ancora da verificare non si aggancia da sola: passa dall'operatore.

### Il cambio di natura

Un soggetto può cambiare natura, ma **solo dentro la sua macro-tipologia**: una ditta
individuale può diventare un privato, una società di persone una società di capitali; una
società non diventa un ente, né una persona fisica una società
(`E_CAMBIO_NATURA_ALTRA_MACRO_TIPOLOGIA`).

Dentro la macro-tipologia, il cambio è rifiutato finché resta qualcosa che la natura nuova non
ammette. I motivi li elenca, tutti e in ordine,
[anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto),
e il guard sul soggetto solleva il primo:

* l'identità fiscale cambia (la natura nuova ha la partita IVA e la vecchia no, o il contrario)
  e il soggetto compare già in un documento, in qualunque ruolo;
* la partita IVA è compilata e la natura nuova non ne ha;
* un flag del regime PA è acceso e la natura nuova non lo ammette;
* ci sono titoli IVA vigenti che la natura nuova non ammette;
* ci sono dati societari e la natura nuova li vieta;
* ci sono indirizzi, del soggetto o dei suoi ruoli, di un tipo che la natura nuova non ammette;
* il soggetto ha un ruolo, acceso o spento, che la natura nuova non ammette
  (`E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`): la ditta individuale che è reseller non diventa privato.

Documenti, titoli, indirizzi e ruolo cliente di un'altra azienda, che chi agisce non vede, fermano il cambio allo stesso modo, ma con un
motivo generico: la modifica non è possibile dal suo profilo, e la chiede a un amministratore
(`E_MODIFICA_RISERVATA_AMMINISTRATORE`). Il SUPER_ADMIN legge il motivo completo. La regola è in
[Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5.

**Il cambio non pulisce niente**: chi cambia natura toglie prima ciò che la natura nuova non
ammette, oppure lo corregge nello stesso salvataggio (la partita IVA e i flag della riga si
giudicano coi valori nuovi). Per la maschera,
[anagrafiche.fn_nature_proponibili_soggetto](/dbzero/anagrafiche/funzioni/fn_nature_proponibili_soggetto)
restituisce ogni natura col suo esito e i suoi motivi: è la stessa check del guard, quindi la
lista propone ciò che il guard accetta.

Due conseguenze del cambio si giudicano **al COMMIT**, sullo stato finale: la forma giuridica
dei dati societari deve essere ammessa dalla natura nuova
(`E_TIPO_SOGGETTO_FORMA_GIURIDICA_NON_AMMESSA`), e una natura che pretende i dati societari li
deve trovare. Per questo, quando la forma va cambiata insieme alla natura, si cambia **prima la
natura, poi la forma**, nella stessa transazione: la forma nuova si giudica subito, contro la
natura che il soggetto ha in quel momento.

Il cambio di natura rilegge la compatibilità coi ruoli con la stessa regola della nascita del
ruolo (vedi sotto). La matrice guarda la macro-tipologia, che il cambio non tocca; il privato
invece sta dentro la persona fisica, e un ruolo che non lo ammette ferma il cambio.

### I dati societari

I dati societari — forma giuridica, iscrizione al REA, capitale sociale, socio unico,
liquidazione, canale di fatturazione elettronica — sono **al più una riga per soggetto**, e la
natura decide se sono vietati, facoltativi od obbligatori.

Dentro la riga, la **forma giuridica** è obbligatoria e decide il resto:

* deve essere del paese del soggetto (`E_FORMA_GIURIDICA_PAESE`) e ammessa dalla sua natura
  (`E_FORMA_GIURIDICA_NON_AMMESSA_PER_TIPO_SOGGETTO`);
* dice se l'iscrizione al REA e il capitale sociale sono obbligatori, facoltativi o non ammessi.

Il canale di fatturazione elettronica ha la sua coerenza: col canale per codice destinatario
serve il codice SDI, col canale PEC serve la PEC.

L'applicazione **non scrive la tabella**: legge e basta. I dati societari si scrivono coi verbi:

* [anagrafiche.fn_scrivi_dati_societari](/dbzero/anagrafiche/funzioni/fn_scrivi_dati_societari) crea o aggiorna
  la riga **a stato intero**: si passano tutti i campi, e un campo vuoto svuota la colonna. Socio
  unico e liquidazione, se vuoti, prendono il valore proposto dai parametri;
* [anagrafiche.fn_elimina_dati_societari](/dbzero/anagrafiche/funzioni/fn_elimina_dati_societari) toglie la
  riga, e la rifiuta se la natura del soggetto la pretende (`E_DATI_SOCIETARI_NON_ELIMINABILI`).
  [anagrafiche.fn_check_elimina_dati_societari](/dbzero/anagrafiche/funzioni/fn_check_elimina_dati_societari)
  dà lo stesso esito senza scrivere.

Le regole stanno nei trigger della tabella, non nei verbi: il verbo aggiunge solo il controllo
che il soggetto esista. La vista [anagrafiche.vw_dati_societari](/dbzero/anagrafiche/views/vw_dati_societari)
li espone con le descrizioni risolte.

### I titoli IVA ammessi dalla natura

Il soggetto influisce sull'IVA di una riga **solo attraverso un titolo IVA**: una
dichiarazione d'intento, un'agevolazione, registrata in
[anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva). Il titolo
appartiene al soggetto ma si presenta a **un emittente preciso**: lo stesso esportatore abituale
che compra da due emittenti ha due titoli, con due plafond.

Un titolo **vigente** (attivo e valido almeno fino a oggi) deve essere di un tipo che la natura
del soggetto ammette (`E_TITOLO_IVA_NON_AMMESSO_PER_TIPO_SOGGETTO`). La matrice è
[config.tipi_titolo_iva_tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_titolo_iva_tipi_soggetto_dettaglio),
ed è chiusa: un tipo senza riga per la natura non è ammesso. Il privato non ne ammette nessuno:
i titoli IVA sono di un soggetto IVA, ditta individuale compresa. Un titolo chiuso o scaduto non si
giudica, perché non cambia più nessuna aliquota. Come il titolo entra nella riga di un
documento lo spiega [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga).

---

## I ruoli

### Il catalogo

[config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) elenca i ruoli. Ogni ruolo ha un `codice`
(per esempio `CLIENTE`) e un `codice_interno` (per esempio `CL`), che è quello con cui il codice
del database e i verbi nominano il ruolo. Il codice interno non si cambia.

Alcuni ruoli hanno una **specializzazione**, una tabella coi dati che servono solo a loro; gli
altri vivono del solo collegamento e delle tabelle trasversali:

| Ruolo (codice interno) | Specializzazione | Righe per ruolo assegnato |
| --- | --- | --- |
| Cliente (`CL`) | `anagrafiche.clienti` | **una per billing account** |
| Fornitore (`FO`) | `anagrafiche.fornitori` | **una per azienda** |
| Gestore (`GE`) | `anagrafiche.gestori` | una |
| Emittente fiscale (`EF`) | `anagrafiche.emittenti_fiscali` | una |
| Reseller (`RE`) | `anagrafiche.resellers` | **una per azienda** |
| Vettore (`VT`) | `anagrafiche.vettori` | una |
| Payment service provider (`PSP`) | `anagrafiche.psp` | una |
| Risorsa umana (`RIS_UMANA`) | `anagrafiche.risorse_umane` | una |
| Istituto di credito (`BANK_B`) | `anagrafiche.bank_branches` | una per filiale |

Venditore (`VE`), Distributore (`DI`) e Processo automatico (`PROC_AUTO`) non hanno una
specializzazione. Ogni specializzazione controlla che il ruolo a cui si aggancia sia del tipo
giusto.

**Il ruolo di una specializzazione non si sposta.** Cliente, emittente, fornitore, vettore, gestore,
PSP, reseller e risorsa umana appartengono per sempre al ruolo, e quindi al soggetto, su cui sono
nati: un fornitore creato sul soggetto sbagliato si spegne e se ne crea uno sul soggetto giusto.
Spostarlo porterebbe sotto un altro soggetto la sua storia (bolle, canali d'incasso, ordini, i
clienti portati da un reseller). Il cliente e l'emittente hanno il loro messaggio, le altre sei uno
comune.

**Dove un documento nomina un ruolo, nomina la specializzazione quando conta il tipo.** Il vettore
di una bolla è un vettore vero, non un ruolo qualunque: la bolla punta ad `anagrafiche.vettori`.

⚠️ **Il cliente è l'eccezione da ricordare.** Un cliente non è «la persona come cliente», ma
**una sua fornitura**: un soggetto con un solo ruolo CLIENTE può avere il gas a casa e la luce
in ufficio, cioè due billing account e due clienti, tutti sullo stesso ruolo. La regola è **un
cliente per ogni billing account** (vedi [Generazione di un Cliente](/guide/generazione-cliente)).

**Il fornitore è di un'azienda.** Due aziende che comprano dallo stesso soggetto hanno un ruolo FO solo e due righe in
`anagrafiche.fornitori`: codice, stato, condizioni di pagamento e qualifica sono di ciascuna. La riga nasce per
l'azienda di chi la crea e non la cambia più; la vede l'operatore di quell'azienda, e il fornitore, dal portale, vede
tutte le sue. Contatti, indirizzi e conti restano del ruolo, comuni alle due aziende.

**Il reseller è di un'azienda.** Lo stesso rivenditore che lavora con due aziende ha un ruolo RE solo
e due righe in `anagrafiche.resellers`, una per azienda, ciascuna col suo codice e il suo ritiro. La
riga nasce per l'azienda di chi la crea e non la cambia più; la vede l'operatore di quell'azienda, e
la prende solo un billing account di quell'azienda. Il soggetto e il ruolo restano senza azienda: è la
riga del reseller a portarla.

### Il collegamento soggetto ↔ ruolo

[anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) è il **ponte** fra
l'identità e il ruolo: una riga dice «questo soggetto ricopre il ruolo X».

* Un soggetto ha **al più un ruolo per tipo**.
* Il soggetto e il tipo di un ruolo **non si cambiano** (`E_SOGGETTO_RUOLO_SOGGETTO_IMMUTABILE`,
  `E_SOGGETTO_RUOLO_TIPO_IMMUTABILE`): un ruolo è «questo soggetto, questo tipo». Quello sbagliato
  si toglie e si mette quello giusto.
* La riga non ha date né un suo `attivo`: il ruolo c'è o non c'è. Le date, dove servono, stanno
  nella specializzazione o nei legami.
* Un ruolo nasce solo su un soggetto attivo: il controllo è al COMMIT. E un soggetto con un ruolo
  **acceso** non si spegne (vedi [Lo spegnimento del soggetto](#lo-spegnimento-del-soggetto)).

### Il ruolo acceso, e il ruolo che si sceglie per il nuovo

Il ruolo non si accende e non si spegne da solo: lo fa la sua specializzazione. Un ruolo è
**acceso** quando il suo tipo non ha una specializzazione con una riga per ruolo, oppure quando la
sua riga c'è ed è accesa. Un ruolo vettore senza la riga del vettore non è acceso. Il gestore non ha
interruttore: è acceso se la riga c'è. Il soggetto non conta: un ruolo acceso ha sempre il soggetto
acceso, perché il soggetto non si spegne coi ruoli accesi e una specializzazione non si accende su un
soggetto spento.

Il fornitore e il reseller hanno una riga per azienda: il loro ruolo è acceso finché una riga lo è.

Il ruolo **si sceglie per il nuovo** quando è acceso e la sua specializzazione non è ritirata. Il
ritiro ce l'hanno l'emittente e il reseller: un'azienda ritirata resta accesa (incassa, rettifica), ma
non si propone per un rapporto nuovo; un reseller ritirato resta sui billing account che lo hanno, ma
non entra in uno nuovo (vedi [Generazione di un Cliente](/guide/generazione-cliente)). Il reseller si
ritira azienda per azienda: il ruolo RE è acceso finché una sua riga lo è, e ritirato quando lo sono
tutte le righe accese.

Il cliente e l'istituto di credito hanno più righe per ruolo: lo stato è del singolo cliente o della
singola filiale, e il ruolo conta acceso come venditore, distributore e processo automatico, che
nessun interruttore spegne. Lo stato del fornitore che blocca gli ordini non rende il ruolo spento:
dice se si ordina.

Le due risposte, ruolo per ruolo, le dà una vista sola,
[anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato): la
leggono i picker dei ruoli che il database vuole accesi (il vettore della bolla, il PSP del canale
d'incasso: propongono solo i ruoli che si scelgono per il nuovo) e i controlli che ne vogliono uno
acceso (il legame di un ruolo con un conto, vedi [Gestione dei conti bancari](/guide/gestione-conti-bancari)).
Gli altri picker di un ruolo (il contesto della pratica, destinatario e mittente della bolla) non
la leggono: lì il database non chiede un ruolo acceso.

### Come nasce una specializzazione

Fornitore, vettore, PSP e reseller nascono allo stesso modo: si sceglie un soggetto **esistente** e gli si danno, in
un'operazione sola, il ruolo e la riga della specializzazione, col contatto e gli indirizzi del ruolo. Se il soggetto
ha già il ruolo senza la riga, il ruolo si riusa: per il fornitore e il reseller anche quando la riga c'è per un'altra
azienda, perché nascono per l'azienda di chi li crea. Chi non lavora su un'azienda non li crea
(`E_EMITTENTE_NON_RISOLTO`). Il soggetto nuovo nasce prima, dalla sua schermata. Ogni
specializzazione ha la sua madre
([anagrafiche.fn_crea_fornitore](/dbzero/anagrafiche/funzioni/fn_crea_fornitore),
[anagrafiche.fn_crea_vettore](/dbzero/anagrafiche/funzioni/fn_crea_vettore),
[anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp),
[anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller)), che dice quali campi ammette e che cosa decide
lei (il fornitore nasce «in verifica»). I passi li fa un solo building block,
[anagrafiche.fn_crea_specializzazione_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_specializzazione_ruolo).

* La specializzazione nasce **accesa**: si spegne dopo.
* Gli indirizzi obbligatori sono quelli del catalogo del ruolo, sulla natura del soggetto: si copiano dal primo
  indirizzo passato, e la completezza si controlla alla conferma.
* Serve `TUTTO` sulla specializzazione, sul contatto e sull'indirizzo, come per il soggetto e per il cliente.
* La natura che il ruolo non ammette, la seconda riga sullo stesso ruolo (per fornitore e reseller, sullo stesso ruolo
  e la stessa azienda) e il codice già usato si rifiutano con i
  vincoli che ci sono già.

Vettori e PSP hanno ciascuno la sua lista: i vettori fra le anagrafiche, accanto ai fornitori
([anagrafiche.vw_vettori_dettaglio](/dbzero/anagrafiche/views/vw_vettori_dettaglio)), i PSP fra i pagamenti, accanto
ai canali d'incasso che li usano ([anagrafiche.vw_psp_dettaglio](/dbzero/anagrafiche/views/vw_psp_dettaglio)).
Anche i reseller hanno la loro lista fra le anagrafiche, con una riga per azienda e la colonna dell'azienda che le
distingue ([anagrafiche.vw_resellers_dettaglio](/dbzero/anagrafiche/views/vw_resellers_dettaglio)). Il nuovo
reseller nasce per l'azienda su cui si lavora, che il drawer mostra: chi non ne ha scelta una non lo crea. In
modifica si ritira con una data accanto all'interruttore «Attivo», come le altre anagrafiche che si ritirano.

Specializzazioni, contatti, indirizzi, conti bancari e identità digitali si agganciano a
`soggetti_ruoli.id`: da qualunque dato di ruolo si risale al soggetto con un passaggio. Il
ruolo di un soggetto si ottiene, creandolo se manca, con
[script.fn_get_or_create_soggetto_ruolo](/dbzero/script/funzioni/fn_get_or_create_soggetto_ruolo).

I soggetti usano un UUID come chiave, perché sono entità che possono passare fra sistemi
(import, export, API); ruoli e specializzazioni usano un BIGINT, interno al database.

### La compatibilità natura ↔ ruolo

**Prima la natura, poi i ruoli.** Un soggetto senza natura non riceve nessun ruolo
(`E_RUOLO_NATURA_TIPO_DET_NULL`), nemmeno uno aperto a tutte le nature: lo dice il flag
`natura_richiesta` di [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli), acceso su ogni ruolo
che nasce. È spento solo per il processo automatico (`PROC_AUTO`): il suo soggetto non è
un'anagrafica, e non ha partita IVA né codice fiscale da dare a una natura.

E non ogni ruolo si assegna a ogni natura. Due cose lo dicono:

* la matrice [config.tipi_ruoli_nature_ammesse](/dbzero/config/tabelle/tipi_ruoli_nature_ammesse)
  dice, per ogni ruolo, quali **macro-tipologie** lo possono ricoprire;
* il flag `privato_ammesso` di [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) dice se il
  ruolo si dà a un **privato**, la persona fisica senza partita IVA
  ([anagrafiche.fn_natura_e_privato](/dbzero/anagrafiche/funzioni/fn_natura_e_privato)). Il
  reseller non lo ammette: è un'attività, e la ditta individuale sì.

Le compone una funzione sola,
[anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo),
che per un ruolo e un giorno dà ogni natura di dettaglio con il suo esito. La matrice la legge, per lei,
[anagrafiche.fn_nature_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_ammesse_per_ruolo).
[anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa](/dbzero/anagrafiche/funzioni/trgfn_soggetti_ruoli_guard_natura_ammessa)
la chiede quando il ruolo nasce, da qualunque strada (`E_RUOLO_NATURA_NON_AMMESSA`, col ruolo e la
natura di dettaglio nella frase); il cambio di natura la chiede per ogni ruolo del soggetto
(`E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`); la chiede anche chi propone le nature prima che il ruolo
esista: la domanda d'iscrizione da sé giudica la natura dichiarata per il ruolo cliente
([Architettura Multi-Face Auth](/guide/architettura-multi-face-auth)), e il modulo propone solo le
nature che la funzione ammette.

* Una riga della matrice vale se è attiva e valida alla data operativa.
* Un ruolo **senza nessuna riga** nella matrice è aperto a ogni macro-tipologia. Basta una riga,
  anche spenta o scaduta, perché non lo sia più: un ruolo con le righe tutte spente non
  ammette nessuna natura.
* Il flag del privato si compone con la matrice: un ruolo che non ammette il privato e non ha righe
  ammette ogni natura tranne il privato.
* Una configurazione cambiata non tocca i ruoli che esistono: vale quando il ruolo nasce e quando
  la natura cambia.

---

### 5b. Identificazione canonica di un ruolo specializzato — PK reale vs `soggetto_ruolo_id`

Un ruolo specializzato (cliente, fornitore, emittente fiscale, reseller, …) ha **due
identificatori validi**, e convivono per disegno:

| Identificatore | Esempio | Che cosa indica |
| --- | --- | --- |
| **PK reale** della specializzazione | `emittenti_fiscali.id`, `fornitori.id` | l'entità di ruolo, con i suoi attributi (`attivo`, il codice, …) |
| **`soggetto_ruolo_id`** (SR id) | `emittenti_fiscali.soggetto_ruolo_id` | il soggetto in quel ruolo: un passaggio solo fino a `soggetti` |

Una tabella che riferisce un ruolo specializzato sceglie una delle due colonne, e il nome lo
dice: `<ruolo>_soggetto_ruolo_id` (o `soggetto_ruolo_id`) per lo SR id, `<ruolo>_fiscale_id` o
`<ruolo>_id` per la PK reale. La scheda di ogni tabella mostra a che cosa punta la sua FK.

* **SR id**: lo usano le tabelle che hanno bisogno del soggetto — fatture, commesse, listini,
  registri e lotti di fatturazione, scritture contabili, il legame fra un billing account e il
  suo emittente — e le ricerche che arrivano a `soggetti` con un join solo.
* **PK reale**: la usano le tabelle che parlano dell'entità di ruolo — il perimetro degli
  emittenti di un utente (`config.user_emittenti_fiscali`), gli override dei parametri, i
  titoli IVA, e i documenti che prendono l'emittente di lavoro di chi li crea: preventivi,
  offerte, contratti, ordini, DDT, resi.

Le due forme sono intenzionali: un lavoro che le unifica su una sola non è richiesto, e costa
più di quanto risolve. Dove serve passare dall'una all'altra:

| Funzione | Restituisce |
| --- | --- |
| [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) | l'emittente di un billing account come **SR id**, nonostante il nome |
| [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) | lo stesso emittente come **PK reale** |
| [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) | gli emittenti nel perimetro di un utente, come PK reali |
| [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) | gli stessi, come SR id |

Le due funzioni di perimetro hanno la stessa semantica: la versione SR traduce la versione PK, e
i guard (nessuna identità operatore, super admin, lista degli emittenti) stanno in un posto solo.

Nelle policy RLS il perimetro dell'operatore si legge di regola **per PK reale**, anche sulle
tabelle che portano lo SR id: fatture, commesse e listini traducono la loro colonna con
[script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id),
e gli ordini confrontano la loro `emittente_fiscale_id`. La versione SR la usano solo le policy
della famiglia del billing account: billing account, clienti, dati precontrattuali e consumi, che
chiedono l'emittente del conto come SR id, e identità digitali, iscrizioni, fornitori e reseller, che portano
l'emittente come SR id in colonna.

---

### ⭐ Il soggetto non ha un emittente fiscale

L'emittente fiscale **non è un attributo del soggetto**. Non c'è su `soggetti`, né su
`soggetti_ruoli`, né su `clienti`, né su `billing_account`, né su `istanze_utilities`.

Chi porta l'emittente è il **billing account**: ne ha esattamente uno, sempre, il collegamento in
[anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account).
Il collegamento nasce col billing account, con l'emittente di chi lo crea o, senza, con
l'emittente predefinito dell'installazione; l'emittente predefinito decide solo i billing account
che nasceranno, e spostarlo non cambia l'emittente di nessun cliente. Come nasce il collegamento,
e quando un billing account non può cambiare emittente, lo spiega
[Generazione di un Cliente](/guide/generazione-cliente).

Il soggetto tocca un emittente solo **attraverso qualcosa**: i suoi billing account, oppure un
suo titolo IVA, che è presentato a un emittente preciso. Le altre tabelle di `anagrafiche` che
nominano un emittente parlano dell'emittente stesso, non del soggetto:
`emittenti_fiscali_utilities` (le regole dell'emittente per utility),
`categorie_clienti_listini` (il listino di una categoria presso un emittente), `fornitori` e `resellers`
(il fornitore e il reseller di un'azienda: lo stesso soggetto ha una riga per ogni azienda con cui lavora).

⭐ **Contatti, indirizzi e conti bancari di un ruolo seguono il ruolo.** Chi non vede il cliente non
ne vede né ne scrive i figli: la risposta è «Ruolo non trovato.», la stessa di un ruolo che non
esiste. Il ruolo cliente si vede quando è visibile **un suo billing account**, anche prima che il
cliente nasca (la fase del preventivo); gli altri ruoli si vedono da ogni emittente.

L'**etichetta** del ruolo nella lista e nella scheda dei soggetti è più stretta: «Fornitore» e «Reseller», come
«Cliente», compaiono solo a chi vede una riga di quel soggetto per una sua azienda. Così un'azienda non viene a sapere
da chi compra un'altra. Chi crea un fornitore o un reseller che lo è già per un'altra azienda trova però il ruolo coi suoi
indirizzi, che sono comuni: il drawer lo dice e non li chiede.

La regola la tiene anche il database, con le policy delle tre tabelle; per un ruolo solo la dice
[script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro). ⚠️ Un ruolo che non si vede **non è** un
ruolo vuoto: chi cerca un indirizzo, un contatto o un conto riceve un errore, mai quello del soggetto al suo posto.
Restano visibili a tutti i dati del soggetto e l'elenco dei conti bancari: la regola nasconde di chi è un conto, non
che il conto esista.

Come nasce un emittente (il ruolo `EF` di un soggetto con partita IVA, la sigla, il regime
fiscale) e come gli si assegnano gli operatori lo spiega [Gli emittenti fiscali](/guide/emittenti-fiscali).

#### Cosa ne segue, in pratica

* **un soggetto può essere cliente di più emittenti**, ed è legittimo: sono alberi di billing
  account separati;
* la regola che il database presidia **non** è «un soggetto sta sotto un solo emittente», che
  sarebbe falsa. È «un albero di billing account non attraversa due emittenti»
  ([anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente));
* ⚠️ **quando si mostra «l'emittente» accanto a un soggetto**, si mostra una **relazione**, non
  un attributo. Se il soggetto ne tocca due, i valori sono due: l'etichetta lo dice («emittenti
  presso cui è cliente»), e la riga **non** si duplica per emittente, perché cambierebbe il
  significato di un conteggio di soggetti;
* l'emittente è un dato pulito per riga al livello del **rapporto**: ogni cliente ha un billing
  account, quindi un emittente solo.

---

### Il ponte verso l'account utente

Non tutte le coppie soggetto-ruolo accedono al software. Quando serve — un operatore interno, il
cliente che entra dalla porta di un'azienda, il fornitore che entra dal suo portale — il
ruolo riceve una **identità digitale**:
[anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) lega un
soggetto-ruolo a un account e dice con quale **veste** quella persona entra nel sistema
(`ruolo_applicativo`).

L'identità digitale appartiene al **ruolo**, non al soggetto. Un'azienda che è cliente e
fornitore può avere una veste cliente e una per il portale fornitori; un soggetto può essere,
con lo stesso account, operatore interno e cliente, perché le vesti convivono. La veste del
cliente porta anche l'**azienda** che concede l'accesso: chi è cliente di due aziende ha una
veste su ciascuna, e ognuna vede i conti del suo ruolo con quell'azienda.

Due cose che questo ponte **non** cambia nel modello anagrafico:

* **nessun attributo nuovo sul soggetto o sul ruolo**: l'accesso è un ponte in più, non una
  proprietà dell'anagrafica;
* **il vincolo «persona fisica pura» non è generale**: riguarda la sola veste `OPERATORE` di una
  persona — la persona interna, sul ruolo `RIS_UMANA`, con codice fiscale e nessuna partita
  IVA. Un soggetto persona giuridica può avere l'account del suo portale; un processo
  automatico ha una veste operatore **tecnica**, sul ruolo `PROC_AUTO`.

> Per il modello completo — vesti, profili di accesso, il perimetro del cliente e del fornitore —
> vedi [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth).
> Per il ciclo di vita di un operatore vedi [Risorse Umane e Accessi](/guide/risorse-umane-e-accessi).

---

## Contatti, indirizzi e conti: due livelli

Contatti, indirizzi e conti bancari hanno due livelli, il **soggetto** e il **ruolo**, e il
livello del ruolo permette di tenere separati gli usi dello stesso soggetto: l'email della
contabilità fornitori non è quella degli ordini cliente.

* **Contatti** — ogni contatto è del soggetto, e può indicare un ruolo (e un'istanza) come
  contesto. Il soggetto deve avere almeno un contatto, al COMMIT. Le regole del contatto
  predefinito sono in [Gestione dei Contatti](/guide/gestione-dei-contatti).
* **Indirizzi** — quelli del soggetto (`indirizzi_soggetti`) e quelli del ruolo (`indirizzi`).
  La natura dice quali tipi sono ammessi e quali obbligatori per il soggetto, il tipo di ruolo
  quali per il ruolo; gli obbligatori si controllano al COMMIT. Vedi
  [Gestione degli Indirizzi](/guide/gestione-degli-indirizzi).
* **Conti bancari** — il conto (l'IBAN) è un'entità sua, in `conti_bancari`, e si **lega** al
  soggetto ([anagrafiche.soggetti_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_conti_bancari))
  o al ruolo ([anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari),
  anche per una singola istanza), con un uso, un predefinito e un periodo. Quando si cerca il
  conto di un ruolo, il legame del ruolo vince su quello del soggetto. Un conto d'incasso si
  lega a un soggetto solo, e a un ruolo solo. Vedi [Gestione Conti Bancari](/guide/gestione-conti-bancari).

Contatto, indirizzo e conto bancario sono tre oggetti con un **livello di accesso proprio**, lo stesso da
qualunque scheda: il soggetto e i ruoli li raggruppano, non li limitano. La scheda di un soggetto non mostra
quelli che per chi legge sono bloccati. Vedi [Permessi §4.3](/guide/architettura-permessi-e-autorizzazioni).

### L'immagine del soggetto

Un soggetto può avere **un'immagine**: il logo se è un'azienda, la foto se è una persona. È del soggetto, non del ruolo,
quindi è una sola e comune a tutte le aziende. Chi non ce l'ha si mostra col nome o con le iniziali.

Si carica dalla scheda del soggetto, in formato PNG, JPEG o WebP, e vale subito, senza premere «Salva». Il file si
conserva rimpicciolito e **senza i suoi metadati**: la foto di un telefono porta scritto dove è stata scattata.

| Chi agisce | Che cosa può cambiare |
| --- | --- |
| il super admin | ogni immagine |
| un operatore | la **propria** foto, anche senza permessi sui soggetti |
| chi può modificare i soggetti | l'immagine di ogni soggetto, tranne il logo di un'azienda emittente che non è la sua |

L'eccezione sul logo c'è perché il soggetto è comune: senza, l'operatore di un'azienda cambierebbe il logo che gli utenti
di un'altra vedono in ogni pagina. L'operatore **vede** tutte le immagini; il cliente che entra dalla porta di un'azienda
vede la propria e il logo di quell'azienda.

Il logo che finisce sulle **stampe** è un'altra cosa: sta fra le risorse dei modelli, dove un file non cambia mai. Vedi
[Documenti e stampe](/guide/documenti-e-stampe).

---

## Quando si controlla: subito o al COMMIT

I controlli dell'area sono trigger sulle tabelle, e sono di due specie. L'elenco completo, col
momento e l'ordine di ciascuno, è nella sezione dei trigger di ogni scheda
([soggetti](/dbzero/anagrafiche/tabelle/soggetti), [soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli),
[dati_societari](/dbzero/anagrafiche/tabelle/dati_societari),
[soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva)).

**Subito**, sulla riga che si scrive, si giudica ciò che la riga dice di sé:

* sul soggetto: prima il blocco dell'identificativo fiscale (codice fiscale, partita IVA, paese),
  poi presenza e formato di codice fiscale e partita IVA, sesso, regime PA, blocco del codice,
  cambio di natura, e dopo tutti la coerenza del codice fiscale coi dati della persona (un codice
  malformato si dice malformato, non incoerente);
* sui dati societari: la natura li ammette (alla nascita della riga, per primo), la forma
  giuridica c'è ed è del paese e della natura, REA e
  capitale come la forma li vuole, il canale di fatturazione elettronica;
* sul ruolo: la natura ammette il ruolo, il soggetto e il tipo non si cambiano;
* sul titolo IVA: la natura ammette il tipo.

**Al COMMIT** si giudica ciò che può arrivare dopo, nella stessa transazione:

* la natura che pretende i dati societari li trova (`E_DATI_SOCIETARI_REQUIRED_MANCANTI`);
* il soggetto ha almeno un contatto, e gli indirizzi obbligatori suoi e dei suoi ruoli;
* dopo un cambio di natura o di paese, la forma giuridica è ancora ammessa e del paese giusto;
* ruoli e titoli IVA attivi si appoggiano a un soggetto attivo.

Ne segue l'**ordine** delle scritture: il soggetto si scrive per primo, perché le righe figlie
lo riferiscono e i loro controlli lo leggono subito; dati societari, contatti, indirizzi e ruoli
vengono dopo, nella stessa transazione, e ciò che è obbligatorio deve esserci al COMMIT. I verbi
di creazione rispettano questo ordine da soli.

### Lo spegnimento del soggetto

Il soggetto è un censimento di pochi dati anagrafici: il «non più» di un rapporto si dice sul
**ruolo** (il fornitore spento, il cliente con il suo stato e la sua data di fine attività), non
sul soggetto. Il soggetto si spegne (`attivo = false`) quando non ha più niente di acceso: spento,
non entra in niente di nuovo e resta leggibile.

* **Lo fermano i ruoli accesi**, di qualunque tipo, come li dice
  [anagrafiche.vw_soggetti_ruoli_stato](/dbzero/anagrafiche/views/vw_soggetti_ruoli_stato)
  (`E_SOGGETTO_RUOLI_ACCESI`, con quanti e quali). Il ruolo con un interruttore (fornitore, azienda,
  reseller, vettore, PSP, risorsa umana) si spegne prima. Il controllo vede i ruoli di tutte le
  aziende: il fornitore o il reseller acceso presso un'altra azienda ferma anche l'operatore che non lo vede,
  che però non legge quale ruolo sia (`E_MODIFICA_RISERVATA_AMMINISTRATORE`).
* **Lo fermano anche** le risorse umane attive e, finché esistono, le istanze e le pratiche, anche
  cessate o chiuse.
* **Non lo fermano le sue parti**: contatti, dati societari, indirizzi, legami dei conti. Restano
  col soggetto spento e restano modificabili: si corregge il telefono di un ex fornitore.
* **I titoli IVA attivi lo fermano**, e un titolo IVA non si accende su un soggetto spento.
* **Una specializzazione non si accende su un soggetto spento** (`E_RUOLO_SOGGETTO_SPENTO`), e un
  ruolo nuovo non nasce su di lui: si riaccende prima il soggetto, poi il ruolo.
* Spegnere o riaccendere il soggetto riallinea le credenziali delle vesti dei suoi ruoli (vedi
  [Risorse umane e accessi](/guide/risorse-umane-e-accessi)).
* **L'interfaccia non spegne il soggetto**: il drawer del soggetto non ha il comando, e nessun
  endpoint scrive `attivo`. Si spengono i ruoli, ciascuno dalla sua scheda.

⚠️ **Il limite, voluto.** Il cliente, l'istituto di credito, il venditore, il distributore, il
processo automatico e il gestore non hanno un interruttore: restano accesi finché esistono, e un
ruolo nominato da un documento non si cancella. Il soggetto che ha avuto uno di questi ruoli, o
un'istanza o una pratica, non si spegne mai: un ex cliente resta un soggetto acceso col cliente
chiuso, un agente nominato da un ordine resta acceso.

---

## Esempi pratici

### Caso 1 — Persona fisica, solo cliente

Mario Rossi è un privato che diventa cliente gas:

* **Soggetto**: Mario Rossi, natura «privato» (persona fisica), nato con `fn_crea_soggetto_pf`;
* codice fiscale obbligatorio, nessuna partita IVA, nessun dato societario, sesso obbligatorio;
* **Ruolo**: CLIENTE, ammesso per le persone fisiche;
* **Cliente**: uno per ogni billing account, con le sue date (vedi [Generazione di un Cliente](/guide/generazione-cliente)).

### Caso 2 — Azienda con due ruoli

ACME S.r.l. è cliente e fornitore:

* **Soggetto**: ACME S.r.l., natura «società di capitali», nato con `fn_crea_soggetto_pg`, che
  riceve nella stessa chiamata i dati societari che la natura pretende (la forma giuridica, e
  REA e capitale come la forma li vuole);
* **Ruoli**: CLIENTE e FORNITORE, due righe in `soggetti_ruoli`;
* contatti, indirizzi e conti si legano a ciascun ruolo separatamente.

### Caso 3 — Un ruolo che la natura non ammette

Il ruolo GESTORE è vincolato alle persone giuridiche: assegnarlo a un privato è rifiutato con
`E_RUOLO_NATURA_NON_AMMESSA`. Allo stesso modo RISORSA UMANA è solo delle persone fisiche, e
il RESELLER non si dà a un privato: una ditta individuale sì.

### Caso 4 — Una ditta individuale che chiude la partita IVA

Una ditta individuale cessa l'attività e torna privato. Il cambio è nella stessa
macro-tipologia, ma la natura nuova non ha partita IVA:

* se la partita IVA resta compilata, il cambio è rifiutato con `E_CAMBIO_NATURA_PIVA_NON_APPLICABILE`;
* se il soggetto compare già in un documento, è rifiutato con `E_CAMBIO_NATURA_CON_DOCUMENTI`:
  l'identità fiscale con cui i documenti sono stati emessi non si riscrive;
* anche i dati societari, i titoli IVA e gli indirizzi che il privato non ammette vanno tolti
  prima;
* se la ditta è un reseller, il cambio è rifiutato con `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`: un
  privato non è reseller, e il ruolo va tolto prima.

`fn_nature_proponibili_soggetto` mostra in anticipo che cosa ferma il cambio.

---

## Diagramma ER

Il nucleo del modello: identità, natura, dati societari e ruoli. Le colonne sono solo quelle che
reggono le relazioni; le altre sono nelle schede.

```mermaid
erDiagram
    tipi_soggetto {
        varchar id PK
        varchar descrizione
    }

    tipi_soggetto_dettaglio {
        bigint id PK
        varchar tipo_soggetto_id FK
        varchar codice_interno
        presenza_policy_enum dati_societari_policy
    }

    forme_giuridiche_tipi_soggetto_dettaglio {
        bigint forma_giuridica_id PK
        bigint tipo_soggetto_dettaglio_id PK
    }

    soggetti {
        uuid id PK
        text codice
        bigint tipo_soggetto_dettaglio_id FK
        integer stato_id FK
        text codice_fiscale
        text partita_iva
        boolean attivo
    }

    dati_societari {
        bigint id PK
        uuid soggetto_id FK
        bigint forma_giuridica_id FK
    }

    tipi_ruoli {
        integer id PK
        varchar codice
        varchar codice_interno
        boolean privato_ammesso
    }

    tipi_ruoli_nature_ammesse {
        bigint id PK
        integer tipo_ruolo_id FK
        varchar tipo_soggetto_id FK
        boolean attivo
    }

    soggetti_ruoli {
        bigint id PK
        uuid soggetto_id FK
        integer tipo_ruolo_id FK
    }

    tipi_soggetto ||--o{ tipi_soggetto_dettaglio : "dettaglia"
    tipi_soggetto_dettaglio ||--o{ forme_giuridiche_tipi_soggetto_dettaglio : "ammette"
    tipi_soggetto_dettaglio |o--o{ soggetti : "classifica"
    tipi_soggetto ||--o{ tipi_ruoli_nature_ammesse : "vincola"
    tipi_ruoli ||--o{ tipi_ruoli_nature_ammesse : "vincola"
    soggetti ||--o| dati_societari : "ha"
    soggetti ||--o{ soggetti_ruoli : "ha ruoli"
    tipi_ruoli ||--o{ soggetti_ruoli : "classifica"
```

Intorno al ruolo: alcune specializzazioni, l'identità digitale, i legami dei conti e i titoli
IVA.

```mermaid
erDiagram
    soggetti {
        uuid id PK
    }

    soggetti_ruoli {
        bigint id PK
        uuid soggetto_id FK
        integer tipo_ruolo_id FK
    }

    clienti {
        bigint id PK
        bigint soggetto_ruolo_id FK
        bigint billing_account_id FK
    }

    fornitori {
        bigint id PK
        bigint soggetto_ruolo_id FK
        bigint emittente_soggetto_ruolo_id FK
    }

    emittenti_fiscali {
        bigint id PK
        bigint soggetto_ruolo_id FK
    }

    bank_branches {
        bigint id PK
        bigint soggetto_ruolo_id FK
    }

    identita_digitali {
        bigint id PK
        bigint soggetto_ruolo_id FK
        integer auth_user_id FK
        ruolo_applicativo ruolo_applicativo
    }

    soggetti_titoli_iva {
        bigint id PK
        uuid soggetto_id FK
        bigint emittente_fiscale_id FK
        bigint tipo_titolo_iva_id FK
    }

    conti_bancari {
        bigint id PK
    }

    soggetti_conti_bancari {
        bigint id PK
        uuid soggetto_id FK
        bigint conto_bancario_id FK
    }

    soggetti_ruoli_conti_bancari {
        bigint id PK
        bigint soggetto_ruolo_id FK
        bigint conto_bancario_id FK
        bigint istanza_utility_id FK
    }

    soggetti ||--o{ soggetti_ruoli : "ha ruoli"
    soggetti_ruoli ||--o{ clienti : "uno per billing account"
    soggetti_ruoli ||--o{ fornitori : "uno per azienda"
    soggetti_ruoli ||--o| emittenti_fiscali : "specializza"
    soggetti_ruoli ||--o{ bank_branches : "una per filiale"
    soggetti_ruoli ||--o{ identita_digitali : "veste"
    soggetti ||--o{ soggetti_titoli_iva : "titolare"
    emittenti_fiscali ||--o{ soggetti_titoli_iva : "destinatario"
    soggetti ||--o{ soggetti_conti_bancari : "lega"
    soggetti_ruoli ||--o{ soggetti_ruoli_conti_bancari : "lega"
    conti_bancari ||--o{ soggetti_conti_bancari : "legato"
    conti_bancari ||--o{ soggetti_ruoli_conti_bancari : "legato"
```

---

{% include-markdown "signature-core.md" %}
