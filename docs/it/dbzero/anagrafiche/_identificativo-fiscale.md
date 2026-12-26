### 🪪 L'identificativo fiscale del soggetto

> **Ultimo aggiornamento**: 23 dicembre 2026

Un soggetto si riconosce dal suo **stato** e dal suo **identificativo fiscale**. La colonna generata
`id_fiscale_univoco_cf_piva` lo ricava da codice fiscale e partita IVA con la regola di un building block,
`script.fn_id_fiscale_univoco_cf_piva`: vale tutti e due, separati da uno
spazio, quando ci sono entrambi e sono diversi; altrimenti quello dei due che c'è. L'indice unico
`uq_soggetto_idstato_id_fiscale_univoco` vieta due soggetti dello stesso stato con lo stesso identificativo.
Un soggetto senza CF e senza P.IVA non ha identificativo, e non urta nessuno.

#### ⭐ L'identificativo è la coppia, non il solo codice fiscale

Con CF e P.IVA diversi la chiave è la coppia: lo stesso codice fiscale può stare su due soggetti che hanno
partite IVA diverse, o su un soggetto con la P.IVA e su un altro senza. È il caso della persona che è anche
titolare di una ditta individuale: il privato e la ditta hanno lo stesso CF e sono due soggetti. Il modello
lo ammette; nessuna regola dice se debba ammetterlo per ogni natura.

Il doppione lo dice **l'indice**, e solo lui. Le due porte di creazione (`anagrafiche.fn_crea_soggetto_pf`
e `anagrafiche.fn_crea_soggetto_pg`) non lo cercano prima: traducono la violazione di quell'indice,
riconosciuta per nome, in `E_ADMIN_CF_DUPLICATO`, con il campo (il codice fiscale per una persona fisica,
la partita IVA per una società che la passa) e la frase «identificativo fiscale». Così la ditta individuale
di chi è già un privato nasce, il doppione vero ha il suo codice, e anche due creazioni concorrenti dello
stesso soggetto ricevono lo stesso rifiuto. Una scrittura diretta che urta l'indice riceve il `23505` del
database.

La conferma di una domanda d'iscrizione cerca il soggetto con la stessa chiave: lo stato e l'identificativo
composti dallo stesso building block della colonna, non il solo codice fiscale. Così il privato e la sua ditta
individuale restano due soggetti anche lì. La ricerca avviene sotto un lucchetto su quella chiave: due conferme
dello stesso codice non creano due soggetti.

#### ⛔ Un identificativo scritto non si cambia

Stato, CF e P.IVA sono la chiave: cambiarli farebbe di un soggetto un altro. Per questo:

* un valore scritto non si cambia e non si svuota;
* un campo vuoto si riempie: l'identità passa da incompleta a completa, e da lì in poi il campo è bloccato;
* riscrivere lo stesso valore non è un cambio;
* l'errore di battitura lo corregge, dentro la **finestra di correzione**, l'operatore col livello `TUTTO`
  sui soggetti (`script.fn_resolve_livello_oggetto` su `anagrafiche.soggetto`); fuori, solo il SUPER_ADMIN;
* svuotare un valore scritto è fuori dalla finestra: lo fa solo il SUPER_ADMIN.

Lo stato non è mai vuoto: lo cambia chi può correggere. Quando cambia, al COMMIT si rilegge anche la forma
giuridica dei dati societari, che è di un paese (`E_FORMA_GIURIDICA_PAESE`). Uno stato portato a vuoto non si
sostituisce con lo stato proposto: lo rifiuta il guard come uno svuotamento, e per il SUPER_ADMIN la colonna
(`NOT NULL`). Lo stato proposto vale solo per chi nasce.

#### La finestra di correzione

La finestra è aperta finché l'identificativo non è uscito dal soggetto. Ne dice i motivi
`anagrafiche.fn_check_correzione_id_fiscale` per chi agisce (vuota per il SUPER_ADMIN). Quando il documento, il conto o
l'azienda è fuori dal suo perimetro il motivo va in coda e diventa generico, `E_MODIFICA_RISERVATA_AMMINISTRATORE`: un operatore
non legge né che cosa ferma la correzione né che c'entra un'altra azienda ([script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro)). I motivi:

