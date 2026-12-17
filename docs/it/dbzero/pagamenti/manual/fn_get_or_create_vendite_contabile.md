## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_or_create_vendite_contabile`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che trova o crea
> * [pagamenti.vendite_contabili_lotti](/dbzero/pagamenti/tabelle/vendite_contabili_lotti) — il ponte verso il lotto di fatturazione
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto da cui deriva l'emittente
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — l'atto che crea la propria distinta da sé
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — il verbo dell'operatore, che la chiama per la distinta manuale in bozza
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — il giro dei fondi, che la chiama per una distinta `GENERATA` e `VALIDATA`
> * [dbops.fn_pgtap_apri_distinta](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) — la fixture dei test, con la stessa firma
> * [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) — la sede unica che dice di chi è la distinta
> * [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) — chi assegna il codice alla distinta nuova
> * [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) — chi giudica lo stato e la specie della distinta che nasce
> * [pagamenti.trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente) — chi giudica il legame col lotto
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento, che non passa di qui
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — la sistemazione, che non passa di qui
> * [script.trgfn_audit_data_user_generic](/dbzero/script/funzioni/trgfn_audit_data_user_generic) — l'audit da cui prende «chi sta lavorando»

---

### 🎯 Scopo Principale

Trova la distinta contabile in cui mettere degli incassi, o la crea: una per centro,
canale, emittente, data contabile, data di registrazione, stato e origine — e, sul ramo
manuale, per operatore. Se riceve un lotto di fatturazione, cerca fra le distinte di quel
lotto e collega la distinta al lotto.

È costruita per **condividere**: due chiamate con la stessa chiave ottengono la stessa
distinta.

---

### 🔐 Un building block interno, non un verbo

L'applicazione non la esegue. La chiamano funzioni del proprietario, ognuna col suo gesto e il
suo permesso:

* [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — la distinta
  dell'operatore, `MANUALE` in `BOZZA`;
* [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura)
  — la distinta del fondo fattura, `GENERATA` e `VALIDATA`;
* [dbops.fn_pgtap_apri_distinta](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) — la fixture
  dei test.

Gira con i diritti di chi la chiama (`SECURITY INVOKER`): chiamata da una funzione del
proprietario, la row security non la filtra.

---

### ♻️ Che cosa non si riusa mai

In tutti e due i rami, con o senza lotto, la ricerca esclude:

* una **distinta di correzione** (`contabile_corretta_id` valorizzato), che oggi resta solo
  come storia;
* la distinta di un **atto di sistemazione**.

Sono distinte che sono già di qualcosa: senza l'esclusione, il primo incasso digitato a mano
quel giorno, sullo stesso canale e nello stesso stato, finirebbe dentro una di loro.

La distinta del ripensamento non ha bisogno di esclusione: nasce e si registra nello stesso
gesto, ed esce `CHIUSA`, uno stato in cui nessuno la cerca.

---

### ⭐ La distinta manuale è per operatore

Sul ramo manuale la chiave di riuso comprende **chi sta lavorando**. Una distinta `MANUALE` è
il **lotto di lavoro di una persona**, non «tutti gli incassi di lunedì»: due operatori che
inseriscono nello stesso giorno e sullo stesso canale ottengono **due distinte diverse**.

Era stata chiesta una funzione di blocco perché non si pestassero i piedi: con questo
raggruppamento **la contesa non esiste**, e il blocco non si costruisce.

⚠️ Sulle altre due origini l'operatore non entra nella chiave: una distinta `GENERATA` non è
il lotto di lavoro di nessuno, e una `AUTOMATICA` è il file.

ℹ️ «Chi sta lavorando» si legge con la **stessa espressione** con cui il trigger di audit
valorizza `user_insert`. Non è un dettaglio: la chiave di riuso confronta proprio quella
colonna, e se le due divergessero la funzione creerebbe una distinta nuova a ogni riga
inserita, **in silenzio**.

---

### ⭐ L'emittente si sa prima di cercare

L'emittente entra nella chiave di riuso, quindi si risolve **prima** di cercare la distinta,
o la manuale non ritroverebbe mai «quella di prima». Le fonti, in ordine:

1. l'**emittente dato** dal chiamante (l'id dell'emittente fiscale, ciò che backend e
   frontend conoscono);
2. il **lotto**, se c'è: chi passa un lotto sa già di chi è la distinta. Il giro di massa di
   un amministratore su tutti gli emittenti ha lotti di più aziende e una sessione che non
   ne risolve nessuno;
3. la sede unica [fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta):
   il canale, poi l'operatore in sessione, poi il rifiuto parlante.

⚠️ **Un lotto che non c'è non cade sulla sessione.** La distinta del lotto di un altro
nascerebbe di chi agisce, agganciata a un lotto altrui. È un rifiuto tecnico; dalla pipeline
non ci si arriva, ci arriva solo una chiamata a mano.

⭐ Con l'emittente nella chiave anche la distinta generata senza lotto è **una per
emittente**: non raccoglie più i fondi di tutti.

---

### Il codice non si passa

