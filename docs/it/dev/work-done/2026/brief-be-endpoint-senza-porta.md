# Brief BE/FE — Gli endpoint senza porta: l'outbox delle mail e tre ritiri da decidere

## ⏭️ Chi riparte — aggiornato al 2026-12-01

✅ **Brief chiuso il 2026-12-01 e archiviato.** Nessuno riparte da qui. L'outbox si apre all'operatore, e il
lavoro è passato a [analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md)
(§1); i tre ritiri sono fatti (§2.3), uno col lookup corretto.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~L'outbox serve a un operatore?~~ **(a) si apre** (2026-12-01): passato all'analisi delle mail | §1.2 | — |
| 2 | ~~sessione DB~~ | ~~Il brief DB per l'azione `invia_email`~~: nell'analisi delle mail, §4.3 e §6.1 | §1.3 | — |
| 3 | ~~team BE/FE~~ | ~~La schermata dell'outbox~~: nell'analisi delle mail, §6.2 e §6.3 | §1.3 | — |
| 4 | ~~Tid~~ | ~~I tre ritiri~~: decisi il 2026-12-01, tutti e tre | §2 | — |
| 5 | ~~team BE/FE~~ | ~~I ritiri~~: fatti il 2026-12-01 | §2.3 | — |
| 6 | ~~team BE/FE~~ | ~~Archiviazione in `work-done/`~~: 2026-12-01 | §3 | — |

**Decisioni aperte di Tid:** nessuna.
Il giro del 2026-12-01 (§2.3) è committato su `dev/backend-tid`, con le smoke verdi.

> **Chi scrive:** sessione BE (`dev/backend-tid`), 2026-11-25. **A chi:** Tid, poi il team BE/FE; la sessione DB solo
> se l'outbox si apre.
> **Origine:** il residuo del
> [piano BE/FE endpoint senza porta](piano-be-fe-endpoint-senza-porta.md), archiviato lo stesso
> giorno dopo la riverifica sul codice. La risposta «persona o servizio» per le tredici rotte (piano §1) è chiusa,
> come la lista del log (Strumenti › Email, 2026-09-26) e la rettifica controllata dei listini, che ha una porta dal
> 2026-11-15. Restano l'outbox (piano §2.3 passo 5) e i ritiri (piano §2.5), con un candidato nuovo. Il **perché**
> di ogni voce sta nel piano: qui solo cosa resta.
> **Brief vicini verificati:**
> [brief-db-email-visibilita-per-ambito](brief-db-email-visibilita-per-ambito.md) (chiuso): la RLS
> per ambito su log, bozze e allegati c'è. Nessun brief aperto chiede l'azione `invia_email`.

---

## 1. L'outbox delle mail

### 1.1 Lo stato, verificato sul codice il 2026-11-25

- Le 9 rotte di `/core/email/outbox/` (bozza, allegati, `prepare`, `send`, `cancel`) sono servite
  ([email_views.py](../../../../../backend/apps/core/api/email_views.py)) e restano sotto l'area `config`.
- Nessun file di `frontend/src` le chiama.
- L'azione di processo `invia_email` non esiste: nessun changeSet la crea, nessun brief la chiede. Il commento in testa
  a `email_views.py` fissa l'ordine: prima l'azione a catalogo, poi la schermata, **poi** l'apertura oltre `config`.
  Mai il contrario.
- Il perimetro sui dati è già a posto: la policy `rls_email_outbox_ambito` applica SISTEMA, REPARTO e OPERATORE,
  in AND con l'emittente.

### 1.2 La decisione di Tid

È la domanda del piano §3.2, posta di nuovo per la sola parte che spedisce: *un operatore che non amministra deve
poter preparare e spedire una mail dall'applicazione?*

- **(a) Si apre.** Si procede come in §1.3.
- **(b) Si chiude.** L'outbox resta una funzione di chi ha `config`. Le 9 rotte passano da *persona* a *servizio*, e
  si decide se ritirarle o tenerle per i processi che spediscono da sé.

