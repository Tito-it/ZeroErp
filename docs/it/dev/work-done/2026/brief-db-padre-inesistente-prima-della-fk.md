# Brief DB — La chiave verso un catalogo che non esiste, detta prima della FK

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Chiuso e archiviato il 2026-12-04.** Il ritorno BE 7-quater è verificato dalla sessione DB (§6.12) e committato
(`c8144216d`, PR #355). Le suite di chiusura sono verdi in CI, da zero. Il debito che resta, l'immutabilità in `a05`
(Q-PI-6), sta in [brief-db-immutabilita-parla-per-prima](../../work-in-progress/brief-db-immutabilita-parla-per-prima.md),
aperto, non iniziato.
Nasce da V-1 di
[brief-db-tipi-di-garanzia-del-cliente](brief-db-tipi-di-garanzia-del-cliente.md) (§3.11), portato
qui perché quel brief potesse chiudersi (Tid, 2026-12-01: «(a) + brief nuovo»). Il guard dei cataloghi del cliente
si ritira in questo giro (20261202-14).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ~~D-PI-1 … D-PI-3;~~ il via all'analisi ✅ 2026-12-03 («ripartiamo analisi»; le decisioni passano al passo 3) | §3 | — |
| 2 | sessione DB | ✅ 2026-12-03 L'analisi sul catalogo: le FK, chi parla oggi prima di loro, le copie della regola; guide con esito | §4 | 1 |
| 3 | Tid | ✅ 2026-12-03 D-PI-1 … D-PI-5, le proposte dell'analisi; resta il via al giro e il range | §4.7 | 2 |
| 4 | sessione DB | ✅ 2026-12-03 Il giro: il BB, il ritiro delle copie, pgTAP, guide; prova sullo scratch (range `20261202-01 … -20`; -19 e -20 per Q-PI-1 (a)) | §5 | 3 |
| 5 | sessione DB nuova | ✅ 2026-12-03 `/verifica-db` sul giro applicato: un pgTAP rosso corretto, un presidio aggiunto, due domande per Tid (Q-PI-3, Q-PI-4) | §5.8 | 4 |
| 6 | Tid | ✅ 2026-12-03 Q-PI-1, Q-PI-2; apply su dbdev, pgTAP verdi col runner, doc rigenerata. ✅ 2026-12-03 Q-PI-3 (a), Q-PI-4 (a). ✅ 2026-12-03 il commit | §5.6, §5.8 | 5 |
| 6-bis | sessione DB | ✅ 2026-12-03 Q-PI-3 (a) e il padre sotto `FORCE`: `20261203-05`, pgTAP, guida §4.10, i rossi della suite intera corretti; prova sullo scratch | §5.9 | 6 |
| 6-ter | Tid | ✅ 2026-12-03 Q-PI-6 (b); apply di `20261203-05` e `-06`, suite intera verde, doc rigenerata | §5.9 | 6-bis |
| 6-quater | sessione DB | ✅ 2026-12-03 Q-PI-6 (b): `20261203-06`, i due guard d'immutabilità di `documenti` in `a05`; prova sullo scratch | §5.9 | 6-ter |
| 7 | team BE/FE | ✅ 2026-12-03 il censimento (§6) e l'allineamento BE/FE (§6.7), committato il 2026-12-03 | §6 | 6 |
| 7-bis | Tid | ✅ 2026-12-03 D-BE-1 (a), D-BE-2 (a), Q-BE-1 (a), Q-BE-2 (a, fatto); commit del giro BE | §6.6, §6.7 | 7 |
| 7-ter-a | sessione DB | ✅ 2026-12-04 L'analisi della forma: il BB per FK, guide con esito, D-FK-1 e D-FK-2 | §6.9 | 7-bis |
| 7-ter-b | Tid | ✅ 2026-12-04 D-FK-1 (a), D-FK-2 (a); il via al giro | §6.9 | 7-ter-a |
| 7-ter | sessione DB | ✅ 2026-12-04 `E_NOTA_FK`, `E_CONFIG_MATRICE_FK` `obsoleto_dal`; il BB `dbops.fn_padri_esistenti_fk` e le due funzioni riscritte su di lui (Q-BE-1 (a)); pgTAP provato su dbdev in `ROLLBACK` | §6.10 | 7-ter-b |
| 7-ter-d | Tid | ✅ 2026-12-04 Apply (la convergenza toglie il trigger a `config.unita_organizzative`), pgTAP verdi, doc rigenerata, commit | §6.10 | 7-ter |
| 7-quater | team BE/FE | ✅ 2026-12-04 Policy rigenerate, ripiego e override dei due codici tolti; i due presidi leggono `dbops.fn_padri_esistenti_fk` (helper `fk_non_coperte_dalla_a09`, regola del 2 ok Tid); nessun lettore conta sul trigger delle unità organizzative | §6.11 | 7-ter-d |
| 8 | sessione DB | ✅ 2026-12-04 Verifica del ritorno BE/FE; il brief del debito (Q-PI-6); archiviazione | §6.12 | 7-quater |

**Decisioni aperte di Tid:** nessuna (D-FK-1 (a), D-FK-2 (a) decise il 2026-12-04, §6.9). Il via all'analisi del
cantiere di Q-PI-6 sta nel suo brief.
**Da committare:** la verifica (§6.12), l'archiviazione e il brief nuovo del debito (2026-12-04).
**Committato** il 2026-12-04: il giro 7-ter (§6.10: tre changeSet, il CSV dei codici, il pgTAP, la guida `automazione-db`, la doc rigenerata, questo brief), applicato su dbdev lo stesso giorno, pgTAP verdi (Tid). Q-PI-1 e Q-PI-2 decise il
2026-12-03 (§5.6), Q-PI-3 e Q-PI-4 lo stesso giorno (§5.8), Q-PI-6 (b) lo stesso giorno (§5.9).
**Committato** il 2026-12-03: il giro (§5.1, con `20261203-05` e `-06`), i pgTAP, le guide, la doc rigenerata e questo
brief. Applicato su dbdev lo stesso giorno, suite intera verde (Tid). **Committato** il 2026-12-03 anche il giro BE/FE di §6.7, su `dev/backend-tid`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB; il team BE/FE al passo 7.
>
> **Brief vicini verificati** (2026-12-01, ricerca su `23503`, `E_PADRE_INESISTENTE`,
> `child_requires_active_parent` in `work-in-progress/`):
> * [brief-db-spegnimento-del-soggetto](brief-db-spegnimento-del-soggetto.md): un `23503` al COMMIT, ma della FK del
>   puntatore al contatto predefinito, non di una chiave scritta verso un catalogo. Altro oggetto.
> * [brief-db-titoli-iva-restituzione-plafond](brief-db-titoli-iva-restituzione-plafond.md) (§«b»): il titolo
>   **spento** che si ferma solo al COMMIT, perché il require ATTIVO è differito. È il gemello di questo sul momento
>   (`BEFORE` contro differito), per un'altra regola (spento, non inesistente): l'analisi lo legge, e se le due cure
>   sono la stessa forma lo dice a Tid.
> * [migliorie-generali-da-test-valutazione](../../work-in-progress/migliorie-generali-da-test-valutazione.md) (D9): il costo dei trigger
>   generici istanziati una volta per figlia. Un guard per FK ne aggiunge: l'analisi ne tiene conto.
> * `listini-fornitori`, `analisi-ruolo-agente`: nominano il require ATTIVO come pattern, per altri temi.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti anagrafiche.trgfn_clienti_guard_cataloghi
> dbops.trgfn_child_requires_active_parent dbops.trgfn_child_requires_non_obsolete_parent`, 2026-12-01):
> `generazione-cliente`, `gestione-conti-bancari`, `uso-di-obsoleto`, `automazione-db`, `emittenti-fiscali`,
> `gestione-degli-indirizzi`, `risorse-umane-e-accessi`; nessuna nota di dominio, nessun orfano. Esiti **da dare
> all'analisi**, sul censimento intero delle FK.
> ⭐ Rilanciato il 2026-12-03 sull'elenco allargato dall'analisi (anche `dbops.fn_trigger_padre_stato`,
> `dbops.fn_run_automations_attivo`, `config.tabelle_gestibili`, `anagrafiche.fn_crea_contatto`,
> `anagrafiche.fn_indirizzo_elemento`, `anagrafiche.fn_crea_risorsa_umana`, `script.trgfn_doc_guard_emittente_ba`):
> 14 guide e una nota di dominio, **esiti in §4.6**.
>
> **Decisioni da cui parte:** il COMMENT di `20261201-04` (`trgfn_clienti_guard_cataloghi`): «alla seconda tabella si
> estrae il building block» (2026-12-01). Questo brief anticipa quella domanda per tutte le tabelle, non la revoca.

## 0. Il piano da percorrere

- [x] Il brief aperto da V-1 del brief del tipo di garanzia (Tid, 2026-12-01)
- [x] Il via all'analisi (Tid, 2026-12-03); D-PI-1 … D-PI-3 passano al passo delle decisioni
- [x] L'analisi sul catalogo, guide con esito (§4, 2026-12-03)
- [x] D-PI-1 … D-PI-5 accettate come proposte (Tid, 2026-12-03, §4.7)
- [x] Il via al giro e il range (Tid, 2026-12-03: «parti con lo sviluppo», range `20261202-01 …`, allargato a `-20`)
- [x] Il giro scritto e provato sullo scratch (2026-12-03, §5)
- [x] `/verifica-db` in una sessione nuova, sul giro applicato (2026-12-03, §5.8)
- [x] Q-PI-3 (a) e Q-PI-4 (a) (Tid, 2026-12-03, §5.8)
- [x] Il changeSet di Q-PI-3 (a), col padre sotto `FORCE`: `20261203-05`, scritto e provato sullo scratch (2026-12-03, §5.9)
- [x] I rossi della suite intera (Tid, 2026-12-03): causa, correzione dei pgTAP (§5.9)
- [x] Q-PI-6 (b) (Tid, 2026-12-03, §5.9): `20261203-06`, scritto e provato sullo scratch
- [x] Apply di `20261203-05` e `-06`, suite intera verde, doc rigenerata (Tid, 2026-12-03)
- [x] Il brief del cantiere generale di Q-PI-6, l'immutabilità in `a05`: aperto, non iniziato (2026-12-04,
  [brief-db-immutabilita-parla-per-prima](../../work-in-progress/brief-db-immutabilita-parla-per-prima.md)); il via all'analisi è lì
- [x] Apply su dbdev, pgTAP verdi col runner, doc rigenerata (Tid, 2026-12-03; un rosso corretto, §5.3)
- [x] Il commit (2026-12-03, su richiesta di Tid)
- [x] La richiesta al team BE/FE: censimento e allineamento (2026-12-03, §6; committato)
- [x] Q-BE-1 (a), Q-BE-2 (a) (Tid, 2026-12-03); Q-BE-2 fatto
- [x] Il ritorno BE/FE arrivato su `dev/db-tid` (2026-12-04, fast forward); il paragrafo «Dopo il commit» di §5.9, perso nel merge del ramo BE, ripristinato
- [x] L'analisi della forma della domanda per FK (2026-12-04, §6.9)
- [x] D-FK-1 (a), D-FK-2 (a) e il via al giro (Tid, 2026-12-04)
- [x] Il giro DB di §6.7 scritto e provato (2026-12-04, §6.10: due codici `obsoleto_dal`, il BB per FK, il difetto
  latente della FK verso una partizionata)
- [x] Apply, pgTAP verdi, doc rigenerata, commit (Tid, 2026-12-04)
- [x] Il ritorno nel BE (7-quater, 2026-12-04, §6.11)
- [x] La verifica del ritorno BE/FE (2026-12-04, §6.12)
- [x] L'archiviazione in `work-done/` (2026-12-04)

## 1. Il problema, sul modello

Una riga che nomina una chiave verso un catalogo (`termine_pagamento_id`, `stato_cliente_id`, …) che nessuna riga del
catalogo ha viola la FK: `23503`, che il client riceve come `E_DATABASE`, codice tecnico, **senza campo**. La maschera
non può accendere la tendina sbagliata, e chi usa il programma legge un errore di sistema per un dato scritto male.

La regola che lo dice col codice esiste già: `dbops.trgfn_child_requires_active_parent` (e il gemello
`_non_obsolete_parent`) ha il ramo «la chiave non riferisce nessuna riga» → `E_PADRE_INESISTENTE`, `DATO_ERRATO`, col
campo e i valori di contesto `parent_table`, `child_table`, `ref_col`, `ref_val`. Ma il require è **differito**: parla
al COMMIT, dopo la FK, che arriva prima. Su una tabella con la FK dichiarata, quel ramo non scatta mai.

Oggi la regola è detta **prima** della FK solo dove un guard `BEFORE` l'ha scritta a mano:

* `anagrafiche.trgfn_clienti_guard_cataloghi` (2026-12-01): tre blocchi identici per termine, modalità e stato, con gli
  stessi valori di contesto del require. Il quarto (tipo di garanzia) ha un codice suo, perché la chiave è un codice e
  non un id;
* casi noti dalla revisione di `anagrafiche` (in archivio): il tipo d'indirizzo (`E_TIPO_INDIRIZZO_NON_TROVATO`, S49)
  e il tipo di contatto (S46) con un codice proprio; il billing account di DDT e resi
  (`E_BILLING_ACCOUNT_NOT_FOUND`). Sono la stessa domanda con frasi diverse.

Per il modello: **ogni** FK verso un catalogo scritta da una maschera risponde `23503` su ogni altra tabella. Non
dipende da quante volte capita: basta un id sbagliato in una PATCH.

## 2. Che cosa resta com'è

Il guard del cliente non si tocca finché questo giro non decide (V-1 **a**, Tid 2026-12-01). Spento e ritirato restano
ai require (`E_ATTIVO_PADRE_NON_ATTIVO`, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`): qui si tratta solo il padre che **non
esiste**.