La distinta nuova riceve il numero dal registro del suo emittente, assegnato dal trigger
[trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice):
la funzione non lo compone e non lo passa. Il trigger rispetta un codice fornito solo per le
fixture dei test, e un test presidia che nessuna madre lo usi.

---

### L'origine ha un default onesto

Se il chiamante non dice l'origine, la distinta è `GENERATA`: chi chiama **senza dirlo** è
uno script. ⚠️ Un chiamante che inserisca una distinta manuale dimenticando l'origine la
vedrebbe risultare «prodotta dal sistema»: è il prezzo del default.

Non è l'unica strada per far nascere una distinta: il ripensamento e la sistemazione inseriscono
la propria testata direttamente, perché non devono condividerla.

Vale anche per chi scrive la tabella direttamente, come una fixture di test: la colonna `origine`
ha lo stesso default. Una riga che non la nomina è una distinta `GENERATA`, e ogni regola
riservata alla distinta manuale la rifiuta.

Lo stato e la specie di nascita non li giudica la funzione: li giudica il guard
[trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita).
Una distinta nasce solo in uno stato che il catalogo ammette alla nascita (`BOZZA`,
`VALIDATA`), mai `MANUALE` in uno stato registrabile, e mai `AUTOMATICA`, finché non c'è
l'import che la riempie.

---

### ⛔ Non crea la distinta di una sistemazione

La distinta nata da un atto la crea l'atto stesso, e ne tiene l'id: chiederla qui vorrebbe
dire far nascere la testata **sapendo già di chi sarebbe stata**, il verso opposto a come
funziona il processo. L'unicità *«una distinta per atto»* vive sulla sistemazione. Questa
funzione condivide: due rimborsi nello stesso giorno riuserebbero la stessa testata.

---

### Due specie di rifiuto

* I dati che un **operatore** sceglie in un form — il centro di riscossione e la data
  contabile — hanno un codice di dominio, `E_CONTABILE_DATI_OBBLIGATORI`, e la frase non
  nomina un parametro.
* Tutto il resto difende un'**invariante della chiamata**: un id non positivo, uno stato
  vuoto, un'origine fuori vocabolario, un emittente che non è un emittente fiscale, un lotto
  invisibile. Nessuna interfaccia li produce: li produce solo un chiamante rotto, e il codice
  è tecnico.

---

### Emittente e lotto insieme

Se l'emittente è dato, il lotto non viene letto per risolverlo. Il legame col lotto lo giudica
però il guard
[trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente):
una distinta di un'azienda non si lega al lotto di un'altra.

---

### Codici errore

* `E_CONTABILE_DATI_OBBLIGATORI` — manca il centro di riscossione (o non è positivo), o
  manca la data contabile.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — canale, lotto o emittente non positivi; stato vuoto;
  origine fuori vocabolario; emittente che non è un emittente fiscale; lotto inesistente o
  fuori perimetro.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — lo stato chiesto non è a catalogo o è spento.
* i codici della sede unica dell'emittente (`E_CONTABILE_CANALE_DI_ALTRO_EMITTENTE`,
  `E_CONTABILE_EMITTENTE_OBBLIGATORIO`, `E_CONFIG_MANCANTE`).
* i codici dei trigger della testata e del legame, fra cui `E_CONTABILE_NASCITA_NON_AMMESSA`
  e `E_CONTABILE_LOTTO_ALTRA_AZIENDA`.

---

### Test

* `db/pgtap/pagamenti/test-contabili-origine-e-quadratura.sql` — due operatori aprono due
  distinte manuali, non una.
* `db/pgtap/pagamenti/test-distinta-numerazione-registro-v1.sql` — l'emittente per livelli, e
  il presidio che le madri non passano `codice`.
* `db/pgtap/pagamenti/test-fn-get-or-create-vendite-contabile.sql` — la creazione e il riuso
  con e senza lotto, un solo legame per coppia lotto–distinta, il rifiuto di un centro non
  valido con la frase che nomina il dato, la data mancante, uno stato che il catalogo non ha o
  ha spento.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — la chiave di riuso non prende la
  distinta di una correzione.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione non la esegue.

---

### Note di migrazione

* 2026-08-21 — i rifiuti generici passano ai codici registrati. Lo stesso giorno
  arriva l'origine, e la distinta manuale diventa per operatore.
* 2026-08-22 — sparisce il parametro della compensazione, e con lui il ramo
  di riuso «una testata per atto» e la mutua esclusione col lotto.
* 2026-09-15 — la distinta sa di chi è.
  Nuovo parametro in coda per l'emittente, derivazione dal lotto, emittente nella chiave di
  riuso; il codice smette di venire dal default di colonna. La funzione a otto parametri è
  stata eliminata e ricreata: una sostituzione con parametri diversi affianca un overload, e
  coi default le chiamate diventano ambigue.
* 2026-12-14 — la chiave di riuso esclude le correzioni e le distinte di un atto di
  sistemazione. La funzione diventa un building block interno: l'applicazione perde
  l'esecuzione, e la distinta dell'operatore si apre dal verbo `fn_apri_distinta`.

---

{% include-markdown "signature-core.md" %}