> ✅ **Decisa (a), 2026-12-01.** La richiesta di Tid di spedire per mail i documenti stampati la presuppone. Il caso
> d'uso, l'azione `invia_email` e la schermata stanno in
> [analisi-email-documenti-stampati](../../work-in-progress/analisi-email-documenti-stampati.md) (§1.3, §4.3, §6):
> questo §1 si chiude rimandando lì (fusione decisa da Tid lo stesso giorno). Il §1.3 qui sotto resta com'era.

### 1.3 Il lavoro, se si apre

1. **Brief DB:** l'azione di processo `invia_email` a catalogo, col suo livello. Va scritto in una sessione DB.
2. **BE:** le view dell'outbox leggono l'azione al posto dell'area `config`.
3. **FE:** la schermata. È un flusso a stati (bozza → allegati → invio/annullo), quindi un drawer con `FormFooter`,
   non una lista. Accanto alla lista del log, nella voce Strumenti › Email, col BB `EmailLogLista`.
4. **Doc:** `api_email.md` e la riga «Email» di api.md §Endpoint attivi.

## 2. I ritiri da decidere

> ✅ Decisi da Tid il 2026-12-01, tutti e tre, e fatti lo stesso giorno: §2.3.

| Rotta | Chiamanti al 2026-11-25 | Perché è candidata |
| --- | --- | --- |
| `GET /core/tracciamento/job-summary/` | Nessuno nel FE né nei tool dell'assistente; test in `core/tests/api/test_tracciamento_api.py` e nei test del tracciamento | Già nel piano §1 #6: la stessa domanda ha due risposte migliori, il pannello code e il digest dei presidi |
| `GET /anagrafiche/utilities/manual-lookup/` | Nessuno nel FE né nei tool dell'assistente | Già nel piano §1 #12: superata dai lookup ricchi (`billing-account/lookup/`, `istanze-utility/lookup/`) |
| `GET /core/users/{id}/permessi-effettivi/` | Nessuno nel FE; test in `core/tests/api/test_permessi_effettivi_api.py` | **Nuova.** Nel piano §1 #7 restava «servizio» perché dava ciò che il pannello non dava: *cosa risulta davvero*. Dal 2026-10-04 (tetto d'area) il pannello ha un suo endpoint, `amm-software/operatori/<id>/permessi-effettivi/`, che lo mostra |

### 2.1 Cosa va pesato

Per `core/users/{id}/permessi-effettivi/` si ritirerebbe solo la rotta: la lettura che c'è dietro sta in
`permissions_resolver` ed è la stessa che usa `permessi-audit`. Va verificato che `permessi-audit` non perda niente.

### 2.2 Il lavoro, per ogni ritiro deciso

- Si cercano i chiamanti nel FE **e** nei tool dell'assistente AI, il giorno stesso del ritiro.
- Si tolgono rotta, view, test della rotta e documentazione `manual/`. Il presidio della documentazione delle rotte
  (`core/tests/test_copertura_doc_api.py`) deve restare verde.
- Una riga in api.md, se la rotta vi è nominata.

### 2.3 Il giro del 2026-12-01

**I chiamanti, cercati il giorno stesso.** Nel FE e nei tool dell'assistente nessuno, come il 2026-11-25. ⚠️ Ma la
ricerca del §2.2 non guardava le **smoke bash**, e due rotte le chiamavano: `job-summary` (`smoke-test-tracciamento.sh`,
passo 12) e `manual-lookup` (`smoke-test-clienti.sh`, passo 1, e la libreria `_smoke_cliente.sh`, che crea il
cliente del giro per diverse smoke). La regola da tenere: i chiamanti di una rotta si cercano anche in
`backend/scripts/tests/`.