## 3. Le decisioni per Tid (prima dell'analisi)

> ⚠️ **Superata dalla §4.7** (2026-12-03): l'analisi ha riscritto le tre domande e ne ha aggiunte due. In
> particolare la premessa di D-PI-3, «il BB lavora sull'id», non regge sul modello (§4.3). Il testo qui sotto
> resta come forma di partenza.

* **D-PI-1 — il perimetro.** (a) le FK verso le tabelle di codici e configurazione (`config.*` e i cataloghi degli
  altri schemi), cioè quelle che una persona sceglie da una tendina; (b) ogni FK. Proposta: **(a)**: una FK fra due
  righe di dominio (la riga verso la sua testata) la scrive il programma, non una persona, e un `23503` lì è un
  difetto del chiamante.
* **D-PI-2 — chi monta il guard.** (a) il framework, come per i require ATTIVO (dal registro, alla nascita della FK);
  (b) a mano, tabella per tabella. Proposta: **(a)**: a mano è la copia che questo brief vuole ritirare.
* **D-PI-3 — le frasi proprie.** I casi con un codice suo (tipo d'indirizzo, tipo di contatto, tipo di garanzia,
  billing account): (a) restano, il BB parla solo dove non c'è niente; (b) passano tutti a `E_PADRE_INESISTENTE`.
  Proposta: **decide l'analisi** caso per caso, con la classe e il campo di ognuno; la chiave per codice
  (`garanzia_tipo`) resta comunque col suo, perché il BB lavora sull'id.

## 4. L'analisi (fatta il 2026-12-03)

Sul catalogo di dbdev, mai dalle righe di oggi. Le domande di partenza:

1. le FK verso un catalogo nel perimetro di D-PI-1 (`pg_constraint`), con la colonna e la tabella;
2. per ognuna, chi parla oggi prima della FK: un guard `BEFORE`, un verbo che controlla, nessuno;
3. le copie della regola (`prosrc` su `NOT EXISTS` verso il padre seguito da un raise), da ritirare nello stesso giro;
4. il costo: un trigger in più per tabella, o un trigger per tabella che legge tutte le sue FK (vedi D9 di
   `migliorie-generali-da-test-valutazione`);
5. l'ordine rispetto ai normalizzatori `BEFORE` che scrivono una FK (il guard viene dopo chi la scrive);
6. le guide dell'intestazione con l'esito; la ricaduta BE/FE (le traduzioni per nome della FK che diventano inutili,
   da censire lato BE).

> ⚠️ Il punto 5 dava per scontato «il guard viene dopo chi la scrive»: l'analisi lo rovescia (§4.5).

I numeri che seguono sono **fatti datati** (catalogo di dbdev, 2026-12-03): servono a dire dove guardare, nessuna
proposta poggia su di loro.

### 4.1 Le FK e il perimetro (domanda 1)

Che cosa dice la struttura:

* fuori dagli schemi di sistema (`pgagent`, `topology`, `django`, `public`, `storico` e gli altri) le FK sono 1059.
  64 sono **ereditate** da una radice partizionata (`conparentid <> 0`) e 45 sono **multicolonna**. Restano 995 FK
  dichiarate, su 289 tabelle figlie;
* un criterio strutturale per «il catalogo che una persona sceglie da una tendina» **esiste già**:
  `config.tabelle_gestibili.lookup` («la tabella serve al lookup generico: le tendine»). Le FK verso una tabella con
  `lookup` sono 417, tutte monocolonna, su 186 figlie;
* ⚠️ quel criterio non coincide con «lo scrive una persona». Fuori dal registro restano padri che una persona sceglie
  da un selettore dedicato: `catalogo.articoli`, `anagrafiche.billing_account`, `anagrafiche.emittenti_fiscali`,
  `anagrafiche.soggetti_ruoli`, `magazzino.magazzini`. Anche lo schema non fa da criterio: dentro `config` stanno
  tabelle che non sono cataloghi (`email_log`, `user_*`, `azioni_processo`);
* sul modello la distinzione «la scrive una persona / la scrive il programma» **non è una proprietà della FK**:
  qualunque colonna monocolonna esposta da un verbo o da una PATCH può ricevere un id sbagliato. Dove la scrive solo
  il programma, `E_PADRE_INESISTENTE` è comunque vero («la chiave non riferisce nessuna riga»). Cambia solo la
  classe: un `DATO_ERRATO` con un campo che la maschera non ha, al posto di un `E_DATABASE`. Peggiora qualcosa? No:
  il campo resta spento e la frase è più precisa.

Proposta in §4.7, D-PI-1.

### 4.2 Chi parla oggi prima della FK (domanda 2)

Si sono cercati i codici di classe `DATO_ERRATO` del tipo «non trovato / inesistente / sconosciuto» e chi li solleva
(`prosrc`), e i guard `BEFORE` che leggono il padre di una colonna FK.

| Sede | Che cosa dice | Che cos'è |
| --- | --- | --- |
| `anagrafiche.trgfn_clienti_guard_cataloghi` (`trg_clienti_a10_guard_cataloghi_ins_upd`) | termine, modalità, stato: `E_PADRE_INESISTENTE` con il contesto del require; garanzia: `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` | **copia** della regola, l'unica in un trigger |
| `anagrafiche.fn_crea_contatto` | `E_TIPO_CONTATTO_NON_TROVATO`, campo `tipo_contatto_id` | **copia** nel verbo, solo alla **nascita**: nessun verbo DB modifica il contatto, quindi il cambio di tipo arriva alla FK (`23503`). Due strade, due risposte |
| `anagrafiche.fn_indirizzo_elemento` | `E_TIPO_INDIRIZZO_NON_TROVATO`, per id o per `codice_interno` | **risolutore** dell'input: accetta l'id o il codice e controlla che dicano la stessa cosa (`E_TIPO_INDIRIZZO_DISCORDE`). Il ramo dell'id serve al confronto: non è una copia da ritirare |
| `anagrafiche.fn_crea_risorsa_umana` | `E_ADMIN_UO_NON_TROVATA` «non trovata o non attiva»; la qualifica con `E_ADMIN_VALIDAZIONE` | verbo che fonde **inesistente e spento** in una frase sola, subito invece che al COMMIT. È la forma della D-T10-5 dei titoli IVA, non una copia di questa regola |
| `script.trgfn_doc_guard_emittente_ba` (`z10`, su 9 testate) e i `normalize` di DDT e reso | `E_BILLING_ACCOUNT_NOT_FOUND`, classe `NON_TROVATO` (404), da `anagrafiche.fn_get_emittente_fiscale_pk`/`_id` | **lettori** che risolvono l'emittente dal billing account: su un id inesistente parlano prima della FK con un 404, senza campo. Non sono copie: il codice è il contratto della funzione di lookup (guida `emittenti-fiscali` §«…per un id che non è un billing account»), e resta |

Esclusi dopo la lettura, perché non riguardano una FK: `config.trgfn_toponomastica_normalize`
(`E_NAZIONE_NON_TROVATA` è il **NULL** dopo il default), `vendite.trgfn_famiglie_documento_guard_riferimenti`
(riferimenti al catalogo di PostgreSQL), `vendite.trgfn_ddt_guard_cliente_sorgente` e `trgfn_resi_guard_cliente_ddt`
(sorgente polimorfa), i due guard `a10` di `ui.lista_*`, `script.fn_check_parameter_fk_surrogate` (la FK surrogata
nei parametri: vicina, non la stessa regola). Gli altri codici «non trovato» sono di classe `NON_TROVATO`: l'oggetto
su cui un verbo lavora, non una chiave scritta in una riga.

Su tutte le altre FK, a parlare per prima è la FK: `23503`.

### 4.3 Le copie da ritirare, e la premessa di D-PI-3 (domanda 3)

⭐ **La chiave per codice non obbliga a un codice proprio.** D-PI-3 diceva che `garanzia_tipo` resta col suo
codice «perché il BB lavora sull'id». Non è così: `fk_clienti_tipi_garanzia` riferisce `config.tipi_garanzia
(codice_interno)`, una colonna `UNIQUE` che non è la chiave primaria, e il require ATTIVO lavora già su questa forma
(la colonna del padre la ricava da `confkey`, non dalla PK: `dbops.fn_run_automations_attivo`, «Chiave del fix»). Il
BB fa lo stesso, e copre anche la garanzia. Tenere `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` resta possibile, ma è una
scelta di frase (la sua porta il valore), non una necessità.

Le copie, con la proposta:

* `trgfn_clienti_guard_cataloghi`, blocchi 2-4: stesso codice, stesso contesto del BB. **Si ritirano** nel giro;
* blocco 1, la garanzia: se il codice proprio resta, il BB parla prima di lui (§4.5) e il blocco diventa codice
  morto, a meno di un'esclusione per quella FK. Proposta: **passa a `E_PADRE_INESISTENTE`**, il guard si ritira
  intero e il codice va `obsoleto_dal`. ⚠️ Il codice è nato il 2026-12-01 (brief del tipo di garanzia, «il codice
  è suo perché la chiave è un codice»): è una **revoca** di quella scelta, sulla premessa che qui cade;
* `fn_crea_contatto`: il controllo del tipo è una copia che copre la sola nascita. Proposta: **si ritira**, il BB
  copre nascita e modifica; `E_TIPO_CONTATTO_NON_TROVATO` va `obsoleto_dal`;
* `fn_indirizzo_elemento`, `fn_crea_risorsa_umana`: **restano** (§4.2: un risolutore e una regola fusa con lo
  spento).

Il gemello dei titoli IVA (§«b» del brief della restituzione del plafond) **non è la stessa cura**: lì la regola è lo
spento, e il require resta differito per progetto (padre e figlia si scrivono in più istruzioni); la D-T10-5 l'ha
curato nella madre, con un codice suo. Qui la regola è l'inesistente, e la FK è immediata: un controllo differito
non può parlare prima di lei, uno `BEFORE` sì.

### 4.4 Il costo e la forma (domanda 4)

* **Un trigger per FK** (la forma del require) aggiunge un `BEFORE` per ogni FK del perimetro, fino a 995. È la
  forma che D9 di `migliorie-generali-da-test-valutazione` chiede di non far crescere.
* **Un trigger per tabella** (la forma di D9, «figlie da `pg_constraint`»): una funzione sola,
  `BEFORE INSERT OR UPDATE`, montata una volta per tabella figlia, che legge le FK della tabella da `pg_constraint` e
  controlla **solo le colonne che cambiano** (all'`UPDATE`, confronto `OLD`/`NEW` nel corpo). Un `UPDATE` che non tocca
  una FK costa la lettura del catalogo e nessuna query sui padri. Niente argomenti da tenere allineati: le FK le dice
  il catalogo, e una FK aggiunta domani è coperta senza rigenerare.
* ⛔ **La lettura del padre fuori dalla row security.** La FK controlla il padre senza RLS; un guard che lo legge con
  gli occhi di chi scrive troverebbe «inesistente» un padre di un'altra azienda che la FK accetta (linee guida
  trigger, «Un guard che decide su una riga correlata…»). Serve una lettura `SECURITY DEFINER` come
  `dbops.fn_trigger_padre_stato`, che oggi accetta solo i trigger require e chiede la colonna di stato: si
  **generalizza** quella (regola del 2), non se ne scrive una seconda.
* Le FK ereditate si lasciano alla radice, come fa l'ATTIVO: PostgreSQL clona il trigger di riga sulle partizioni.
* Le multicolonna (45): fuori dal primo giro, come per l'ATTIVO. Sono legami fra righe di dominio (il cliente verso
  il suo billing account con ruolo e utility), e il campo da accendere non è uno solo.

### 4.5 L'ordine rispetto a chi scrive la FK (domanda 5)

Gli scrittori `BEFORE` di una colonna FK della stessa tabella (`NEW.<col> :=`) sono **71 trigger**, sparsi in tutte
le fasi: `a01` (1), `a10` (39), `a15` (1), `a20` (11), senza fase (18: i `normalize`, i guard dei ruoli che
riscrivono `soggetto_ruolo_id`), `z10` (3: il magazzino proposto e il registro del DDT). E i **lettori** che
falliscono col proprio codice stanno anche loro in `z10` (`trgfn_doc_guard_emittente_ba`). Nessun nome viene dopo
tutti gli scrittori e prima di tutti i lettori.

Sul modello la domanda si scioglie: il BB giudica **la chiave che il chiamante ha scritto**. Un valore che scrive un
trigger del database lo scrive il database, che lo prende da un catalogo; se fosse inesistente sarebbe un difetto
del database, e lì il `23503` è la risposta giusta. Quindi il BB sta **presto**:

* dopo `a01` (la forma del valore) e dopo `a05` (l'immutabilità, che parla per prima: linee guida trigger,
  «Fra due guard che possono rifiutare la stessa riga…»);
* prima di ogni `a10`, perché i guard di valore leggono il padre, e prima dei lettori `z10`.

Proposta: fase **`a09`** (nella zona `a`, un numero libero: oggi `a06`-`a09` hanno solo i due `a07` dei parametri).
Effetto dichiarato: sulle 9 testate dei documenti un billing account inesistente passa da `E_BILLING_ACCOUNT_NOT_FOUND`
(404, senza campo) a `E_PADRE_INESISTENTE` (400, campo `billing_account_id`). Si presidia con un pgTAP di forma (il
nome del BB è minore, in `COLLATE "C"`, di ogni `a10` della tabella) e con uno di frase (`throws_like`) su una
testata.

### 4.6 Le guide, con l'esito

| Guida | Esito |
| --- | --- |
| `automazione-db` | **guida indietro** a giro fatto: una famiglia generata nuova (registro, montaggio, nome, fase); la frase «`E_PADRE_INESISTENTE` … succede solo su un require montato a mano su una chiave polimorfa» cambia sede. Si aggiorna nel giro |
| `generazione-cliente` | **guida indietro** se si ritira il guard (§«…nominano voci che esistono nei loro cataloghi»: la sede diventa il BB; il codice della garanzia secondo D-PI-3) |
| `gestione-dei-contatti` | **guida indietro** se si ritira il controllo del verbo (§«Come nasce un contatto» nomina `E_TIPO_CONTATTO_NON_TROVATO`); oggi la guida non dice che il cambio di tipo risponde `E_DATABASE` |
| `risorse-umane-e-accessi` | coerente: `fn_crea_risorsa_umana` resta |
| `uso-di-obsoleto`, `gestione-conti-bancari`, `gestione-degli-indirizzi` | coerenti: spento e ritirato restano ai require |
| `emittenti-fiscali`, nota `anagrafiche/_emittente-del-billing-account` | coerenti: descrivono il contratto della funzione di lookup, che non cambia; cambia chi parla prima sulla scrittura di un documento (§4.5) |
| `fatturazione`, `gestione-commesse`, `gestione-ddt`, `gestione-ordini` | coerenti: nominano il guard dell'emittente per la sua regola, non per il billing account inesistente |
| `architettura-permessi-e-autorizzazioni`, `storicizzazione-tabelle` | coerenti con D-PI-1 (b); con (a) il flag `lookup` prende un secondo significato, e la guida dei permessi lo dice |

Orfano: `anagrafiche.fn_indirizzo_elemento`. È un aiutante interno dei verbi degli indirizzi, non un concetto del
dominio: nessuna guida da scrivere.

### 4.7 Le decisioni (prese da Tid il 2026-12-03)

> ✅ **Tid, 2026-12-03: «accetto le proposte».** Tutte e cinque come proposte qui sotto. D-PI-3 comprende la
> **revoca** del codice proprio della garanzia (`E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, nato il 2026-12-01 nel brief del
> tipo di garanzia), che va `obsoleto_dal` nel giro insieme a `E_TIPO_CONTATTO_NON_TROVATO`.

