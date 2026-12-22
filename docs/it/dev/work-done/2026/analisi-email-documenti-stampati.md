# Analisi del modello — La mail del documento stampato: alla controparte, dall'operatore, nell'azienda

## ⏭️ Chi riparte — aggiornato al 2026-12-22: ✅ analisi chiusa

**Riparte: nessuno. L'analisi è chiusa e archiviata il 2026-12-22**, su indicazione di Tid. I giri DB, BE e FE sono
fatti e committati, il collaudo a video e la suite intera sono fatti il 2026-12-22, e il brief DB è chiuso e
archiviato lo stesso giorno. L'analisi non lascia residui suoi: quelli del giro stanno nel registro dei residui
aperti, alla voce del brief DB. Le sorgenti di `acquisti` (§6.4) entrano con la loro stampa, nel cantiere `acquisti`.

⚠️ *Storia, superata dalla riga sopra (2026-12-20):* **Riparte: il team BE/FE, col giro BE (§6.2) e poi il giro FE (§6.3)**, a partire dalle richieste del §7 del [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md), dopo il commit di Tid. Il giro DB è chiuso e applicato il 2026-12-20 (lotti A … H, pgTAP verdi, doc auto-generata rigenerata; `/verifica-db` non fatta, per decisione di Tid; stato in §5-bis del brief), senza decisioni aperte (la D-33 è presa il 2026-12-20: `invia_email` non ha tetto d'area). ⚠️ Il resto del paragrafo è la storia prima del via: la seconda verifica critica del 2026-12-20 (§2.7 del brief) ha aperto le scelte D-28 … D-32 (§3-ter), accolte come proposte lo stesso giorno. Le sue D-15 … D-27 (§3-bis) sono accolte come proposte il 2026-12-20. Il brief DB
del giro 1 è scritto il 2026-12-19; le sue D-11 … D-14 sono accolte come proposte lo stesso giorno, e la verifica
critica dello stesso giorno ne ha corretto una parte e aperto le scelte che restano. Fra queste la regola nuova di
Tid (D-15): nessuno vede le mail di tutte le aziende, nemmeno il super admin; si lavora dentro un'azienda scelta.
Restringe la D-3 di questa analisi (2026-12-20). Le decisioni di modello di questa analisi sono prese il 2026-12-01
(D-0 … D-10, §8). ⚠️ Due punti dell'analisi sono superati da fatti successivi, e il brief li riapre: la funzione da
estendere del §3.1 è ritirata dal 2026-12-03 (D-11), e l'evento del §3.3 nasce all'esito, non alla conferma (D-12).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-0 (tema su tutte le famiglie di documenti), D-1 … D-5~~: accolte il 2026-12-01 | §8 | — |
| 2 | ~~Tid~~ | ~~D-6 … D-10~~: decise il 2026-12-01 (D-6 diversa dalla proposta: destinatari liberi) | §8 | — |
| 3 | ~~Tid~~ | ~~La fusione con il §1 di [brief-be-endpoint-senza-porta](brief-be-endpoint-senza-porta.md)~~: decisa il 2026-12-01; quel brief è chiuso e archiviato, l'outbox aperto all'operatore e l'azione `invia_email` stanno qui | §1.3 | — |
| 4 | sessione DB | ✅ Il brief DB del giro 1, [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) (2026-12-19); D-11 … D-14 accolte lo stesso giorno; verifica critica fatta lo stesso giorno | §6.1 | — |
| 4-bis | Tid | ✅ D-15 … D-27 del brief DB, accolte come proposte (2026-12-20); il via dato lo stesso giorno | brief DB §3-bis | 4 |
| 4-ter | sessione DB | ✅ Il giro DB scritto, applicato da Tid e coi pgTAP verdi (2026-12-20); `/verifica-db` non fatta, per decisione di Tid. Resta il commit | brief DB §5-bis | 4-bis |
| 5 | ✅ team BE/FE | Il giro BE: bozza dal documento, invio con gli allegati della stampa, filtri del registro, porta sull'azione | §6.2 | 4 |
| 6 | ✅ team BE/FE | Il giro FE: la composizione dalla stampa, lo storico nel documento e nella scheda della controparte | §6.3 | 5 |
| 7 | ✅ team BE/FE + doc | Le guide indietro (§7), nello stesso giro che costruisce | §7 | 4, 5, 6 |
| 8 | ✅ Tid | Il collaudo a video (2026-12-22) | — | 6 |
| 9 | ✅ Tid | La chiusura e l'archiviazione di questa analisi (2026-12-22) | — | 8 |

**Decisioni aperte di Tid:** nessuna. Presa il 2026-12-20 la D-33 del brief DB (§5-bis.3): `invia_email` non ha tetto d'area, e un minimo d'area `BLOCCATO` dichiara un'azione senza tetto. Prese il 2026-12-20 le D-28 … D-32 del brief DB (§3-ter): una mail fallita la
riprova il job, la copia degli allegati sul registro solo alla conferma, `invia_email` senza il tetto d'area, il
super admin senza azienda scelta non ha mail, il testo lo rende il BE. La D-15 del brief DB (2026-12-20) restringe la D-3 di qui all'azienda scelta.
**Da committare:** questa testata insieme al giro DB, dopo `/verifica-db` (2026-12-20).

> **Chi scrive:** sessione BE (`dev/backend-tid`), 2026-12-01, su richiesta di Tid. **A chi:** Tid, poi la
> sessione DB e il team BE/FE.
> **La richiesta (Tid, 2026-12-01):** dalla stampa di un documento si manda la mail con la stampa allegata. La
> mail è legata al ruolo con cui si lavora: stampando l'ordine di un cliente, si propongono gli indirizzi dei
> contatti del cliente. Dalla stessa area si vedono le mail già mandate a quel cliente, con gli allegati. La
> mail è dell'operatore; le mail di tutti le vede solo un amministratore o un autorizzato. Le mail stanno
> dentro un'azienda emittente, e valgono le regole della RLS.
> **Brief vicini verificati:**
>
> * [brief-be-endpoint-senza-porta](brief-be-endpoint-senza-porta.md) (chiuso il 2026-12-01): il §1
>   chiedeva a Tid se l'outbox si apre all'operatore e prevedeva l'azione `invia_email`. Questa analisi ne è la
>   risposta (a) e il suo contenuto: sono gli stessi oggetti. Fusione decisa da Tid il 2026-12-01.
> * [brief-db-email-visibilita-per-ambito](brief-db-email-visibilita-per-ambito.md) (chiuso):
>   la RLS per ambito ed emittente su bozze, registro e allegati, con la sede unica `script.fn_scope_email_ambito`.
>   La sua D-3 (la mail visibile da chi vede la pratica) era stata rimandata: qui la stessa domanda torna per il
>   documento e la controparte, e la risposta proposta è la stessa (§4.4).
> * [brief-db-revisione-documenti](brief-db-revisione-documenti.md) (chiuso), Q15: i formati
>   dei file in un vocabolario comune; gli allegati email erano rimasti fuori. Ritorna come D-9.
> * [brief-db-email-perimetro-e-invio-di-sistema](brief-db-email-perimetro-e-invio-di-sistema.md),
>   [brief-db-stato-email-console-non-e-inviata](brief-db-stato-email-console-non-e-inviata.md),
>   [brief-db-credenziale-per-email](brief-db-credenziale-per-email.md) (chiusi): l'invio di
>   sistema, lo stato `SIMULATA`, l'email come credenziale. Nessuna sovrapposizione.
> * Nessun brief aperto lega una mail a un documento o a una controparte.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti config.email_outbox config.email_log
> config.email_allegato anagrafiche.contatti documenti.documenti_generati script.fn_get_contatti`):
>
> * [gestione-mail](../../../guide/gestione-mail.md): **coerente** nell'impianto (account, template, bozza, registro,
>   ambito, emittente); **guida indietro** sul legame con documento e controparte, sull'allegato dalla stampa, su
>   chi vede tutte le mail. Si aggiorna col giro che costruisce (§7).
> * [documenti-e-stampe](../../../guide/documenti-e-stampe.md): **guida indietro**. Il §6 e il §10 non dicono che un
>   documento generato si spedisce; l'evento di spedizione non c'è (§7).
> * [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md): **coerente**. Dice già che il canale lo sceglie
>   l'applicazione e che `fn_get_contatto_default` serve «il contatto di un documento, di una comunicazione».
> * [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md): **coerente**. I contatti sono i canali dei
>   referenti esterni; gli operatori restano risorse umane.
> * [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md): **coerente**. I contatti hanno il
>   ruolo come contesto: è l'aggancio che serve qui.
> * [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) (letta
>   fuori dall'elenco dello script, per le azioni): **coerente**. Le due azioni nuove entrano nel catalogo
>   `config.azioni_processo` come le altre, e i verbi nuovi nascono col guard (§7.4).
> * Nessuna guida contraddetta; nessun nome orfano.

---

## 0. Il piano da percorrere

* **Fase 0 — Il modello** (Tid)
  * [x] D-0: il tema tocca tutte le famiglie di documenti che stampano; ammesso perché poggia su un pezzo comune,
        la stampa (`documenti.documenti_generati`) — 2026-12-01
  * [x] D-1 … D-5, le proposte d'indirizzo — 2026-12-01
  * [x] D-6 … D-10 — 2026-12-01
  * [x] La fusione con il §1 di brief-be-endpoint-senza-porta — 2026-12-01
* **Fase 1 — DB** (sessione DB, §6.1)
* **Fase 2 — BE** (§6.2)
* **Fase 3 — FE** (§6.3)
* **Fase 4 — Guide e collaudo** (§7)

---

## 1. Che cosa c'è già, e che cosa manca

### 1.1 Che cosa c'è (verificato sulla doc auto-generata e sul codice il 2026-12-01)

| Pezzo | Dove | Stato |
| --- | --- | --- |
| Account di spedizione per reparto, ripiego su `SISTEMA` | `config.email_account`, `config.fn_resolve_email_account` | ✅ |
| Template con override per reparto, tipo pratica, lingua | `config.email_template`, `config.fn_resolve_email_template` | ✅ |
| La bozza modificabile, poi «conferma e invia» | `config.email_outbox`, `EmailOutboxService` (`prepare_draft`, `confirm_and_send`) | ✅ BE, ⛔ **nessuna schermata FE** |
| Il registro immutabile di ogni invio | `config.email_log`, lista `EmailLogLista` in Strumenti › Email | ✅ |
| Gli allegati, di bozza e di registro | `config.email_allegato`, origine `UPLOAD` o `TEMPLATE` | ✅ |
| Chi vede che cosa: `SISTEMA` / `REPARTO` / `OPERATORE`, **in AND con l'emittente** | `script.fn_scope_email_ambito`, policy su outbox, log, allegati | ✅ dal 2026-09-06 |
| L'autore della mail | `creato_da_user_id` su outbox e log | ✅ |
| L'unico legame col dominio | `pratica_id` | ✅ |
| Il PDF della stampa, archiviato e immutabile, coi suoi allegati | `documenti.documenti_generati`, `documenti.documenti_generati_file` (`is_principale`, `storage_key`), `pdf_hash` | ✅ |
| «Di quale controparte è una riga» | `script.fn_resolve_controparte_sr_id(p_modo, p_valore)` | ✅ ma solo i modi `billing_account`, `fattura`, `fattura_sdi`, `ordine`, `ordine_riga` (più i rami shop) |
| I contatti da proporre | `script.fn_get_contatti(soggetto, ruolo, istanza, …)`, `script.fn_get_contatto_default` | ✅ |

### 1.2 Che cosa manca

1. **Il legame mail ↔ stampa.** Né la bozza né il registro sanno quale documento generato portano; un allegato
   non può essere «il file di quella stampa».
2. **Il legame mail ↔ controparte.** Senza, non esiste «le mail mandate a questo cliente».
3. **I destinatari proposti** dai contatti del ruolo: la lettura c'è, l'aggancio no.
4. **Chi vede tutte le mail senza essere super admin**: oggi `OPERATORE` lo vedono solo l'autore e il super admin.
5. **La porta per l'operatore**: bozza e invio sono sotto l'area `config` finché non esiste l'azione
   `invia_email` (commento in testa a `backend/apps/core/api/email_views.py`).
6. **Le schermate**: la composizione dalla stampa, lo storico nel documento e nella controparte.

### 1.3 Il rapporto con brief-be-endpoint-senza-porta

Quel brief chiede a Tid (§1.2) se un operatore che non amministra deve poter preparare e spedire una mail. La
richiesta del 2026-12-01 risponde **(a), si apre**, e ne è il caso d'uso. Il lavoro del suo §1.3 (l'azione
`invia_email`, le view sull'azione, la schermata, la doc) è un sottoinsieme di questa analisi. ✅ Fusione decisa
da Tid il 2026-12-01: il §1 di quel brief si è chiuso rimandando qui, i suoi ritiri sono fatti, e il brief è
archiviato.

---

## 2. Le regole del modello

* **R-1 — La mail sta in un'azienda.** Ogni mail che non è di sistema ha il suo `emittente_fiscale_id`, e la
  vede solo chi ha quell'azienda nel perimetro: è la regola che già c'è (`chk_email_*_ambito_emittente`,
  `fn_scope_email_ambito`), e qui non si tocca. La mail di un documento prende l'azienda **del documento**
  (`documenti_generati.emittente_fiscale_id`), e il database rifiuta un allegato di un'altra azienda. Nessuna
  regola nuova di questa analisi apre oltre il perimetro emittente: nemmeno l'autorizzato del §4.2.
* **R-2 — La mail ha una controparte.** Quando parla a un cliente o a un fornitore, la mail lo dice con il suo
  ruolo (`soggetti_ruoli`). È l'asse dello storico (§3.2).
* **R-3 — L'allegato della stampa non si copia, si cita.** Il file del documento generato è già archiviato e
  immutabile, con la sua impronta: la mail ne tiene il riferimento (§3.3).
* **R-4 — La mail è dell'operatore che la scrive** (`creato_da_user_id`, già oggi), e chi la vede lo dice
  l'ambito (§4).
* **R-5 — Ogni scrittura è un verbo**, col permesso nella prima riga (guida permessi §7.4). L'outbox si apre a
  chi non amministra: il permesso non può restare solo nel backend.
* **R-6 — La mail spedita resta, intera e immutabile** (Tid, 2026-12-01: era già nella richiesta). Il registro
  `config.email_log` conserva ciò che è partito: mittente (l'account), destinatari, copie per conoscenza,
  oggetto, testo inviato, esito, autore, data, e gli allegati. Gli allegati caricati a mano stanno sul disco delle
  mail; la stampa sta nell'archivio dei documenti, dove il file **non si può più cancellare** finché una mail lo
  cita (FK `RESTRICT`, §3.3), e la sua impronta (`pdf_hash`) prova che è quello spedito. Il registro non si
  modifica e non si cancella: una mail spedita non si «ritira». ⚠️ Oggi l'immutabilità del registro va
  **verificata a DB** (trigger o GRANT che impediscano UPDATE e DELETE fuori dalla chiusura dell'esito): se manca,
  entra nel giro 1.

---

## 3. Il modello dei dati

### 3.1 La mail e la controparte (D-1)

> ⚠️ **Superata in parte (2026-12-19):** la funzione da estendere, `fn_resolve_controparte_sr_id`, è ritirata dal
> 2026-12-03. La sede della controparte di un documento è la D-11 di [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) (§2.1, §3): una colonna nel catalogo
> delle sorgenti e un BB gemello di `fn_get_sorgente_emittente_sr_id`. Il resto della sezione vale.

Bozza e registro prendono la colonna **`soggetto_ruolo_id`** (FK `anagrafiche.soggetti_ruoli`, nullable).

* NULL per le mail di sistema e per quelle senza controparte (una comunicazione interna).
* ⭐ **Perché il ruolo e non il billing account.** Il glossario dice «cliente = billing account», ma i contatti
  stanno su soggetto, ruolo e istanza, e il fornitore il billing account non ce l'ha. Il ruolo copre cliente,
  fornitore e agente con una colonna sola, e porta subito gli acquisti (simmetria vendite/acquisti). Il billing
  account non si perde: lo dà il documento allegato, e con lui l'istanza per i contatti (§3.4).
* ⭐ **Controparte e destinatari sono due cose (D-6, Tid 2026-12-01).** La **controparte** dice di chi è la
  comunicazione, e quindi in quale storico finisce: per la mail di un documento è **la controparte del
  documento**, la scrive il verbo e l'operatore non la sceglie. I **destinatari** sono liberi: i contatti della
  controparte, quelli di altri soggetti, indirizzi scritti a mano, e le copie per conoscenza
  (`destinatari_cc`, che c'è già). Mandare il DDT al vettore o l'ordine in copia all'agente è ammesso, e la mail
  resta nello storico del cliente del documento.
* **Una mail, una controparte.** Due documenti allegati di controparti diverse nella stessa mail sono
  rifiutati: lo storico non saprebbe dove metterla. Il controllo usa la sede che già dice «di chi è una riga»,
  `script.fn_resolve_controparte_sr_id`.

⚠️ **`fn_resolve_controparte_sr_id` non conosce tutte le sorgenti che stampano.** Ha `ordine` e `fattura`, ma
non DDT, preventivo, offerta, contratto. Si estende nello stesso giro, un modo per sorgente: è il building
block giusto, e va esteso, non affiancato. Per il DDT, che ha più ruoli (`destinatario_soggetto_ruolo_id`,
`vettore_soggetto_ruolo_id`, `billing_account_id`), la controparte è il **destinatario** (D-6), scritto nel
modo e non indovinato; il vettore è un destinatario possibile della mail (§3.4).

### 3.2 Lo storico della controparte

«Le mail mandate a questo cliente» = il registro filtrato per `soggetto_ruolo_id`. «Le mail di questo
documento» = il registro con un allegato che cita un file di quel documento generato (§3.3), o di una sua
sorgente (tutte le stampe di quell'ordine). È un **filtro**, non un permesso: le righe che si vedono sono quelle
che la RLS ammette (§4.4).

Un indice su `email_log (soggetto_ruolo_id, inviato_at DESC)` è previsto dal giro: la scheda della controparte
lo interroga a ogni apertura. Va provato con EXPLAIN sul DB vero, con la policy accesa.

### 3.3 L'allegato dalla stampa (D-5)

`config.email_allegato`:

* l'origine ammette un terzo valore, **`DOCUMENTO`**;
* colonna nuova **`documento_generato_file_id`** (FK `documenti.documenti_generati_file`, `ON DELETE RESTRICT`);
* `file_path` diventa nullable, e un `CHECK` dice che è valorizzato **o** `file_path` (origini `UPLOAD`,
  `TEMPLATE`) **o** `documento_generato_file_id` (origine `DOCUMENTO`), mai tutti e due e mai nessuno.

Nome, MIME e dimensione restano scritti sulla riga dell'allegato: sono ciò che è partito. Il file lo legge il
backend dallo storage dei documenti, con la `storage_key`.

Alla proposta di una bozza dalla stampa si allegano il file principale **e** gli allegati della stampa
(`documenti_generati_file` dello stesso documento); l'operatore può toglierli. I limiti di numero e dimensione
degli allegati email valgono anche per questi.

⚠️ **Un documento generato prima del 2026-07-21 può non avere il file** (la persistenza è iniziata quel giorno):
per lui esiste solo la ristampa fedele, che non salva niente. «Invia» è **spento col motivo**, e si genera un
documento nuovo (D-8): la ristampa fedele è una prova e non scrive.

⚠️ **Superato (2026-12-19):** l'evento nasce **all'esito**, non all'invio confermato (D-12 di [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md)); l'esito su
una mail simulata e il «fallimento definitivo» sono le D-17 e D-18 dello stesso brief.

⭐ **L'evento sul documento.** `documenti.documenti_generati_eventi` registra già `GENERATO`, `SCARICATO`,
`ALLEGATO_AGGIUNTO`, `RISTAMPA_FEDELE`. All'invio confermato nasce l'evento **`INVIATO_EMAIL`**, col riferimento
al registro: dal documento si sa che è partito, e a chi.

### 3.4 I destinatari proposti

Alla nascita della bozza dal documento:

* il soggetto e il ruolo sono quelli della controparte; l'istanza, quella del billing account del documento
  quando c'è (`billing_account.istanza_utility_id`);
* `script.fn_get_contatti(soggetto, ruolo, istanza)` dà un contatto per tipo, con la cascata istanza → ruolo →
  soggetto; si propongono quelli con un'email, il predefinito (`fn_get_contatto_default`) come destinatario e
  gli altri come scelte;
* oltre ai contatti della controparte si possono scegliere quelli degli **altri ruoli del documento** (il
  vettore del DDT, l'agente dell'ordine), con la stessa lettura;
* l'operatore può togliere, aggiungere e scrivere a mano un indirizzo, come destinatario o **per conoscenza**
  (D-6). Un indirizzo scritto a mano **non** entra nei contatti.

La **PEC** del contatto **non si propone** (D-7): spedita da un account SMTP ordinario non ha valore legale, e
l'account PEC oggi non è un tipo di account. Si riapre quando l'account PEC esisterà.

### 3.5 Il testo

Un template di sistema nuovo, **`INVIO_DOCUMENTO`**, con le variabili del documento (tipo, numero, data,
controparte, azienda, firma dell'operatore). Il testo diverso per tipo di documento è un **override** con la
sorgente come dimensione nuova della risoluzione, accanto a reparto e tipo pratica, dentro
`config.fn_resolve_email_template` (D-10): nessun ripiego scritto in Python.
La lingua resta quella della catena di oggi; quella del destinatario entrerà quando l'anagrafica la porterà.

---

## 4. Chi vede che cosa

### 4.1 L'ambito della mail di un documento (D-2)

La mail spedita dalla stampa nasce **`REPARTO`**, col reparto dell'operatore. Così il collega dello stesso
reparto vede nello storico del cliente quello che gli è stato mandato, e le mail restano nell'azienda (R-1).
L'operatore può sceglierla `OPERATORE` alla composizione: allora la vedono solo lui e chi vede tutto (§4.2).
L'autore resta scritto in tutte e due (R-4).

⚠️ L'operatore senza reparto: l'ambito `REPARTO` chiede il reparto (`chk_email_*_reparto_uo`), e per lui la
mail nasce `OPERATORE`. Lo dice il verbo, non il frontend.

### 4.2 Chi vede tutte le mail (D-3)

> ⚠️ **Ristretta (Tid, 2026-12-19, punti decisi il 2026-12-20):** nessuno vede le mail di tutte le aziende insieme, nemmeno il super admin; chi
> apre la gestione sceglie un'azienda (D-15 di [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md), §3-bis). `consulta_email_tutte` resta, in sola lettura
> dentro l'azienda scelta (D-15a); le mail `SISTEMA` le vede il super admin in una vista a parte (D-15b); chi ha una
> sola azienda non sceglie (D-15c). La sede della regola non è `fn_scope_email_ambito` ma la sua gemella
> `fn_scope_email_ambito_perimetro`, che le policy chiamano (brief DB §2.3).

Un'azione di processo nuova, **`consulta_email_tutte`** (proposta: area `config`, non pericolosa), che la
funzione di scope legge accanto al super admin:

| Ambito | Chi la vede (oggi) | Chi la vede (proposta) |
| --- | --- | --- |
| `SISTEMA` | super admin; sul log anche il processo | **invariato**: il contenuto vale quanto una password |
| `REPARTO` | (super admin o stesso reparto o processo) **e** emittente nel perimetro | + chi ha `consulta_email_tutte`, **sempre e emittente nel perimetro** |
| `OPERATORE` | (super admin o autore o processo) **e** emittente nel perimetro | + chi ha `consulta_email_tutte`, **sempre e emittente nel perimetro** |

La regola resta in una sede sola, `script.fn_scope_email_ambito`, che chiama `fn_check_azione_processo`.
⚠️ Una funzione di scope chiamata riga per riga da una policy deve calcolare l'azione **una volta per
istruzione**, come il perimetro di `fn_scope_sr_perimetro`: va provato con EXPLAIN sul DB vero.

### 4.3 La porta per spedire (`invia_email`)

L'azione di processo **`invia_email`** (proposta: area `config`, non pericolosa), quella che
brief-be-endpoint-senza-porta §1.3 prevedeva. La chiamano i verbi della bozza (§5) e la leggono le view al posto
dell'area `config`. Chi non ce l'ha vede lo storico (la lettura resta aperta come oggi, `skip_area_check`) ma non
compone.

### 4.4 Chi vede il documento non vede per questo la mail (D-4)

Lo storico del documento e della controparte **filtra** il registro, non apre permessi nuovi: vedere l'ordine
non dà le mail che un collega di un altro reparto ha scritto in `OPERATORE`. È la stessa scelta della D-3 del
brief della visibilità (2026-09-25) per le pratiche: una regola sola, l'ambito.

---

## 5. Le scritture: i verbi

Oggi l'outbox lo scrive il repository Python direttamente sulle tabelle. Con la porta aperta all'operatore
(R-5), proposta: i verbi in `config`, tutti con `script.fn_guard_azione('invia_email')` in prima riga:

| Verbo | Fa |
| --- | --- |
| `fn_email_bozza_da_documento(documento_generato_id, …)` | crea la bozza: azienda e controparte dal documento, ambito (§4.1), account e template risolti, destinatari proposti (§3.4), allegati della stampa (§3.3) |
| `fn_email_bozza_modifica(…)` | destinatari, oggetto, testo, ambito; solo in `DRAFT` |
| `fn_email_bozza_allega_documento(…)` | aggiunge un altro documento generato, della stessa azienda e della stessa controparte |
| `fn_email_bozza_conferma(…)` | crea la riga di registro, sposta gli allegati, scrive l'evento `INVIATO_EMAIL` |
| `fn_email_bozza_annulla(…)` | chiude la bozza |

La spedizione SMTP resta nel backend (non può stare nel DB): il verbo di conferma prepara, il backend spedisce e
chiude l'esito come fa oggi. **Tutto l'outbox** passa dai verbi nello stesso giro, anche le bozze da pratica e
gli allegati caricati a mano (D-9): una porta sola. Con lo stesso giro gli allegati email entrano nel vocabolario
dei formati di `config` (la Q15 di brief-db-revisione-documenti), al posto della lista `ALLOWED_MIME_TYPES` del
backend.

L'upload di un allegato resta del backend (il file va su disco); la riga la scrive il verbo.

---

## 6. Il lavoro, per giri

### 6.1 Giro DB

1. `email_outbox`, `email_log`: `soggetto_ruolo_id` + FK + indice dello storico (§3.1, §3.2).
2. `email_allegato`: origine `DOCUMENTO`, `documento_generato_file_id`, `file_path` nullable, `CHECK` dell'«o
   l'uno o l'altro» (§3.3).
3. I guard: allegato della stessa azienda della mail (R-1); la controparte della mail scritta dal documento, e
   un solo documento-controparte per mail (§3.1, D-6); l'immutabilità del registro, se oggi non è presidiata
   (R-6).
4. `script.fn_resolve_controparte_sr_id`: i modi delle sorgenti che stampano e non ci sono (§3.1).
5. `config.azioni_processo`: `invia_email`, `consulta_email_tutte` (§4.2, §4.3), dal CSV.
6. `script.fn_scope_email_ambito`: il ramo `consulta_email_tutte` (§4.2).
7. `documenti_generati_eventi`: il tipo `INVIATO_EMAIL` (§3.3).
8. Il template `INVIO_DOCUMENTO` nel seed, e la sorgente come dimensione di `fn_resolve_email_template`
   (§3.5, D-10).
8-bis. Il vocabolario dei formati per gli allegati email (§5, D-9).
9. I verbi del §5.
10. pgTAP: gli ambiti con l'azione e senza, sempre fuori perimetro emittente (il caso si costruisce: due
    aziende, l'autorizzato di una sola); l'allegato di un'altra azienda; la controparte diversa; il `CHECK`
    dell'allegato; ogni modo nuovo della controparte; i verbi senza azione.

**Garanzie ritirate** (il brief DB le censisce per intero, AGENTS.md §«Una garanzia ritirata»):

| Oggetto | Proprietà che i lettori davano per scontata | Lettori noti |
| --- | --- | --- |
| `email_allegato.file_path` `NOT NULL` | «ogni allegato ha un file sul disco delle mail» | BE: download dell'allegato (guard di path traversal), `_delete_file`/`_delete_files` in `email_outbox_service.py`, il command `send_pending_emails`. **Censisci i lettori di `file_path` che contano sul file proprio della mail** |
| `chk_email_allegato_origine` | «l'origine è `UPLOAD` o `TEMPLATE`» | BE, FE: chi legge `origine` |
| `fn_scope_email_ambito` | «una mail `OPERATORE` la vede solo l'autore o il super admin» | la lista Strumenti › Email: per l'autorizzato diventa la lista di tutti; serve il filtro «solo le mie» |

E una garanzia **nuova**: un file di documento generato citato da una mail non si cancella (FK `RESTRICT`). Il
lettore da censire è la pulizia dello storage dei documenti.

⚠️ **Superato (2026-12-19):** la «garanzia nuova» è già vera per tutti i file (`trg_…_a03_block_delete_dlt` vieta ogni
DELETE su `documenti_generati_file`), e il punto 4 del giro DB (estendere `fn_resolve_controparte_sr_id`) è
sostituito dalla D-11. Il giro DB per intero, con le correzioni della verifica, sta in [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md).

### 6.2 Giro BE

* `POST /core/email/bozze/da-documento/` `{documento_generato_id}`: una rotta sola per tutte le sorgenti (la
  sorgente la dice il documento); chiama il verbo e risponde la bozza con i destinatari proposti.
* Le view dell'outbox sull'azione `invia_email` al posto dell'area `config`.
* `confirm_and_send`: legge gli allegati `DOCUMENTO` dallo storage dei documenti.
* Il registro: i filtri `soggetto_ruolo_id`, `documento_generato_id`, sorgente (tipo e id), «solo le mie».
* Il download di un allegato del registro, anche `DOCUMENTO`.
* Test: la chiamata reale al verbo (non mock), i rifiuti di permesso, l'allegato senza file.

### 6.3 Giro FE

* **Dalla stampa**: in `DocumentiGeneratiSorgenteList` (e dopo «emetti»/«genera») l'azione «Invia per email»
  apre il drawer di composizione. La bozza nasce all'apertura; l'abbandono chiede conferma e la annulla
  (pattern della bozza in creazione).
* **Il drawer**: destinatari proposti come scelte (predefinito già messo), A/CC, oggetto e testo dal template,
  allegati della stampa già spuntati, upload di altri file, ambito, invio. Flusso a stati con `FormFooter`.
* **Lo storico**: ~~una scheda «Email» nel drawer di ogni documento di vendita (le mail delle sue stampe) e nella
  scheda della controparte (le mail di quel ruolo)~~. ⭐ **Superato (Tid, 2026-12-20)**: lo storico del documento
  è la scheda «Email» del dialog delle stampe, da cui ogni documento arriva alle sue stampe; quello della
  controparte si apre da «Email inviate» nel kebab della lista clienti ([brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) §7-bis). Il BB `EmailLogLista` riceve i filtri; il dettaglio della
  mail mostra testo e allegati scaricabili.
* **Strumenti › Email**: la lista di tutte per chi ha `consulta_email_tutte`, col filtro «solo le mie».

### 6.4 Acquisti

La controparte per ruolo copre già il fornitore. Le sorgenti di `acquisti` entrano nel giro in cui la loro
stampa esiste: ogni decisione qui vale anche per loro.

---

## 7. Le guide da aggiornare, nel giro che costruisce

| Guida | Sezione | Che cosa |
| --- | --- | --- |
| gestione-mail | Come funziona, Ambito e visibilità, Allegati, Confini, Endpoint | la mail del documento, la controparte, l'origine `DOCUMENTO`, `consulta_email_tutte` e `invia_email`, la riga «invio dei documenti stampati» fra le cose che il sistema fa |
| documenti-e-stampe | §6, §10, §12 | il documento generato si spedisce per mail; l'evento `INVIATO_EMAIL`; il file citato non si cancella |
| api_email (manual BE), api_documenti_per_sorgente | | la rotta nuova, i filtri |

---

## 8. Le decisioni

### 8.1 Accolte (Tid, 2026-12-01, come proposte)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-0 | Un tema su tutte le famiglie di documenti che stampano? | Sì: poggia sulla stampa, un pezzo comune |
| D-1 | A che cosa si lega la mail? | Al ruolo del soggetto (`soggetto_ruolo_id`), più il documento tramite l'allegato (§3.1) |
| D-2 | Lo storico della controparte fra colleghi | La mail della stampa nasce `REPARTO`; `OPERATORE` a scelta (§4.1) |
| D-3 | Chi vede tutte le mail | Un'azione `consulta_email_tutte`, sempre dentro il perimetro emittente; `SISTEMA` resta al super admin (§4.2). ⚠️ Ristretta dalla D-15 del brief DB (2026-12-20): si lavora dentro un'azienda scelta, per tutti; l'azione resta, in sola lettura |
| D-4 | Chi vede il documento vede la mail? | No: lo storico filtra, l'ambito decide (§4.4) |
| D-5 | L'allegato della stampa | Si cita il file del documento generato, non si copia (§3.3) |

Il vincolo dell'azienda (R-1) lo ha ribadito Tid lo stesso giorno: le mail stanno dentro un'emittente, e
valgono le regole della RLS.

### 8.2 Decise (Tid, 2026-12-01)

| # | Domanda | Decisione |
| --- | --- | --- |
| D-6 | La mail a chi non è la controparte del documento (il DDT al vettore, l'ordine in copia all'agente) | **Ammessa.** ⚠️ La proposta era il rifiuto; Tid: a volte va mandato ad altri, e serve la copia per conoscenza. La controparte (lo storico) resta quella del documento, i destinatari e le copie sono liberi; una mail non allega documenti di controparti diverse. Per il DDT la controparte è il destinatario (§3.1, §3.4) |
| D-7 | La PEC del contatto | Non si propone, finché l'account PEC non esiste come tipo (§3.4) |
| D-8 | Il documento generato senza file | «Invia» spento col motivo; si genera un documento nuovo (§3.3) |
| D-9 | Fin dove arrivano i verbi | Tutto l'outbox; con lui il vocabolario dei formati per gli allegati email (§5) |
| D-10 | Il testo per tipo di documento | `INVIO_DOCUMENTO` di sistema, la sorgente come dimensione di override nella risoluzione (§3.5) |

E una regola ribadita lo stesso giorno: **le mail spedite si conservano** (R-6).

---
{% include-markdown "signature-core.md" %}