1. `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`: un documento fiscale porta l'identificativo
   (`anagrafiche.fn_soggetto_documenti_fiscali_emittenti`, che ne dice anche l'azienda). Una fattura con l'istantanea o col numero, e non in uno
   stato abortivo, dal lato del cliente (il billing account di testata) o da quello dell'azienda che la emette; oppure
   una ricevuta su un billing account del soggetto. Il numero e l'istantanea, non lo stato, sono il discriminante:
   `EMESSA` torna indietro, la bozza che ha copiato l'intestazione no. La famiglia fiscale oggi è solo
   `FATTURA` (`vendite.famiglie_documento.ammette_regole_fiscali`): una famiglia nuova va aggiunta qui.
2. `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA`: il soggetto non è solo dell'azienda di chi corregge (un operatore legge sempre il motivo generico). Le sue aziende
   sono quelle dei suoi billing account (`anagrafiche.fn_aziende_dei_conti_del_soggetto`, lo stesso percorso che legge la
   verifica del soggetto) più quella che il soggetto è, se è un emittente fiscale; ognuna deve stare nel
   perimetro di chi agisce (`script.fn_scope_ef_via`, modo `soggetto_ruolo`). Un billing account senza azienda conta come fuori.
   Un soggetto senza billing account e che non è un'azienda ha la finestra aperta.
3. `E_SOGGETTO_ID_FISCALE_GERARCHIA_CONTI`: un billing account del soggetto è padre o figlio del billing
   account di un altro soggetto. Il legame regge solo sull'identificativo uguale e si giudica quando si scrive
   il billing account: la correzione lo spezzerebbe senza che nessuno lo veda.

La finestra si giudica nel momento della correzione: la correzione e il passo del lotto che copia
l'intestazione nella bozza, se corrono insieme, non si vedono a vicenda. È un limite dichiarato.

Un secondo limite dichiarato: il **secondo padre**. `anagrafiche.fn_check_ba_padre` (`E_PARENT_SECONDO_PADRE`)
vuole un solo billing account padre per cliente e azienda, e «stesso cliente» vuol dire anche due soggetti con
lo stesso `id_fiscale_univoco_cf_piva`; lo giudica quando si scrive il billing account. Una correzione che porta
l'identificativo di un soggetto uguale a quello di un soggetto di un altro stato (l'unicità è per stato),
quando ciascuno ha un billing account padre sulla stessa azienda, lascia due padri dello stesso cliente. La
check della finestra non lo vede, perché guarda il soggetto e non il valore nuovo; vale anche per il
SUPER_ADMIN. La forma che lo chiuderebbe è un controllo sul valore nuovo, nel guard, per chiunque corregga.

#### Dove sta la regola

La regola sta in un posto solo, `anagrafiche.fn_id_fiscale_bloccato(soggetto, valore)`: bloccato se il valore
è scritto, chi agisce non è SUPER_ADMIN, e non ha il livello `TUTTO` o la finestra è chiusa. Senza soggetto
risponde come fuori dalla finestra. Il livello lo legge `anagrafiche.fn_ha_livello_correzione_id_fiscale`
(`TUTTO` sull'oggetto `anagrafiche.soggetto`), la stessa domanda che fa il guard. La regola la leggono in due:

* il guard `anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile`, che rifiuta la scrittura col valore che
  il campo aveva, col campo nel contesto. Per lo svuotamento passa il soggetto vuoto. Quando a bloccare è la
  finestra chiusa, cioè chi agisce ha il livello, parla il primo motivo della check; altrimenti (senza il
  livello, senza utente di sessione, lo svuotamento) `E_SOGGETTO_ID_FISCALE_IMMUTABILE`. Sta in
  fase `a05`: parla prima della presenza e del formato, così a chi svuota una P.IVA scritta dice «non si
  cambia» e non «è obbligatoria»;
* il form, attraverso le tre righe di `dbops.lock_columns_conditional` su `codice_fiscale`, `partita_iva` e
  `stato_id`, che chiamano `anagrafiche.fn_soggetto_id_fiscale_bloccato` (la stessa regola letta sulla riga,
  col soggetto) e che `dbops.fn_non_editable_fields` valuta per dire quali campi spegnere.

Il form spegne così esattamente ciò che il database rifiuta, salvo lo svuotamento, che il form non può
prevedere e che rifiuta il guard. Il registro, da solo, non blocca niente: a bloccare è il guard.

#### ⭐ La forma che il database confronta

Codice fiscale, partita IVA e P.IVA di gruppo si scrivono in **una forma sola**: maiuscole, nessuno spazio,
e un campo vuoto è `NULL`. La regola sta in un building block, `script.fn_identificativo_fiscale_forma`;
la applica il database a ogni scrittura, da qualunque strada arrivi, col trigger
`trg_soggetti_a01_normalize_ins_upd` (`anagrafiche.trgfn_soggetti_normalize`), che gira prima di tutti i
guard. La domanda d'iscrizione (`anagrafiche.iscrizioni`) salva l'identificativo dichiarato nella stessa
forma, e un vincolo lo pretende: alla conferma la chiave si confronta senza normalizzare. Per questo:

* lo stesso CF scritto in minuscolo urta l'indice come quello in maiuscolo;
* riscrivere in minuscolo un CF scritto non è un cambio, e passa anche a chi non può cambiarlo;
* una stringa vuota o di soli spazi è un campo vuoto: la presenza obbligatoria la rifiuta
  (`E_PIVA_OBBLIGATORIA`, `E_CF_OBBLIGATORIO`), e svuotare così un dato scritto è uno svuotamento.

Il formato si giudica quando cambia ciò che giudica (CF, P.IVA, P.IVA di gruppo, stato, natura): un soggetto
con un CF che una configurazione più severa non accetta più resta modificabile negli altri campi. Le regole
del formato scritte oggi sono italiane; uno stato senza validatore passa.