* **D-PI-1 — il perimetro.** (a) le FK verso una tabella con `config.tabelle_gestibili.lookup`, il registro delle
  tendine che esiste già; (b) ogni FK monocolonna non ereditata. Proposta: **(b)**. Con la forma per tabella il
  costo non dipende dal numero delle FK, e «la sceglie una persona» non è una proprietà che il database sappia
  dire (§4.1): (a) lascerebbe fuori articolo, billing account, magazzino. ✅ **Deciso (b).**
* **D-PI-2 — chi monta.** (a) il framework, una regola nuova del registro delle automazioni, come l'ATTIVO; (b) a
  mano. Proposta: **(a)**, invariata. ✅ **Deciso (a).**
* **D-PI-3 — i codici propri.** Proposte di §4.3: la garanzia passa a `E_PADRE_INESISTENTE` (**revoca** del
  2026-12-01) e il guard del cliente si ritira; il controllo di `fn_crea_contatto` si ritira; il risolutore degli
  indirizzi e il verbo della risorsa umana restano; `E_BILLING_ACCOUNT_NOT_FOUND` resta alla funzione di lookup.
  ✅ **Deciso come proposto.**
* **D-PI-4 — la forma** (nuova). (a) un trigger per tabella che legge le FK da `pg_constraint`; (b) un trigger per
  FK. Proposta: **(a)**, la forma di D9 (§4.4); la lettura del padre fuori RLS generalizzando
  `dbops.fn_trigger_padre_stato`. ✅ **Deciso (a).**
* **D-PI-5 — la fase** (nuova). Proposta: **`a09`**, prima di ogni guard di valore e dopo l'immutabilità; il BB
  giudica la chiave scritta dal chiamante, non quella scritta da un trigger (§4.5). ✅ **Deciso `a09`.**

### 4.8 La richiesta che andrà al team BE/FE (al passo 7, non ora)

* censire le traduzioni del `23503` per nome della FK, e i lettori che contano su `E_DATABASE` per una chiave
  sbagliata: dopo il giro arriva `E_PADRE_INESISTENTE` con `campo`;
* sulle 9 testate dei documenti di vendita, un billing account inesistente risponde 400 con campo invece di 404
  (`E_BILLING_ACCOUNT_NOT_FOUND`): i lettori di quel codice sulla scrittura di un documento;
* con D-PI-3 (deciso il 2026-12-03), `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` e `E_TIPO_CONTATTO_NON_TROVATO` non arrivano più:
  i loro lettori.

## 5. Il giro (scritto e provato sullo scratch il 2026-12-03, applicato e committato lo stesso giorno)

### 5.1 I changeSet

| # | File | Che cosa |
| --- | --- | --- |
| -01 | `00_schema/dbops/…-create-automazione-padri-eccezioni` | il registro delle eccezioni, col motivo obbligatorio |
| -02 | `80_data/changelog/…-load-automazione-padri-eccezioni` + CSV | la prima eccezione: `dbops.error_log` |
| -03 | `20_code/dbops/…-create-fn-trigger-lettura-ammessa` | BB: «il trigger è del BB, la tabella è del proprietario» |
| -04 | `20_code/dbops/…-create-fn-padre-trovato` | BB: la riga padre esiste (e il suo stato), `VOLATILE` |
| -05 | `20_code/dbops/…-update-fn-trigger-padre-stato-dai-bb` | ritiro della copia: usa -03 e -04 |
| -06 | `20_code/dbops/…-update-fn-trigger-padre-stato-via-ponte-dal-bb` | ritiro della copia: usa -03 |
| -07 | `20_code/dbops/…-update-fn-trigger-figlie-presenti-dal-bb` | ritiro della copia: usa -03 |
| -08 | `20_code/dbops/…-create-fn-trigger-padri-mancanti` | la lettura DEFINER: la prima FK la cui chiave il padre non ha |
| -09 | `20_code/script/…-create-trgfn-padri-esistenti` | la funzione trigger |
| -10 | `20_code/dbops/…-create-fn-padri-esistenti-perimetro` | il perimetro: dovuto, vivo, azione |
| -11 | `20_code/dbops/…-create-fn-run-automations-padri-esistenti` | il runner (dal gemello CODICE_MAIUSCOLO) |
| -12 | `20_code/dbops/…-update-fn-regola-automazione-valida-padri-esistenti` | la regola dichiara il nome; testata ancorata con `%TYPE` |
| -13 | `20_code/maintenance/…-update-proc-automations-lock-columns-job-padri-esistenti` | il giro notturno; COMMENT riscritto coi cinque runner |
| -14 | `20_code/anagrafiche/…-drop-trgfn-clienti-guard-cataloghi` | ritiro del guard del cliente (D-PI-3) |
| -15 | `20_code/anagrafiche/…-update-fn-crea-contatto-tipo-dal-bb` | ritiro del controllo del tipo (D-PI-3) |
| -16 | `90_end/…-alter-registro-automazioni-regola-padri-esistenti` | il tipo di regola nel CHECK, e la regola |
| -17 | `90_end/…-converge-padri-esistenti` | la convergenza a ogni migrate (`runAlways`) |
| -18 | `90_end/…-comment-fk-clienti-tipi-garanzia-padri-esistenti` | il COMMENT della FK della garanzia |
| -19 | `90_end/…-drop-trgfn-ui-lista-preset-guard-pagina` | Q-PI-1 (a): ritiro del guard della misura del preset, e i COMMENT di colonna, FK, catalogo e `ui.fn_guard_misura_pagina` |
| -20 | `20_code/vendite/…-update-trgfn-event-log-deriva-scope-padri-esistenti` | Q-PI-1 (a): il commento del ramo del tipo e il COMMENT della derivazione del giornale; la logica non cambia |