⚠️ **Aggiunta del 2026-12-02: la ricerca non li aveva trovati tutti.** Sei smoke chiamavano ancora
`core/users/{id}/permessi-effettivi/`, e il giro degli smoke del 2026-12-02 li ha dati rossi tutti insieme (404 in
HTML): `smoke-test-core.sh` (passi 3 e 4, che provavano la rotta: usciti) e cinque preflight copiati
(`smoke-test-catalogo`, `-catalogo-crud`, `-catalogo-phase3`, `-billing-account`, `-listini-v5`), passati al BB nuovo
`smoke_richiedi_area` di `_smoke_auth.sh`, che legge `permessi_area` da `/me/` (regola del 2, ok Tid). Il nome
della rotta sta nelle smoke per intero: `grep -rn 'permessi-effettivi' backend/scripts/tests/` li trova tutti e sei.

**`job-summary`.** Tolti rotta, view `ApiJobSummary`, funzione di servizio `fn_list_job_summary` e i due test che le
provavano. ⭐ Resta `MaintenanceRepository.list_job_summary`: lo usa il pannello esiti della fatturazione. La doc
(`api_tracciamento.md`) tiene la forma delle righe sotto il metodo, senza rotta. Lo smoke del tracciamento, al passo
12, prova ora che la rotta risponde 404.

**`core/users/{id}/permessi-effettivi/`.** Tolti rotta, view `ApiPermessiEffettivi`, il suo file di test e la pagina
`manual/api_permessi_effettivi.md` (con le righe degli indici, a mano: il generatore riscriverebbe tutte le aree).
La verifica del §2.1: `permessi-audit` non perde niente, perché usa solo `_utente_target`,
`richiedi_se_stesso_o_amministratore` e `get_unita_organizzativa_id`, che restano, e i suoi test provano già il
404, il rifiuto di un altro utente e l'amministratore. Due metodi del resolver restavano senza chiamanti,
`has_veste_operatore_attiva` e `list_model_overrides_grouped`, e sono usciti; con il secondo è uscito il test DB
«i permessi effettivi non mostrano i riservati», perché il lettore che resta
(`amm-software/operatori/{id}/permessi-effettivi/`) i riservati li mostra di proposito. La guida dei permessi §13.1
rimanda ora a quell'endpoint.

**`manual-lookup`.** ⚠️ La premessa del §2 («superata dai lookup ricchi») era vera a metà. La rotta era l'**unica**
che applicava la regola «il cliente creato a mano solo su un'utility senza PDP» (`richiede_pdp = false`); la combo
del drawer del cliente usava `core/lookup/utilities-per-emittente/`, che filtra per azienda ma non per PDP, e
proponeva utility che il salvataggio poi rifiutava (`ClientiService.crea_cliente`). A sua volta `manual-lookup` non
filtrava per azienda. Ognuno dei due aveva metà della regola. Decisione di Tid, 2026-12-01: **un lookup solo**.
`utilities-per-emittente` prende `creazione_manuale=true` (solo utility senza PDP); lo passano la combo del
`ClienteDrawer` in creazione e la sua utility di default (`useUtilityDefaultId`), e le due smoke del cliente.
Tolti rotta, view, metodi di service e repository, e la sezione di `api_clienti.md`, che resta come lapide.

**Le prove.** Test Django dei moduli toccati verdi (1214 trovati, 100 saltati), compreso il presidio della
documentazione delle rotte, che aveva trovato la pagina `api_permessi_effettivi.md`. Sul DB vero
(`ZEROERP_TEST_DB_E2E=1`) verdi il catalogo oggetti dei permessi (4) e il lookup delle utility (8, col caso nuovo
dell'utility col PDP costruito nel test). Vitest del drawer e dei componenti delle utility verdi (16), col caso nuovo
provato per mutazione. ruff, eslint e il cricchetto di mypy puliti. ✅ **Le smoke** (`smoke-test-tracciamento.sh`,
`smoke-test-clienti.sh`) verdi, lanciate da Tid con l'utente `dev.smoke` il 2026-12-01, dopo il ricaricamento del
backend (HUP).

## 3. Alla chiusura

Il brief va in `work-done/` quando l'outbox è aperto o chiuso per decisione, e i ritiri sono fatti o rifiutati.

---
{% include-markdown "signature-core.md" %}