CSV: `codici_errore.csv` (nuovo `E_PADRI_ESISTENTI`, `TECNICO`; ritirati `E_TIPO_CONTATTO_NON_TROVATO` e
`E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, `obsoleto_dal` 2026-12-03; la nota di `E_PADRE_INESISTENTE`),
`messaggi_errore.csv` (il messaggio di `E_PADRI_ESISTENTI`). Script: `guardrail_ddl_su_trigger_automazione.py`
conosce la famiglia nuova (suffisso e funzione).

### 5.2 Che cosa l'analisi non aveva visto, e come il giro lo tratta

* ⚠️ **La regola del 2 sulle letture dei guard.** Il controllo «trigger del BB, tabella del proprietario» era già
  scritto tre volte (`fn_trigger_padre_stato`, `_via_ponte`, `fn_trigger_figlie_presenti`); la lettura nuova sarebbe
  stata la quarta. Estratto in -03, le tre copie ritirate (-05 … -07). Per questo il range è salito a `-20` (Tid).
* ⚠️ **Tre casi in cui un controllo `BEFORE` direbbe più della FK**, e il BB tace: la FK **differibile** (il padre
  può arrivare più avanti nella transazione: è il caso della utility gestita, dove istanza e billing account
  nascono in fase DEFERRED), la riga che **nomina se stessa**, e il padre che il proprietario **non può leggere**
  (lo schema `django`, i cui privilegi li decide il provisioning, linee-guida-sql §11.9). E la lettura è
  `VOLATILE`: vede le righe che l'istruzione ha già scritto (un `INSERT` di più righe, un CTE), come la FK.
* ⚠️ **Un registro delle eccezioni serve**, come per ATTIVO e CODICE_MAIUSCOLO: `dbops.error_log` la scrive anche
  `zeroerp_log` via dblink, un ruolo senza `USAGE` su `dbops` e `script` (la stessa ragione della regola 25 del
  cleanup). Nessun'altra tabella dell'ambito è scritta direttamente da `zeroerp_log` o `zeroerp_job`
  (`information_schema.role_table_grants`, 2026-12-03).
* ⚠️ **La regola non può stare nel CSV del registro.** Su un database da zero il CSV si carica prima del CHECK sui
  tipi di regola (`90_end/20261109-75`, intoccabile), che la rifiuterebbe. La scrive -16, dopo aver allargato il
  CHECK; la sequenza dell'id si porta prima al massimo (il CSV scrive id espliciti). Lo dichiarano la nota della
  riga e la guida; il pgTAP la pretende accesa.
* ⚠️ **Il COMMENT della FK della garanzia nasce in `80_data`**: riscritto in `90_end` (-18), altrimenti su un
  database da zero tornerebbe il testo vecchio (linee-guida-sql §5d).
* ⭐ **D-PI-5, il debito dichiarato.** Su quattro tabelle i trigger scritti a mano portano un prefisso accorciato
  (`trg_oce_comp_…` su `vendite.offerte_commerciali_eccezioni_componenti`, `trg_emittenti_fiscali_ba_…`,
  `trg_resi_accrediti_…`, `trg_resi_riconsegne_…`): lì i loro `a10` vengono prima di `a09` (linee-guida-trigger, «Il
  prefisso rompe la fase»). Il presidio (test 9 del pgTAP) le tiene in un elenco chiuso che può solo calare; si
  chiude rinominandoli quando un cantiere riapre quelle tabelle. I guard `a00` del seed di primo impianto parlano
  prima, ed è giusto.

### 5.3 La prova sullo scratch (2026-12-03, `scripts/prova_changeset.py`)

* L'estratto di -01 … -20 (il CSV delle eccezioni simulato con uno YAML nello scratchpad) gira per intero, la
  convergenza monta i trigger, e il catalogo resta identico dopo il ROLLBACK.
* `dbops/test-padri-esistenti-v1` (nuovo, 34 asserzioni): 34 verdi con l'estratto. Costruisce i casi: chiave verso
  una UNIQUE non PK, FK differibile, riga che nomina se stessa, CTE, partizione, FK `NOT VALID`, eccezione, FK
  tolte, regola spenta, RIGENERA, nome lungo.
* Il lotto dei pgTAP toccati (chi asseriva `23503`, chi nomina le funzioni cambiate, i codici ritirati, il registro
  delle regole): **27 file riscritti**, tutti verdi con l'estratto. Sono le asserzioni che provavano «la FK
  rifiuta» con `23503`: ora provano `E_PADRE_INESISTENTE`, con una riga di commento che dice perché.
* Rosso che c'era già, non del giro: `anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` si interrompe al 28
  (il guard del seed di primo impianto rifiuta il `DELETE` del parametro), con e senza l'estratto; 11-27 verdi.
* Rosso trovato da Tid su dbdev dopo l'apply (2026-12-03), che lo scratch non poteva vedere (non ha emittenti: la
  fixture saltava): `vendite/test-event-log-deriva-scope` scriveva chiavi **finte** (-9, -1) nelle colonne che la
  derivazione `a10` sovrascrive, e la `a09` le rifiuta prima. Il test 2 ora passa un emittente e un utente **altri ma
  esistenti** (salta se l'emittente è uno solo): prova ancora che il chiamante non impone il perimetro. Verde col
  runner su dbdev, coi test 1-3 eseguiti. ⚠️ Effetto sul modello, da sapere: una chiave inesistente scritta dal
  chiamante in una colonna che un trigger successivo ricalcola ora è rifiutata, invece che sovrascritta in silenzio.
  È coerente con la regola (la `a09` giudica ciò che scrive chi chiama), e nessun chiamante del programma passa quelle
  colonne (`fn_log_event` non le espone).
* ⚠️ Prova parziale, da dichiarare: da owner (la RLS non si applica: la lettura fuori RLS la provano, come app, i
  test del cliente); e su un lotto scelto per parola, non sulla suite intera. Il giro tocca ogni tabella con una
  FK: **la suite intera la lancia Tid all'apply** (passo 6).

### 5.4 I presidi trasversali

52 pgTAP di presidio sul catalogo (nomi e fasi dei trigger, COMMENT al presente, `%TYPE`, riferimenti morti,
codici d'errore, DEFINER e `search_path`, registri delle automazioni), con e senza l'estratto: nessun rosso nuovo,
tranne `dbops/test-definer-senza-public-v1` (la lettura DEFINER nuova nasce eseguibile da PUBLIC). È la forma
attesa: negli schemi del loop dei grant la DEFINER nuova perde PUBLIC dal loop (`90_end/ci_apply/20260205-41`),
non dal suo changeSet, come le letture gemelle. Con il loop in coda all'estratto il presidio è verde.
⚠️ Su dbdev, fra l'apply e il primo giro di `ci_apply`, la lettura resta eseguibile da PUBLIC.

I cancelli statici (`scripts/guardrail_*.py`) sono verdi sul giro.

### 5.5 Le guide, con l'esito del giro

| Guida | Esito |
| --- | --- |
| `automazione-db` | aggiornata: §4.10 nuova; Vedi anche, runner, panoramica, frase del require ATTIVO, job notturno |
| `linee-guida-trigger` | aggiornata: la famiglia fra i trigger generati e nella checklist; la chiave inesistente non si ricopia in un guard `a10` |
| `generazione-cliente`, pagine `manual` di `clienti` e `tipi_garanzia` | aggiornate: il guard ritirato, `E_PADRE_INESISTENTE` anche per la garanzia |
| `gestione-dei-contatti`, pagina `manual` di `fn_crea_contatto` | aggiornate: il tipo inesistente alla nascita come in modifica |
| le altre di §4.6 | coerenti, come dall'analisi |
| `configurazione-liste`, `audit-e-tracciabilita`, `messaggi-audit`, `storicizzazione-tabelle`, `tx_id_implementation_guide` | coerenti (`/verifica-db`, 2026-12-03: le trova `guide_coinvolte.py` sugli oggetti del giro e §4.6 non le nominava). Le quattro del registro descrivono i propri tipi di regola, e uno nuovo non le cambia; `configurazione-liste` §2.6 dice «solo una misura del catalogo» senza nominare il guard ritirato |

La doc auto-generata (`dbzero/<schema>/funzioni`, `tabelle`) la rigenera Tid dopo l'apply.

### 5.6 Le domande per Tid (decise il 2026-12-03)

* **Q-PI-1 — due frasi proprie che il BB ora precede** (trovate dai test, non dall'analisi). Sul preset delle
  liste, `ui.fn_guard_misura_pagina` diceva «La misura di 15 righe per pagina non è ammessa», con le misure
  ammesse; sul giornale eventi, la derivazione `a10` diceva che il tipo d'entità non si sa dove collocare. Ora
  parla prima `E_PADRE_INESISTENTE`, col campo. Il guard delle misure resta per la preferenza dell'utente (jsonb,
  senza FK); la frase del giornale serviva a chi sviluppa (`fn_log_event` lo chiama il programma). (a) va bene il
  codice comune, come per la garanzia (i test sono già scritti così); (b) le frasi proprie tornano, e serve
  un'eccezione per **colonna**, che il registro oggi non ha. Proposta: **(a)**, coerente con D-PI-3.
  ✅ **Deciso (Tid, 2026-12-03): (a)**, il codice comune; le frasi proprie non tornano.
  **Fatto (2026-12-03), provato sullo scratch:**
  * il **preset**: il guard `ui.trgfn_ui_lista_preset_guard_pagina_dimensione` aveva un ramo solo, la misura che il
    catalogo non ha, e la `a09` lo precede sempre: copia irraggiungibile, si ritira (-19, in `90_end` perché il
    trigger nasce lì e da zero la sua precondizione pretende la funzione). `ui.fn_guard_misura_pagina` resta alla
    preferenza; i COMMENT che nominavano il guard del preset sono riscritti. `ui/test-misure-pagina-v1`: il 18
    asserisce chi giudica la misura (`a09` sul preset, `a10` sulla preferenza) e che il guard non c'è più. Verde
    con l'estratto, tranne il 16, rosso da owner per costruzione;
  * il **giornale eventi**: la derivazione `a10` resta, perché risponde ancora al tipo che il catalogo **ha** ma
    che il giornale non sa collocare (modo NULL, come `TASK_RUN`) o che è obsoleto, casi che la FK non vede.
    Cambiano solo il commento del ramo e il COMMENT (-20) e la nota del codice nel catalogo degli errori.
    `vendite/test-event-log-deriva-scope`: nuovo 5-bis, `TASK_RUN` → `E_EVENT_LOG_ENTITY_TYPE_IGNOTO` (il ramo
    non era provato); plan 8, verde;
  * pagine `manual`: `lista_preset`, `misure_pagina`, `fn_guard_misura_pagina`,
    `trgfn_ui_lista_preset_guard_ordinamento`; la pagina della funzione ritirata è tolta.
* **Q-PI-2 — la suite intera.** Il giro cambia ogni tabella con una FK di una colonna; la prova ha coperto il lotto
  scelto per parola. Proposta: la suite intera dei pgTAP all'apply, prima del commit.
  ✅ **Deciso (Tid, 2026-12-03): sì**, la suite intera all'apply.

### 5.7 La richiesta al team BE/FE (al passo 7)

Con l'elenco dei file noti, che non chiude il censimento (AGENTS.md, «Una garanzia ritirata si censisce…»):

* **censire i lettori che contano su `E_DATABASE` / `23503` per una chiave sbagliata**, comprese le traduzioni per
  nome della FK: dove la FK è di una colonna e non differibile arriva `E_PADRE_INESISTENTE` (`DATO_ERRATO`, 400)
  col `campo` e i valori di contesto `parent_table`, `child_table`, `ref_col`, `ref_val`;
* sulle 9 testate dei documenti di vendita, un billing account che non esiste risponde 400 con `campo` =
  `billing_account_id`, non più 404 `E_BILLING_ACCOUNT_NOT_FOUND`: censire i lettori di quel codice sulla
  scrittura di un documento;
* `E_CLIENTE_GARANZIA_TIPO_INESISTENTE` e `E_TIPO_CONTATTO_NON_TROVATO` sono ritirati: censire i lettori (noti:
  `apps/anagrafiche/services/contatti_service.py`, `apps/core/services/error_policies_generated.py`,
  `error_messages_fallback.py`; trovati da `/verifica-db` il 2026-12-03:
  `docs/it/backend/anagrafiche/manual/api_clienti.md` righe 111 e 187, la riga del codice della garanzia;
  la riga `crea_contatto_validato` del catalogo BB backend, che elenca `E_TIPO_CONTATTO_NON_TROVATO` fra i rifiuti
  del verbo, con l'indice rigenerato); `E_PADRI_ESISTENTI` (`TECNICO`) è nuovo, e nasce solo dal motore;
* ~~il padre del billing account (`parent_account_id`) che non esiste risponde `E_PADRE_INESISTENTE`~~ — **ritirato il
  2026-12-03** (§5.9): con `20261203-05` la `a09` tace sull'autoriferimento, e il padre inesistente risponde ancora
  `E_PARENT_NON_RAGGIUNGIBILE`, come prima del giro. Sul padre del billing account non cambia niente per il BE;
* le guide applicative che descrivono questi errori, se ce ne sono;
* **il preset delle liste (Q-PI-1 (a))**: una misura fuori catalogo sul preset risponde `E_PADRE_INESISTENTE`
  (400, `campo` = `pagina_dimensione`), non più `E_UI_MISURA_PAGINA_NON_AMMESSA`, che resta alla preferenza.
  File noti: `apps/ui/tests/db/test_misure_pagina_db.py` (`test_preset_con_misura_fuori_catalogo_400`
  asserisce il codice vecchio, e diventa rosso all'apply), il commento in
  `apps/ui/services/lista_preset_admin_service.py` (`# … guard + FK: E_UI_MISURA_PAGINA_NON_AMMESSA`),
  `docs/it/backend/ui/manual/api_ui_admin_personalizzazioni.md` (righe del codice sul preset),
  `docs/it/backend/ui/manual/api_ui_liste.md` e la riga del catalogo BB backend
  (`E_UI_MISURA_PAGINA_NON_AMMESSA` — «guard DB su preset e preferenza»), con l'indice rigenerato;
* il giornale eventi: `E_EVENT_LOG_ENTITY_TYPE_IGNOTO` resta, ma solo per il tipo a catalogo non giornalabile o
  obsoleto; il tipo che il catalogo non ha risponde `E_PADRE_INESISTENTE` (`campo` = `entity_type`). Nessun
  file BE da cambiare trovato (`apps/vendite/db/_event_log_repo_mixin.py` lo cita come esempio, resta vero).

### 5.8 La verifica (`/verifica-db`, 2026-12-03, sul giro applicato)

Meccanica a posto: nessun numero doppio, id e `logicalFilePath` allineati, un changeSet per file; dei file già
pushati cambiano solo i due CSV di `80_data`. Le tre letture riscritte (-05 … -07) sono fedeli al corpo di prima.
Pre-commit verde. Il giro è applicato: ciò che tocca un changeSet è una domanda, non una correzione.

**Corretto nella verifica:**

* ⚠️ **Un lettore non censito, rosso all'apply.** `anagrafiche/test-billing-account-guard-cf-confrontabile-v1`, test
  6: «padre inesistente → `E_PARENT_NON_RAGGIUNGIBILE`». La `a09` lo precede (la FK del padre del billing account
  non è differibile), e la frase diventa «La riga a cui si collega non esiste.». Rosso sullo scratch col giro
  montato; ora asserisce `E_PADRE_INESISTENTE`, e torna 6/7 da owner (il 5 è il rosso da owner dichiarato). Il
  brief di T11 l'aveva segnalato (§35.1 di `brief-db-revisione-anagrafiche`, «Un fatto … per l'altro brief»), e §4.2
  non lo aveva preso. Con lui la nota di `E_PARENT_NON_RAGGIUNGIBILE` in `codici_errore.csv` e la scheda `manual`
  del guard: il codice resta al padre che esiste fuori perimetro.
* **Il presidio di frase promesso in §4.5.** `dbops/test-padri-esistenti-v1` 35: una testata d'ordine con un
  billing account inesistente risponde `E_PADRE_INESISTENTE` sul campo, prima del guard dell'emittente. Plan 35,
  35/35 sullo scratch.
* La nota di `E_PADRE_INESISTENTE` in `codici_errore.csv` si contraddiceva («con una FK dichiarata non succede», poi
  «lo solleva soprattutto la `a09`»): riscritta al presente.
* `automazione-db` §4.10 diceva «vede le righe già scritte, come la FK»: ora dice il limite di Q-PI-3.
* Le guide che lo script trova e §4.6 non nominava (§5.5) e i file BE mancanti di §5.7.

**Le domande per Tid:**

* **Q-PI-3 — il riferimento in avanti nella stessa istruzione.** La FK non differibile giudica a fine istruzione;
  la `a09` riga per riga. In un `INSERT` di più righe su una tabella che nomina se stessa (17 FK, fra cui
  `billing_account.parent_account_id`, `config.unita_organizzative.parent_id`, `magazzino.ubicazioni.parent_id`), una
  riga che punta a una riga più avanti nell'elenco la FK l'accetta e la `a09` la rifiuta con `E_PADRE_INESISTENTE`.
  Provato sullo scratch con una tabella costruita: `INSERT … VALUES (1, 2), (2, NULL)` rifiutato col trigger,
  accettato senza. Lo stesso vale per un CTE che scrive la figlia **prima** del padre. Fatto datato (2026-12-03):
  nessuna funzione del DB scrive oggi un albero in un'istruzione sola (`prosrc`), e il BE non è stato letto. Sul
  modello il caso esiste. (a) La `a09` tace sulle FK verso la propria tabella, e lì parla la FK (`23503`): si perde il
  campo sul solo autoriferimento. (b) Resta così, e il limite è dichiarato: chi scrive un albero mette i padri prima,
  come dice ora la guida. Proposta: **(a)**. Un controllo `BEFORE` che rifiuta ciò che la FK accetta non dice
  «prima» la stessa cosa, ne dice un'altra; il CTE con la figlia prima del padre resta un limite dichiarato. Con (a)
  serve un changeSet nuovo su `dbops.fn_trigger_padri_mancanti`, col suo COMMENT, che oggi dice «come la FK».
  ✅ **Deciso (Tid, 2026-12-03): (a).** Il changeSet lo scrive una sessione DB nuova, col via e il range di Tid
  (passo 6-bis): la lettura salta le FK verso la propria tabella (o la radice della partizionata), il COMMENT lo dice,
  `dbops/test-padri-esistenti-v1` costruisce il caso (`INSERT … VALUES (1, 2), (2, NULL)` passa, una chiave
  inesistente sull'autoriferimento risponde `23503`), e `automazione-db` §4.10 passa dal limite dichiarato al
  silenzio sull'autoriferimento. Il CTE con la figlia scritta prima del padre resta un limite dichiarato.
* **Q-PI-4 — inesistente e fuori perimetro non sono più una risposta sola.** La `a09` legge il padre fuori dalla RLS,
  come la FK. Prima, sulle testate dei documenti e sul padre del billing account, un id inesistente e un id di
  un'altra azienda davano lo stesso rifiuto (`E_BILLING_ACCOUNT_NOT_FOUND`, `E_PARENT_NON_RAGGIUNGIBILE`). Ora il
  primo risponde `E_PADRE_INESISTENTE` (400) e il secondo il codice di prima: chi scrive un id a mano può sapere,
  dalla risposta, se quell'id esiste presso un altro emittente. Nessun id e nessun dato compare nelle risposte (la
  frase non ha valori; padre e valore stanno nel diario degli errori): l'id lo sceglie chi prova. La FK lo diceva già
  con `23503` dove nessun guard parlava prima. (a) Va bene; (b) sulle FK verso un padre con la RLS accesa la `a09`
  tace (si perde il campo su 252 FK su 936, catalogo di dbdev, 2026-12-03); (c) un controllo con gli occhi di chi
  scrive su ogni FK verso una tabella protetta, cantiere a sé.
  ✅ **Deciso (Tid, 2026-12-03): (a), per scelta.** Le aziende di un'installazione sono di uno stesso gruppo:
  sapere che un id esiste presso un'altra non è ritenuto un problema. Lo dice la guida `automazione-db` §4.10.
  ⚠️ Correzione alla prima stesura di questa domanda: `api_emittenti_fiscali` («i due casi sono uno solo») e
  `api_vendite_form_defaults` descrivono le **letture** per billing account (il lookup dell'emittente, i default del
  form), dove la risposta resta una sola. Le due risposte diverse sono solo sulle **scritture**, già nella richiesta
  di §5.7 (secondo e quarto punto).

### 5.9 La suite intera, e il changeSet `20261203-05` (2026-12-03)

La suite intera di Tid, dopo l'apply (Q-PI-2), ha dato 31 file rossi. La causa è una sola, la `a09`; prima del giro
nessuno era rosso. Li ho rilanciati uno alla volta con `testpgtap.sh` per leggerne il dettaglio.

**A. Il padre sotto row security anche per il proprietario: 12 `ERRORE_FIXTURE` di `rls/`, più il 13 di
`rls/test-rls-documenti-satelliti`.** Quei test girano da owner con `FORCE ROW LEVEL SECURITY` sul padre, locale alla
transazione. La lettura passava da `dbops.fn_padre_trovato`, che con un padre filtrato anche per chi esegue solleva
`E_DBOPS_CHIAMATA_NON_VALIDA`: ogni scrittura della figlia si fermava. Per i require di ATTIVO quel rifiuto è giusto,
perché la loro lettura è una garanzia; per la `a09` no, perché dice prima ciò che la FK dice comunque, e la FK legge
senza RLS. Ora tace, come sul padre che il proprietario non può leggere. Fatto datato (2026-12-03): `FORCE` non c'è
nello schema, solo in 44 pgTAP.

**Il changeSet `20261203-05`** (`20_code/dbops/…-update-fn-trigger-padri-mancanti-tace-autoriferimento-e-rls`), con
Q-PI-3 (a): la lettura salta ogni FK verso la propria tabella o la radice della partizionata, e ogni padre su cui
`row_security_active` è vero per il proprietario. COMMENT riscritto. Ha chiuso anche il 9 di
`vendite/offerte_commerciali/test-offerte-revisione-radice` (`revisione_padre_id` è un autoriferimento: torna a
parlare il guard della revisione). Il guard di `fn_padre_trovato` resta.

* `dbops/test-padri-esistenti-v1`: plan 40 (prima 35; la riga `plan()` era rimasta a 35, trovato da Tid su dbdev). 21b e 21c (Q-PI-3: il riferimento in avanti passa, l'autoriferimento
  inesistente è `23503`), 36-38 (padre sotto `FORCE`: la chiave che esiste passa, quella che non esiste è `23503`,
  e `fn_padre_trovato` per ATTIVO rifiuta ancora).
* Prova sullo scratch (`prova_changeset.py`): `test-padri-esistenti-v1` 40/40 con l'estratto (4 rossi senza, i casi
  nuovi); i 12 file di `rls/`, `test-rls-documenti-satelliti` e `test-offerte-revisione-radice` verdi a piano pieno
  con l'estratto, interrotti o rossi senza.
* Guida `automazione-db` §4.10: l'elenco dei casi in cui tace, con l'autoriferimento e il padre letto in parte; il
  limite che resta è il CTE che scrive la figlia prima del padre, su due tabelle.

**B. I presidi del numero di trigger** (`contratti`, `ddt`, `ordini` e `preventivi-righe-componenti`): +1, il trigger
generato; nei preventivi `trgfn_padri_esistenti` esce dall'elenco dei presidi bespoke, come il require di ATTIVO.

**C. Il codice comune che parla prima, effetto deciso:** `test-fn-crea-fornitore-v1` 20 (D-PI-3),
`test-lotto-dell-azienda-v1` 13 (Q-PI-4 (a): il lotto inesistente non risponde più come quello altrui),
`test-movimenti-vincoli-v2` 2, `test-proiezione-stato-sorgente` 7. Nessuna copia da ritirare: `E_SORG_CONF` resta
alla sorgente spenta o non configurata, e il guard del verdetto ha un ramo solo (`is_verdetto` diverso da vero).
Nei 22-24 della proiezione l'esito ora è uno vero non verdetto, perché quei test provano il guard, non la chiave.

**D. Fixture che arrivavano a un guard successivo con una chiave finta**, ora costruite con chiavi vere:
`test-parameter-overrides-categoria-cliente-v1` 14 (l'utente del contesto), `test-documenti-generati` 4 (un'azienda
costruita), `test-documenti-versione-contesto-v1` 13 (il tipo `CONTRATTO`), `test-grammatica-note-target-tipo-v1`
10 (la riga di un altro ordine, costruito), `test-fn-create-contratto-v1` 8 (prova l'atomicità: cambia la frase
attesa). `test-documenti-generati-eventi` 16 documentava «un id inesistente è fuori dal perimetro di chiunque»
(`42501`): ora risponde `E_PADRE_INESISTENTE`, come deciso in Q-PI-4 (a); il documento di un'altra azienda resta al
perimetro, e lo prova `rls/test-rls-documenti-satelliti`.

Rilanciati su dbdev con `testpgtap.sh` (2026-12-03): verdi tutti i file di B, C e D, tranne il caso di Q-PI-6. Già verdi
da soli: `test-billing-account-guard-cf-confrontabile-v1` (corretto in §5.8) e `test-user-emittenti-fiscali-immutable`.

**Q-PI-6 — l'immutabilità in `a10` che la `a09` precede.** `test-documenti-generati` 8 (`template_versione_id`) e
`test-documenti-generati-file` 9 (`documento_generato_id`) cambiano una FK immutabile verso un id che non esiste, e
attendono il rifiuto dell'immutabilità. Ora risponde la `a09`: i due guard si chiamano `…_a10_protect_snapshot_upd` e
`…_a10_protect_file_upd`. Le linee guida dei trigger dicono «fra due rifiuti possibili, parla prima l'immutabilità»,
in `a05`: i test avevano ragione, la fase dei guard no. Il difetto c'era già, e la `a09` lo rende visibile. Il
censimento per nome trova 160 trigger d'immutabilità in `a10` (`lock_columns`, `protect_*`, `…immutabil…`, compresi i
nomi storici). Il caso tocca solo quelli che proteggono una colonna FK.
(a) I due test si costruiscono con un id che esiste, e il difetto di fase diventa un cantiere a sé: l'immutabilità in
`a05`, a partire dal template di LOCK_COLUMNS. (b) Lo si corregge qui, rinominando i due guard di `documenti` in `a05`,
e il resto va nel cantiere. Proposta: **(b)**, con un changeSet in più: i due test restano come sono, perché dicono
la regola giusta, e il cantiere generale si apre come brief nuovo.
✅ **Deciso (Tid, 2026-12-03): (b).** Fatto lo stesso giorno: `20261203-06`
(`20_code/documenti/…-rename-trg-documenti-generati-protect-a05`) rimonta i due trigger in `a05`
(`trg_documenti_generati_a05_protect_snapshot_upd`, `trg_documenti_generati_file_a05_protect_file_upd`), stesse
funzioni e stessi eventi, coi COMMENT riscritti (DROP e CREATE li perdono). Sono gli unici montaggi delle due funzioni
dalla nascita (`20260501-05`). I due test restano come sono; le note di fase nelle loro testate sono aggiornate.
Il gemello `trg_template_asset_a10_protect_file_upd` protegge solo colonne del file, nessuna FK: la `a09` non lo
precede, e resta al cantiere generale. Prova sullo scratch con `-05` e `-06`: `test-documenti-generati` 13/13 e
`test-documenti-generati-file` 15/15 (senza: rossi l'8 e il 9), `test-padri-esistenti-v1` 40/40,
`test-comment-al-presente-v1` e `test-corpo-funzione-senza-commenti-v1` invariati e verdi; cancelli statici verdi.
Guida `documenti-e-stampe`: coerente (dice la regola, non la fase).

**Dopo l'apply di `20261203-05` (Tid, 2026-12-03): `anagrafiche/test-billing-account-guard-cf-confrontabile-v1` 6
rosso.** È l'effetto di Q-PI-3 (a), e §5.8 non l'aveva visto: `parent_account_id` punta alla stessa tabella, la `a09`
ora tace, e il padre inesistente torna al guard `z10`, che lo legge con la RLS di chi scrive e risponde
`E_PARENT_NON_RAGGIUNGIBILE`, come il padre fuori perimetro. Il test 6 torna ad asserire quel codice. Con lui
cambiano: la nota di `E_PARENT_NON_RAGGIUNGIBILE` in `codici_errore.csv` e la scheda `manual` del guard (che dicevano
«l'inesistente lo rifiuta prima la `a09`»), la guida `automazione-db` §4.10 (il padre del billing account esce dal punto
di Q-PI-4 e da quello degli alberi), e la richiesta di §5.7, dove il quarto punto è ritirato. Q-PI-4 resta vero sulle
testate dei documenti; sul padre del billing account inesistente e altrui sono di nuovo una risposta sola.

**Dopo l'apply (Tid, 2026-12-03): `vendite/test-listini-righe-comp-guard-coerenza-bom-v1` 3 rosso**, fuori dall'elenco
della prima corsa. Stesso caso del gruppo C: il componente inesistente lo dice la `a09`. Il test 3 ora asserisce la
sua frase; il Guard 1 non è una copia, perché resta al componente non attivo e alla chiave `NULL`. Verde su dbdev.

**Chiusura del passo 6 (Tid, 2026-12-03):** `20261203-05` e `-06` applicati su dbdev, suite intera dei pgTAP verde, doc
auto-generata rigenerata. Il commit porta il giro intero; la richiesta di §5.7 (col quarto punto ritirato) passa al team
BE/FE.

**Dopo il commit (Tid, 2026-12-03): `config/test-user-emittenti-fiscali-immutable` 1 rosso solo su `zeroerp_ruoli`.**
La fixture pescava due emittenti attivi e, con uno solo (lo scratch), l'`UPDATE` scriveva `-1`: la `a09` lo rifiuta prima
del lucchetto di colonna `a10_lock_emittente_upd`. È il gruppo D, e insieme il caso di Q-PI-6: LOCK_COLUMNS sta in `a10`,
e quando il cantiere dell'immutabilità lo porterà in `a05` il lucchetto parlerà prima anche su una chiave che non esiste.
Il secondo emittente ora si costruisce (`dbops.fn_pgtap_crea_emittente`). Verde sullo scratch e su dbdev.

## 6. Il ritorno BE/FE (passo 7): il censimento (sessione BE, `dev/backend-tid`, 2026-12-03)

Fatto all'arrivo del giro, prima di cominciare (AGENTS.md, «Una garanzia ritirata si censisce…»). **Nessun lettore
chiede qualcosa al DB**: tutto ciò che segue è lavoro BE/FE. Il catalogo letto è quello di dbdev, il 2026-12-03.

### 6.1 Il trasporto: `E_PADRE_INESISTENTE` arriva al client con codice e campo

La `a09` solleva `P0001` (codice in `CONSTRAINT`, colonna in `COLUMN`), che Django consegna come `InternalError` e non
come `IntegrityError`. Sono stati letti tutti i punti che intercettano `DatabaseError` attorno a una scrittura (pratiche,
catalogo, commesse, listini, contratti, amm_software, core): **nessuno copre il codice o perde il campo**. Tutti passano
da `diagnostica_db` (`ErrorManager.raise_from_database_error`, `translate_db_errors`, oppure il `raise` fino al
middleware). Gli helper che decidono per SQLSTATE (`rifiuto_integrita`, `utility_gestita`, la conversione UoM)
intercettano solo `IntegrityError`: il `P0001` li attraversa intatto. Il frontend non instrada su nessuno dei codici
toccati (`E_VENDITE_FK`, `E_ANAG_FK`, `E_NOTA_*`, `E_DATABASE`): legge `fields` in modo generico.

⚠️ Il caso opposto si apre sui test che chiamano il **service** e non l'API: lì il `P0001` esce come `InternalError`
nudo, non come `ServiceError`, perché a tradurlo è il middleware (cinque ERROR di §6.4).

### 6.2 Le mappe «nome della FK → messaggio» dei service

Il codice non di test cita 160 nomi `fk_*` in 33 file. Ognuno è stato classificato sul catalogo (`pg_constraint`:
colonne, differibile, autoriferimento, `a09` montata sulla figlia).

* **Ramo irraggiungibile**: una voce della mappa per la **scrittura della figlia** su una FK di una colonna, non
  differibile, non autoriferita, con la `a09` montata. Prima traduceva il `23503`; ora parla prima la `a09`. Sono le
  mappe di: `ui` (preset, colonna, permesso di colonna), `pagamenti` (enti d'incasso, distinte, sistemazioni),
  `pratiche`, `magazzino` (anagrafiche, inventari, rettifiche), `documenti` (versioni di template), `catalogo` (tipo
  UoM, conversioni), `config` (utility e tipi di ruolo, tipi di ruolo e tipi d'indirizzo), `anagrafiche` (conti
  bancari, regime di fornitore ed emittente, categorie e listini), `vendite` (famiglie, resi, commesse, promo, DDT,
  listini, offerte, registri, contratti, ordini, note partizionate), `amm_software` (override, profilo del reparto).
* **Ramo vivo, resta**:
  * le cancellazioni del padre: `lista_definizione_admin_service.delete_definizione` e
    `lista_colonna_admin_service.delete_colonna`. Il `23503` lì è del padre ancora nominato, e la `a09` non lo vede;
  * le FK di più colonne: le `*_ba_coppia`, `fk_ddt/ordini/resi_ba_cliente`, le sette `*_utility_gestita` (BB
    `utility_gestita`), `fk_ui_lista_preset_colonna_colonna_della_lista`, `fk_listrighe_comp_articoli_comp_temporal`,
    `fk_user_override_oggetti_catalogo`;
  * gli autoriferimenti, su cui la `a09` tace (Q-PI-3 (a)): `fk_contratti_parent`, `fk_mag_ubicazioni_parent`.
* **Nomi che il catalogo non ha**: `fk_listini_utility` (listini), `fk_vendite_contabili_centro` e
  `fk_vendite_contabili_ente` (distinte). Erano già morti prima del giro.
* ⚠️ **Tre campi che la `a09` non sa dire.** La mappa accendeva una chiave del payload diversa dalla colonna, perché la
  colonna FK è un elemento di una lista: `colonne` (preset, `fk_lista_preset_colonna_lista_colonna` → `colonna_id`),
  `aree` e `azioni` (profilo del reparto, `fk_profili_accesso_aree_area` → `area_id`,
  `fk_profili_accesso_azioni_azione` → `azione_id`). Oggi il client riceve il campo `area_id`, che nella maschera non
  c'è, e l'input non si accende più. È la sola regressione visibile del giro. Gli altri campi dichiarati coincidono
  con la colonna.

### 6.3 Codici ritirati, codice nuovo, preset

* `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, `E_TIPO_CONTATTO_NON_TROVATO`: restano nei ripieghi
  (`error_messages_fallback.py`), nelle policy generate e nei commenti di `clienti_service` e `contatti_service`. Restano
  anche in `api_clienti.md` (righe 111 e 187) e nella riga `crea_contatto_validato` del catalogo BB.
* `E_PADRI_ESISTENTI` (`TECNICO`): manca nelle policy generate e nei ripieghi.
* Il preset delle liste (Q-PI-1 (a)): `test_misure_pagina_db`, il commento in `lista_preset_admin_service`,
  `api_ui_admin_personalizzazioni.md`, `api_ui_liste.md` e la riga `E_UI_MISURA_PAGINA_NON_AMMESSA` del catalogo BB
  (con l'indice).
* `E_BILLING_ACCOUNT_NOT_FOUND`: i lettori nel BE sono tutti **letture** (default del form, pricing, parametri, lookup
  dell'emittente, BA preesistente del cliente). Nessuno legge il codice sulla scrittura di una testata: coerente, niente
  da cambiare.
* `E_EVENT_LOG_ENTITY_TYPE_IGNOTO`: coerente, come diceva §5.7.

### 6.4 I test sul DB vero (`ZEROERP_TEST_DB_E2E=1`, moduli `tests/db`, 2026-12-03): 12 rossi, tutti della `a09`

| Test | Atteso → arriva |
| --- | --- |
| `ui/test_misure_pagina_db` (preset) | `E_UI_MISURA_PAGINA_NON_AMMESSA` → `E_PADRE_INESISTENTE` |
| `vendite/test_commessa_testata_db` (responsabile inesistente) | `E_VENDITE_FK` → `E_PADRE_INESISTENTE` |
| `vendite/test_listino_kit_periodicita_db` | il campo in `context.field` → arriva in `fields` |
| `vendite/test_lotto_job_stato_db` | `E_LOTTO_PARAMETRO_NON_COERENTE` → `E_PADRE_INESISTENTE`: come il gruppo C di §5.9; il guard della matrice resta per lo stato del vocabolario non raggiungibile, quindi non è una copia |
| `documenti/test_versione_contesto_db` (3 sottotest) | `E_DOCUMENTI_VALIDATION` → `E_PADRE_INESISTENTE` |
| `anagrafiche/test_regime_fiscale_conferma_db` (2), `test_regime_fiscale_spento_db` (2), `catalogo/test_articoli_ammessi_db` (1) | `ServiceError` atteso dal service → arriva un `InternalError` nudo (§6.1): via API è un 400 col campo |

I test con un `IntegrityError` finto (`make_integrity_error("23503", vincolo=…)`) sulle voci di §6.2 sono verdi, ma
provano un ramo che non si raggiunge più: vanno insieme alle voci.

### 6.5 Le guide

`automazione-db` §4.10 dice già che le traduzioni del `23503` per nome di FK non servono più: coerente. Nessuna guida
nomina `E_VENDITE_FK`, `E_ANAG_FK`, `E_NOTA_*`. Le pagine `manual` di `backend/` toccate sono quelle di §6.3.

### 6.6 Le decisioni per Tid

* **D-BE-1, le voci irraggiungibili delle mappe.** (a) Si ritirano nello stesso giro, coi loro test finti. Il messaggio
  di dominio («Magazzino non valido.») cede il posto alla frase comune col campo, come D-PI-3 e Q-PI-1 (a). (b)
  Restano. Proposta: **(a)**. È codice che non si esegue, e i test verdi su quel ramo dicono il falso. Vanno via anche i
  tre nomi che il catalogo non ha.
* **D-BE-2, i tre campi di una lista** (`colonne`, `aree`, `azioni`). (a) Il BB `translate_db_errors` (e
  `map_integrity_error`) accetta una mappa «colonna del DB → chiave del payload», applicata ai `fields` che arrivano
  dal DB; la usano i due service. (b) Si accetta la perdita: il messaggio arriva, l'input non si accende. Proposta:
  **(a)**. È una modifica di un BB condiviso (regola del 2): la dichiaro qui e aspetto l'ok.
* Il resto (§6.3, §6.4) è allineamento senza scelte: si fa nello stesso giro.

> ✅ **Deciso (Tid, 2026-12-03): D-BE-1 (a), D-BE-2 (a).**

### 6.7 L'allineamento BE/FE (fatto e committato il 2026-12-03, sessione BE)

* **D-BE-2, il BB.** `campi_nel_payload` e il parametro `campi_payload` di `map_integrity_error`,
  `translate_db_errors` e `make_db_errors_translator` (`core/services/payload_helpers.py`). Lo usano il
  profilo del reparto (`area_id` → `aree`, `azione_id` → `azioni`) e la composizione del preset
  (`colonna_id` → `colonne`). La composizione passa da `map_integrity_error` a `translate_db_errors`, perché
  il `P0001` non è un `IntegrityError`. Catalogo BB e indice aggiornati.
* **D-BE-1, il ritiro.** 114 voci `fk_*` e 6 voci `*_fkey` sono tolte da 30 service, insieme alle mappe
  rimaste vuote, alle costanti locali senza uso (`E_VENDITE_FK` in cinque service, `E_CONFIG_MATRICE_FK` in
  due) e ai commenti che le descrivevano. Ritirati anche il BB `regime_nel_catalogo` (fornitori, emittenti
  fiscali), il ramo del tipo UoM di `_raise_uom_write_error` e le FK delle note partizionate (la testata, la
  riga e le tre comuni). Restano: le cancellazioni del padre, le FK di più colonne (le coppie del BA, le
  `*_utility_gestita`, la composita del preset, la temporale delle distinte, quella degli override), e gli
  autoriferimenti (`fk_contratti_parent`, `fk_mag_ubicazioni_parent`).
* **Codici.** Policy rigenerate dal catalogo (`genera_error_policies`: `E_PADRI_ESISTENTI` nuovo, i due
  ritirati in `CODICI_RITIRATI`). Nel ripiego entra `E_PADRI_ESISTENTI` senza `%s`, e i due ritirati
  escono. Commenti di `clienti_service` e `contatti_service` al presente.
* **Test.**
  * 15 test finti sui rami ritirati, tolti con le loro voci d'indice.
  * I 12 rossi di §6.4, allineati al codice e al campo che arrivano adesso.
  * I presidi `test_note_vincoli_mappati_db` e `test_conti_bancari_vincoli_mappati_db` pretendono una voce
    solo per le FK che la `a09` non copre. Il primo ha anche il test 3: ogni FK delle note la copre la
    `a09`.
  * Nuovi: `TestCampiNelPayload` (4) e, sul DB vero, `test_profilo_reparto_campo_della_lista_db` (2) e
    `test_preset_colonna_inesistente_db` (1).
  * Esito, 2026-12-03: i test delle 11 app toccate sono verdi (6781). I moduli `tests/db`, con
    `ZEROERP_TEST_DB_E2E=1`, sono verdi (1317). mypy a cricchetto: nessun rilievo nuovo. ruff e indice BB
    sono verdi.
* **Doc.** Le pagine `manual` di §6.3, più quelle che descrivevano le traduzioni ritirate: categorie e
  listini, conti bancari (2), matrici di `config` (2), note, promo, DDT, ordini, contratti, offerte e il suo
  service, listini, stato della commessa, amm-software (area inesistente e profilo del reparto). Più la riga
  del preset in `frontend-standards`.
* **Guide.** Nessuna nomina le traduzioni del BE toccate (ricerca sui codici e sui BB, 2026-12-03):
  coerenti. Lo script le trova per gli oggetti che i file nominano, non per ciò che cambia.
* **Frontend.** Niente da cambiare: legge `fields` in modo generico, e i tre campi di D-BE-2 tornano quelli
  di prima.

**Richieste al team DB (nate dal ritiro, da fare in `dev/db-tid`):**

* `E_NOTA_FK` ed `E_CONFIG_MATRICE_FK` non li solleva più nessuno: nessuna funzione DB (`prosrc`) e nessun
  punto del BE (2026-12-03). Vanno `obsoleto_dal` in `codici_errore.csv`. Dopo il loro giro, il BE rigenera
  le policy e toglie le due righe del ripiego e quelle di `error_ui_overrides`.

**Domande aperte per Tid:**

* **Q-BE-1, il predicato «FK coperta dalla `a09`» scritto due volte**, nei due presidi di sopra. È la
  seconda copia di una regola che sta nel DB (`dbops.fn_trigger_padri_mancanti`), e il DB non la espone FK
  per FK (`fn_padri_esistenti_perimetro` risponde per tabella). (a) Il DB espone la domanda per FK (una
  funzione o una vista), e i due presidi la leggono: nessuna copia nel BE. (b) Un BB dei test in
  `core/tests/db_e2e`, regola del 2. Proposta: **(a)**, perché la regola resta in una sede sola, quella
  che la applica.
* **Q-BE-2, il ripiego d'integrità del fornitore.** `SPEC_FORNITORE` non ha `ripiego_integrita` per far
  arrivare la FK del regime a `regime_nel_catalogo`, ora ritirato. Le altre due specializzazioni ce l'hanno.
  (a) Gli si dà un ripiego come a vettore e PSP; (b) resta `None`, e un'integrità non mappata del
  fornitore arriva nuda al middleware. Proposta: **(a)**, per simmetria.

> ✅ **Deciso (Tid, 2026-12-03): Q-BE-1 (a), Q-BE-2 (a).**
>
> * **Q-BE-2, fatto lo stesso giorno.** `SPEC_FORNITORE` ha il ripiego «Esiste gia' un fornitore con questi
>   dati.». Test: `test_fornitori_service` 7c (l'unicità non mappata è `E_ANAG_DUPLICATO` col ripiego, prima
>   «rilanciata») e `test_specializzazioni_service` 8 (le tre specializzazioni hanno il ripiego). Il 10c
>   (`fk_fornitori_valute` «rilanciata») è tolto: è una FK di una colonna, e la dice il DB. I test di
>   `anagrafiche` sono verdi (725).
> * **Q-BE-1 (a), richiesta al team DB.** Esporre la domanda «questa FK la copre la `a09`?» FK per FK (una
>   funzione o una vista in `dbops`), leggendo la regola dalla sua sede (`dbops.fn_trigger_padri_mancanti`: di
>   una colonna, non differibile, non verso la propria tabella né verso la radice della partizionata, padre non
>   sotto `FORCE` row security, tabella nel perimetro e non in eccezione). Dopo
>   il giro DB, il BE fa leggere quella risposta ai due presidi (`test_note_vincoli_mappati_db`,
>   `test_conti_bancari_vincoli_mappati_db`) e ne toglie il predicato ricopiato. Fino ad allora la copia resta
>   nei due test, dichiarata qui.
>   * **Il pgTAP della funzione** copre anche il padre sotto `FORCE` row security e la FK verso la radice della
>     partizionata: sono i due casi che la copia nei presidi BE aveva perso (corretta nella verifica del
>     2026-12-03). Dal BE non si possono provare: il ruolo applicativo non crea tabelle, e oggi il catalogo non
>     ha una FK di quella forma sulle tabelle dei presidi. Il caso lo costruisce il pgTAP, che gira da owner.
>
> ⚠️ Fatto datato (2026-12-03, sera): dopo una migrate su dbdev delle 19:04, tre test di
> `anagrafiche/tests/db` (`test_creazioni_dalle_madri_db` 1, `test_provisioning_sviluppo_db` 2) danno
> «Il ruolo applicativo CLIENTE_PORTALE non e' piu' un tipo di veste». Il pomeriggio erano verdi, e questo
> giro non tocca vesti né provisioning. Sono da attribuire al lato DB (su `origin/dev/db-tid` c'è la PR #343,
> non ancora nel branch BE): non indagati qui.
>
> **Risposta della sessione DB (2026-12-04):** non è la PR #343. È il cantiere della veste cliente
> (`brief-db-accessi-area-clienti`, D-VC-1: `CLIENTE_PORTALE` e `SHOP_CUSTOMER` diventano `CLIENTE`;
> `fn_provisiona_dati_di_sviluppo` riscritta), applicato su dbdev prima del suo commit. I tre test entrano nella
> richiesta al team BE/FE di quel brief (§5.10.5): non riguardano questo giro.

### 6.8 La domanda per FK: dove sta oggi la regola (sessione DB, 2026-12-04, analisi prima del giro 7-ter)

Letta sulla doc auto-generata. La regola «questa FK la `a09` la giudica» oggi è scritta in **due** funzioni:

* `dbops.fn_padri_esistenti_perimetro` (sede dichiarata della regola **per tabella**: il trigger è dovuto) ripete la
  forma della FK: `contype = 'f'`, `cardinality(conkey) = 1`, `NOT condeferrable`, più il perimetro e le eccezioni;
* `dbops.fn_trigger_padri_mancanti` (la regola **per FK**, a ogni scrittura) ripete la stessa forma e aggiunge il resto:
  padre diverso dalla tabella e dalla sua radice, padre leggibile dal proprietario (`has_table_privilege`), padre
  senza row security attiva per il proprietario (`row_security_active`).

Una terza funzione che la riscrivesse sarebbe la terza copia. Il giro 7-ter la porta in **un BB per FK** che le due
funzioni di oggi e la domanda nuova leggono. ⚠️ Due condizioni dipendono da chi chiede (`has_table_privilege`,
`row_security_active` valgono per il ruolo corrente): la risposta è quella del proprietario, perché la `a09` gira
`SECURITY DEFINER`; la domanda esposta ai presidi BE non può valutarle col ruolo applicativo. La forma (funzione o
vista, il nome, la firma) si decide in analisi, col via di Tid.

### 6.9 La forma della domanda per FK (sessione DB, 2026-12-04): proposta, aspetta Tid

**Prima di proporre.** Il predicato della forma della FK (`contype = 'f'`, una colonna, non differibile) è scritto
solo nelle due funzioni di §6.8: nessun altro corpo vivo (doc auto-generata) e nessun pgTAP lo ripete. I due pgTAP che
leggono `condeferrable` (`config/test-terminale-senza-uscita-manuale-v1`, `anagrafiche/test-utility-gestita-fk-v1`)
asseriscono la forma di FK precise, non la regola della `a09`. `E_NOTA_FK` ed `E_CONFIG_MATRICE_FK` non stanno in
nessun corpo vivo, in nessun changeSet né pgTAP (2026-12-04): il ritiro è la sola riga del CSV, come i due codici
ritirati da D-PI-3.

**Guide** (`scripts/guide_coinvolte.py --oggetti` sulle quattro funzioni dell'automazione, le eccezioni e
`config.codici_errore`, 2026-12-04): `automazione-db` §4.10, coerente; diventa **indietro** col giro (i componenti
non nominano il BB, e se passa D-FK-2 (a) la regola «per esclusione» cambia frase). `generazione-cliente`,
`Messaggi-di-Errore-e-Generazione-Log`, `presidi-e-registri-del-debito`: nominano il trigger o il catalogo dei
codici, non la regola per FK; coerenti. Nessuna nota di dominio, nessun orfano.

**La proposta.** Un BB `dbops.fn_padri_esistenti_fk(p_tabella oid)`: una riga per **ogni** FK della tabella, in
ordine di colonna e di nome, con `vincolo`, `fk_col` (NULL sulle FK di più colonne), `padre`, `ref_col`,
`trigger_vivo` (la tabella ha il trigger della `a09`, riconosciuto dalla funzione) e `tace`: NULL se la `a09` la
giudica, altrimenti il motivo (`PIU_COLONNE`, `DIFFERIBILE`, `AUTORIFERIMENTO`, `PADRE_NON_LEGGIBILE`,
`PADRE_SOTTO_RLS`). `SECURITY DEFINER` del proprietario, `STABLE`, solo catalogo, `EXECUTE` anche al ruolo
applicativo. La leggono:

* `fn_trigger_padri_mancanti`: cicla sulle righe con `tace IS NULL`, e non ripete più il predicato;
* `fn_padri_esistenti_perimetro`: il trigger è dovuto se la tabella ha una FK che il BB non esclude per struttura
  (D-FK-2);
* i due presidi BE: «coperta» = `tace IS NULL AND trigger_vivo`. Il motivo dice anche **perché** una voce della
  mappa serve ancora.

**Le decisioni per Tid.**

* **D-FK-1, la forma.** (a) La funzione per tabella di sopra. (b) Una vista su tutte le FK: ⛔ non regge,
  `has_table_privilege` e `row_security_active` in una vista valgono per **chi la legge**, e il ruolo applicativo
  avrebbe una risposta diversa da quella della `a09`, che gira da proprietario. (c) Una funzione booleana per una
  sola FK: la `a09` dovrebbe comunque elencare le FK, cioè ripetere la forma. Proposta: **(a)**. È `DEFINER` per la
  stessa ragione per cui lo è la `a09`: la risposta è quella del proprietario, chiunque chieda.
* **D-FK-2, che cosa decide il perimetro.** Oggi il trigger è dovuto su una tabella con una FK di una colonna non
  differibile, anche quando la `a09` su quella FK tace sempre (l'autoriferimento, Q-PI-3 (a)). (a) Dovuto se c'è una
  FK che il BB non esclude per **struttura** (`PIU_COLONNE`, `DIFFERIBILE`, `AUTORIFERIMENTO`); i due motivi del
  proprietario (`PADRE_NON_LEGGIBILE`, `PADRE_SOTTO_RLS`) non contano, perché cambiano senza un DDL sulla figlia (un
  `GRANT`, un `FORCE` sul padre) e il perimetro li rincorrerebbe solo al migrate. Una tabella le cui sole FK sono
  autoriferimenti perde il trigger alla convergenza (`TOGLIE`): non potrebbe mai parlare. (b) Il perimetro resta
  sulla forma di oggi, letta dal BB coi soli motivi `PIU_COLONNE` e `DIFFERIBILE`. Proposta: **(a)**. Il trigger
  che non può parlare costa una chiamata per riga scritta (D9 di `migliorie-generali-da-test-valutazione`), e la
  regola «dovuto» dice la stessa cosa della regola «giudica».

⚠️ **Il costo, sul modello.** Oggi `fn_trigger_padri_mancanti` controlla privilegio e row security del padre solo per
la chiave scritta o cambiata. Col BB li valuta per ogni FK della tabella a ogni riga. Sono letture di catalogo in
cache, ma il costo cresce col numero delle FK, non con le chiavi toccate. Se Tid lo ritiene un problema, il BB può
dare i due motivi del proprietario in colonne a parte, e la `a09` li valuta solo sulla chiave cambiata: la regola resta
in una sede, ma il filtro si divide fra il BB e il ciclo.

> ✅ **Deciso (Tid, 2026-12-04): D-FK-1 (a), D-FK-2 (a); il via al giro («parti con lo sviluppo»).**

**Il giro, dopo il via** (numeri liberi il 2026-12-04 da `20261204-19`, da rilanciare prima di ogni file):

- [x] `codici_errore.csv`: `E_NOTA_FK` ed `E_CONFIG_MATRICE_FK` `obsoleto_dal`, con la nota del ritiro
- [x] Il BB `dbops.fn_padri_esistenti_fk` (`EXECUTE` all'app dai privilegi di default di `dbops`, `REVOKE` a PUBLIC
  nel changeSet)
- [x] `fn_trigger_padri_mancanti` e `fn_padri_esistenti_perimetro` riscritte sul BB, dalla doc auto-generata
- [x] pgTAP: il BB su ogni motivo, costruito (anche il padre sotto `FORCE` e la FK verso la radice della
  partizionata, i due casi persi dalla copia BE); `dbops/test-padri-esistenti-v1` sul perimetro nuovo
- [x] Guida `automazione-db` §4.10; prova (§6.10); richiesta al team BE/FE (§6.10, 7-quater)

### 6.10 Il giro 7-ter (scritto e provato il 2026-12-04, sessione DB)

**I changeSet** (`20_code/dbops`; il `-19` l'ha preso un'altra sessione):

| ChangeSet | Che cosa |
| --- | --- |
| `20261204-20-create-fn-padri-esistenti-fk` | Il BB: una riga per FK, `vincolo`, `fk_attnum`, `fk_col`, `padre`, `padre_nome`, `ref_col`, `per_struttura`, `trigger_vivo`, `tace`. `SECURITY DEFINER`, `STABLE`, solo catalogo; `REVOKE` a PUBLIC |
| `20261204-21-update-fn-trigger-padri-mancanti-legge-padri-esistenti-fk` | La `a09` cicla sulle righe con `tace IS NULL`, nello stesso ordine; firma e attributi invariati |
| `20261204-22-update-fn-padri-esistenti-perimetro-legge-padri-esistenti-fk` | Dovuto se c'è una FK con `per_struttura` (D-FK-2 a); firma e attributi invariati |
| `80_data/sql/config/codici_errore.csv` | `E_NOTA_FK`, `E_CONFIG_MATRICE_FK` `obsoleto_dal` 2026-12-04, con la nota del ritiro |

⚠️ **Un difetto latente della `a09`, trovato scrivendo il BB e corretto nel giro.** Una FK verso una tabella
**partizionata** ha in `pg_constraint`, sulla stessa figlia, un clone verso ogni partizione del padre
(`conparentid` = la FK vera). La `a09` di `20261203-05` li leggeva come FK della figlia: su una FK di una colonna
avrebbe cercato la chiave in **ogni** partizione, e rifiutato con `E_PADRE_INESISTENTE` una chiave che sta in
un'altra. Oggi tace per caso: le sole FK verso un padre partizionato (`catalogo.articoli` e `articoli_componenti`
verso `catalogo.note`) sono di due colonne. Il modello ammette quella di una, e il pgTAP la costruisce (13e-13g). Il
BB esclude i cloni e resta la FK verso la radice, che vede tutte le partizioni. Restano invece i cloni sulle
partizioni della **figlia**, che sono FK della partizione e li giudica il trigger clonato (13d). Guida §4.10
aggiornata.

**Il pgTAP** `dbops/test-padri-esistenti-v1`: da 40 a 51 test. Nuovi: 5b-5c (il BB esiste, è `DEFINER`, l'app lo
esegue), 13b-13h (ogni motivo di struttura, la partizione, la FK verso una partizionata, gli alberi), 38b-38c (i due
motivi del proprietario, e il perimetro che tiene il trigger). Il test 11 aggiunge due alberi (uno partizionato) che
non entrano nel perimetro, e una figlia di un padre partizionato che entra.

**La prova** (`scripts/prova_changeset.py`, 2026-12-04):

* lo scratch è stato ricostruito alle 14:30 **senza l'estensione pgTAP e senza seed**: l'estratto gira per intero, ma
  nessun pgTAP può girare lì (il preambolo si ferma sugli stati, `plan()` non esiste). Lo scratch non ha nemmeno la
  regola `PADRI_ESISTENTI` nel registro, quindi la convergenza lì non monta niente;
* la prova del pgTAP l'ho fatta quindi su **dbdev**, con lo stesso strumento (transazione in `ROLLBACK`, catalogo
  identico prima e dopo): **50 verdi su 51 con l'estratto**, contro 5 su 6 interrotto senza (il BB non c'è).
  L'unico rosso è il presidio 6: senza la convergenza del migrate il perimetro nuovo ha un'azione aperta. Una
  seconda corsa con la convergenza `90_end/20261202-17` in coda non è partita: dbdev aveva un'altra sessione attiva,
  e lo script non lancia sopra un lavoro in corso;
* fatto datato (dbdev, 2026-12-04, sola lettura sul catalogo): la convergenza toglierà il trigger a una tabella
  sola, `config.unita_organizzative`, l'albero delle unità organizzative, le cui sole FK di una colonna puntano a sé.
  È l'azione del presidio 6. Nessun pgTAP scrive su quell'albero contando sul trigger;
* cancelli statici verdi: forme dei changeSet, `runOnChange`, COMMENT al presente, letterali SQL, testo di catalogo
  nei pgTAP, preambolo.

⚠️ Prova parziale, da dichiarare: da owner, su un solo pgTAP, senza la convergenza. All'apply la convergenza gira da
sé (`90_end`, `runAlways`), e il presidio 6 torna verde se il `TOGLIE` è andato. La doc auto-generata del BB nasce
alla rigenerazione: fino ad allora il link della guida non risolve.

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro): `automazione-db` §4.10 era indietro, aggiornata
nello stesso giro (la regola per struttura, la sede unica della domanda per FK, la FK verso una partizionata, la
domanda per il backend, i componenti). `generazione-cliente`, `Messaggi-di-Errore-e-Generazione-Log`,
`presidi-e-registri-del-debito`: coerenti.

**La richiesta al team BE/FE (7-quater), dopo l'apply:**

* rigenerare le policy dal catalogo (`E_NOTA_FK`, `E_CONFIG_MATRICE_FK` in `CODICI_RITIRATI`) e togliere le loro
  righe dal ripiego (`error_messages_fallback.py`) e da `error_ui_overrides`;
* i due presidi `test_note_vincoli_mappati_db` e `test_conti_bancari_vincoli_mappati_db` leggono la copertura da
  `dbops.fn_padri_esistenti_fk(<tabella>)` e tolgono il predicato ricopiato. Una FK è coperta quando
  `tace IS NULL AND trigger_vivo`. Il ruolo applicativo ha `EXECUTE`, e la risposta è quella del proprietario. Per
  ogni FK che il presidio vuole mappata, `tace` dice perché la voce serve ancora (`PIU_COLONNE`, `DIFFERIBILE`,
  `AUTORIFERIMENTO`, `PADRE_NON_LEGGIBILE`, `PADRE_SOTTO_RLS`). I cloni verso le partizioni di un padre partizionato
  non sono righe del BB: un presidio che li elencava da `pg_constraint` li perde, ed è giusto, perché non sono FK
  della figlia;
* ⚠️ censire i lettori che contano su «la FK di una colonna non differibile ha il trigger»: dopo l'apply
  `config.unita_organizzative` non l'ha più (D-FK-2 a). Lì una chiave inesistente nel padre dell'unità risponde
  `23503`, come su ogni autoriferimento dal 2026-12-03 (Q-PI-3 a): cambia solo che il trigger non c'è più.

### 6.11 Il ritorno BE 7-quater (sessione BE, `dev/backend-tid`, 2026-12-04)

Verificato prima su dbdev (sola lettura): `dbops.fn_padri_esistenti_fk` c'è e il ruolo applicativo lo esegue;
`config.unita_organizzative` ha `trigger_vivo` falso e `tace = AUTORIFERIMENTO` (la convergenza è passata).

* **I due codici.** `manage.py genera_error_policies`: il diff tocca solo `E_NOTA_FK` ed `E_CONFIG_MATRICE_FK`
  (`CODICI_RITIRATI`, 138 → 140 ritirati), quindi il DB non era avanti su git. Tolte le loro righe da
  `error_messages_fallback.py` ed `error_ui_overrides.py`. Restano due citazioni volute: la storia in
  `config/tests/api/test_utilities_tipi_ruolo_api.py` e il nome d'esempio della regex in
  `test_error_codes_declared_guardrail.py`. La riga `E_NOTA_*` del catalogo BB backend dice il ritiro.
* **I due presidi.** Il criterio «coperta = `tace IS NULL AND trigger_vivo`» sarebbe stato in due test: regola del 2,
  dichiarata e approvata da Tid (2026-12-04). Nuovo helper `fk_non_coperte_dalla_a09(tabella) -> {vincolo: motivo}`
  in `apps/core/tests/db_e2e.py` (motivo = `tace`, o `SENZA_TRIGGER`), iscritto nel catalogo BB backend, indice
  rigenerato. `test_note_vincoli_mappati_db` lo chiede partizione per partizione, `test_conti_bancari_vincoli_mappati_db`
  unisce le FK scoperte ai CHECK/UNIQUE/EXCLUDE e agli indici unici. Il predicato ricopiato da `pg_constraint` è tolto
  da tutti e due. Il rosso porta il motivo. Prova: l'helper su `config.unita_organizzative` dà
  `{'fk_unita_organizzative_parent': 'AUTORIFERIMENTO'}`, sulle tabelle dei presidi `{}`.
* **Il terzo punto (lettori che contano sul trigger delle unità organizzative): nessuno.** Il BE non scrive
  `config.unita_organizzative` coi suoi service: la scrive solo il CRUD config generico, che traduce il `23503` di
  `fk_unita_organizzative_parent` dalle mappe lette dal catalogo (`config_crud_service._mappe_vincoli`):
  `E_CONFIG_VALIDATION` col campo `parent_id`. Nessun test conta su `E_PADRE_INESISTENTE` lì; il FE instrada
  `E_PADRE_INESISTENTE` solo nel drawer del cliente.
* **Le guide** (`guide_coinvolte.py` sui due presidi, sul BB e su `config.unita_organizzative`): `automazione-db`
  §4.10 **coerente** (dice già che i presidi del backend leggono il BB: ora è vero); `gestione-conti-bancari`,
  `uso-di-obsoleto`, `soggetti-e-ruoli-anagrafici`, `Messaggi-di-Errore-e-Generazione-Log`,
  `presidi-e-registri-del-debito`, `generazione-cliente`, `gestione-dei-contatti`, `gestione-mail`,
  `risorse-umane-e-accessi`, note `_note-partizioni` (catalogo, magazzino) **coerenti**: nessuna descrive i presidi né
  i due codici.
* **Le prove.** I due presidi verdi col DB vero (`ZEROERP_TEST_DB_E2E=1`, 6/6); i test di policy, ripiego, override e
  `utility_gestita` verdi (65); ruff e mypy puliti sui file toccati. Non lanciata la suite intera.

**`/verifica` del 2026-12-04 sul ritorno 7-quater** (non committato):
* **`E_ANAG_FK`, l'override `highlight_form_fields` tolto** da `error_ui_overrides.py` (default della classe
  `DATO_ERRATO`: `show_error_banner`). Dopo il ritorno 7-bis (`46a64e6f6b`) gli restano due siti, e nessuno dei due
  manda il campo: il `23503` che la `a09` non copre (`rifiuto_integrita`, la FK non lo nomina) e l'utility ancora in
  uso lato padre (`emittenti_fiscali_service`, un rifiuto sulla riga, non su un input). La promessa era vuota e
  `test_ui_action_e_canale_campi` era rosso (lo segnalava anche `brief-db-accessi-area-clienti`, insieme ai due
  codici ritirati qui): ora verde, e torna rosso rimettendo la riga.
* **`test_note_vincoli_mappati_db` n. 3**: le FK scoperte si raccolgono con la chiave `partizione.vincolo`. Prima
  un solo dict per tutte le partizioni: lo stesso nome torna su più partizioni (i cloni dalla madre), e il rosso
  avrebbe tenuto una partizione sola, col motivo dell'ultima.
* **Prove**: i due presidi verdi sul DB vero come `zeroerp_app`; l'helper su `config.unita_organizzative` dà
  `{'fk_unita_organizzative_parent': 'AUTORIFERIMENTO'}` (il presidio sa diventare rosso). 250 test fra anagrafiche
  (validators, soggetti, conti bancari, utility gestita), payload helpers e guardrail di policy/ripiego/override: un
  solo rosso, `test_error_codes_db_policy_guardrail` su `E_AZIENDA_SENZA_PORTA`, estraneo: è dbdev avanti su git
  (lavoro DB degli accessi, non in questo branch). Per lo stesso motivo `test_error_policies_divergenza_db` è rosso
  e la policy **non** si rigenera.

### 6.12 La verifica del ritorno BE/FE e la chiusura (sessione DB, 2026-12-04)

Il ritorno 7-quater è committato (`c8144216d`) e arrivato su `dev/db-tid` con la PR #355. Letto il diff:

* **L'helper `fk_non_coperte_dalla_a09`** (`apps/core/tests/db_e2e.py`) legge `dbops.fn_padri_esistenti_fk` col
  criterio chiesto in §6.10: coperta = `tace IS NULL AND trigger_vivo`, il motivo è `tace` o `SENZA_TRIGGER`. Il
  predicato ricopiato da `pg_constraint` è tolto dai due presidi: la regola ha una sede sola, nel DB. Coerente.
* **I due codici ritirati.** Tolti da ripiego e override; nelle policy restano fra i `CODICI_RITIRATI`, come ogni
  codice `obsoleto_dal`. Restano, ed è giusto: le loro righe in `messaggi_errore.csv` (il diario degli errori deve
  restare leggibile, come per i due codici ritirati da D-PI-3), le due citazioni volute dei test (§6.11), la proposta
  storica in `backend/scripts/db-proposals/` e l'allegato del piano delle classi. Nessuna funzione, changeSet o pgTAP
  li nomina.
* **Il terzo punto** (chi contava sul trigger di `config.unita_organizzative`): nessun lettore, con motivo (§6.11).
  Nessuna richiesta torna al DB.

**Le suite di chiusura** (AGENTS.md, «I test si lanciano sul blocco…»): già verdi in CI, su un database da zero.
La suite pgTAP alla merge della PR #354 su `Tito-dev` (corsa 47365744999, contiene il giro 7-ter `e9bfc2a17`); i
test Django alla merge della PR #355 (corsa 47382589527, contiene il 7-quater). Il rosso della corsa sulla PR #356
(chiavi i18n delle colonne di `anagrafiche.emittenti_fiscali_porte`) è del cantiere dell'area clienti, non di questo.

**Il debito che resta:** il cantiere generale di Q-PI-6, l'immutabilità in `a05` (160 trigger in `a10` per nome,
LOCK_COLUMNS compreso), in
[brief-db-immutabilita-parla-per-prima](../../work-in-progress/brief-db-immutabilita-parla-per-prima.md), aperto,
non iniziato. Lì sta anche il rimando al debito dichiarato di D-PI-5 (i quattro prefissi accorciati, §5.2), che
resta presidiato dal test 9 di `dbops/test-padri-esistenti-v1` e si chiude quando un cantiere riapre quelle tabelle.
Il limite del CTE che scrive la figlia prima del padre non è debito: è un limite dichiarato nella guida
`automazione-db` §4.10.
