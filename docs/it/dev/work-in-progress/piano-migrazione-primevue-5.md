# Piano operativo — PrimeVue: si resta sulla 4.5.5, e si prepara l'uscita

## ⏭️ Chi riparte — aggiornato al 2026-12-13

**Riparte: il team BE/FE con il Gruppo C (riga 4, §«Il debito rimasto dal binario delle liste», richiesta R-C1/R-C2). Su PrimeVue si osserva OpenVue (righe 2-3).** La licenza è decisa dal 2026-11-14: **si
resta sulla 4.5.5** e non si sale alla 5. OpenVue è la strada d'uscita preferita, Vuetify la riserva (§8-bis «La
decisione del 2026-11-14»).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | BE/FE | ✅ **P1**, 2026-11-14: `guard:classi-interne`, il registro degli agganci al DOM di PrimeVue che può solo calare. Al 2026-12-13 **11 agganci in 8 file** fuori dalle sedi (13 in 9 il 14-11) | §8-bis «Predisposizione» | — |
| 2 | BE/FE | P2 — prova di OpenVue su un branch usa-e-getta. **Non avviata**: per ora si osserva | §8-bis «Predisposizione» | via di Tid + ok alla dipendenza nuova |
| 3 | Tid | Rilettura periodica dei segnali S1-S4 e dello stato di OpenVue. Ultima lettura dei fatti: 2026-12-13, nessun segnale scattato | §8-bis «I segnali che fanno scattare l'uscita» | — |
| 4 | DB | ✅ **Gruppo C, i seed delle sette liste**, 2026-12-13 (via di Tid): `ui.lista_definizione` 120-126, colonne 1231-1270, preset di sistema 120-126 | «Il debito rimasto dal binario delle liste», giro C-1 | — |
| 5 | BE | **R-C1** — le sette GET di lista, coi campi che i seed nominano | stessa sezione, «La richiesta al BE/FE» | — |
| 6 | FE | **R-C2** — `CollectionEditorPanel` e la tabella degli step di `DefinizioneEditorView` sulle liste configurabili; i due file escono dal registro delle grezze | stessa sezione | R-C1 |

**Decisioni aperte di Tid:**

- **il via a P2**, quando lo stato di OpenVue lo giustifica;
- **OpenVue o Vuetify**, quando scatta un segnale (S1-S4);
- nessuna sul Gruppo C: il via è dato (2026-12-13).

**Committato:** no. Da committare sul branch DB: il riordino del 2026-12-13 (questo documento ridotto al vivo, la
storia in `work-done/2026/piano-migrazione-primevue-5-storia.md`) e il giro C-1 (i quattro CSV delle liste e la
guida `gestione-pratiche-configurazione`).

---

> **Tipo**: piano operativo FE (`dev/backend-tid`) · **Data**: 2026-07-29 · **Ultima revisione**: 2026-12-13 ·
> **Owner**: Tid · **Stato**: 🔴 **UPGRADE ALLA 5 FERMO PER LICENZA** / ✅ **DISACCOPPIAMENTO CHIUSO** / ⏳
> **USCITA PREDISPOSTA, IN OSSERVAZIONE**.
>
> **Storia.** Tutto ciò che si è chiuso fra il 2026-07-29 e il 2026-11-14 sta nell'archivio
> [piano-migrazione-primevue-5-storia.md](../work-done/2026/piano-migrazione-primevue-5-storia.md), con la
> numerazione originale: §0, §1, §2 … §8 (la superficie misurata, i rischi R1-R5, gli step, il rollback, le
> trappole), la prima parte di §8-bis (il disaccoppiamento, l'inventario delle liste, i Gruppi A e B, il generatore
> `gen_seed_lista.py`), la specifica e l'esito di P1 e il registro §9. **Un rimando «§n» che qui non si trova è
> là.** In breve, di quella storia:
>
> - **Pinia 4** è fatto (2026-07-29) e resta valido; **primeicons 8** è stato installato e poi riportato alla 7
>   il giorno stesso, per la licenza; **§6.4**, la salita a PrimeVue 5 con `aura-compat`, **non si esegue**.
> - Il **binario delle liste** è chiuso: la conversione a `ListaConfigurabile` è finita nei brief delle liste
>   (l'ultimo, il secondo giro, chiuso il 2026-11-03). Lo stato si legge da `frontend/scripts/datatable.baseline.json`:
>   al 2026-12-13 **17 grezze, 0 senza motivo**.
> - I drawer passano tutti da `AppDrawer` e i dialog da `AppDialog` (2026-10-03), e il lint ferma gli import
>   diretti di `datatable`, `drawer`, `dialog`, `confirmdialog` e `useconfirm` fuori dalle loro sedi
>   (frontend-standards §«Import PrimeVue riservati»).
>
> **Contesto**: non siamo in produzione → breaking secchi ammessi.

---

## 1-bis. Il cambio di licenza — leggere prima di tutto il resto

> Scoperto il 2026-07-29, **dopo** aver installato primeicons 8 e **per caso**: un `npm i --dry-run` su
> `@primeuix/themes@3` mostrava l'arrivo di tre pacchetti inattesi — `@primeui/license-manager`, `@noble/ed25519`,
> `@noble/hashes`. Cioè un verificatore di **chiavi di licenza** con crittografia a firma. Cosa è stato fatto quel
> giorno (primeicons riportato alla 7) sta nella storia, §1-bis.

### I fatti

| Pacchetto | In uso | Licenza | Ultima della linea nuova (2026-12-13) | Licenza |
| --- | --- | --- | --- | --- |
| `primevue` | 4.5.5 (tag `v4-stable`, non deprecata) | **MIT** | 5.0.6 | **PrimeUI** |
| `@primeuix/themes` | 2.0.3 | **MIT** | 3.x | **PrimeUI** |
| `primeicons` | 7.0.0 | **MIT** | 8.x | **PrimeUI** |

Verifica in due secondi: `npm view primevue@5 license` → `SEE LICENSE IN LICENSE.md`;
`npm view primevue@4.5.5 license` → `MIT`. Il 2026-11-14 il `LICENSE.md` della 5.0.5 era identico a quello della
5.0.0, con `@primeui/license-manager` ancora fra le dipendenze: la licenza **non** è tornata indietro.

Il `LICENSE.md` è **identico** nei tre pacchetti e dice, in sintesi:

- **Community License (gratuita)** per chi sta sotto tutte queste soglie: < 1.000.000 USD di fatturato annuo,
  < 5 sviluppatori, < 10 dipendenti, < 3.000.000 USD di finanziamenti. Individui, studenti, non-profit e progetti
  open source non commerciali rientrano. **Rinnovo annuale** con conferma di idoneità.
- **Commercial License (a pagamento)** per tutti gli altri, per sviluppatore.
- **Chiave di licenza richiesta.** Verifica **offline**, nessuna telemetria, nessuna connessione remota — questo va
  detto, perché è la preoccupazione che viene per prima ed è infondata. Ma: *«A missing, invalid, or expired key
  may cause the software to display a license notice.»*
- **Restrizioni**: *«You may not reverse-engineer, decompile, or extract its source code, redistribute it as a
  component library or development tool, or remove its license mechanisms. Redistributing the software so that
  third parties can develop with it requires a separate OEM License.»*

### Perché riguarda ZeroErp

ZeroErp è **AGPL v3** e pubblica su GitHub (fino al 2026-11-02 era GPL v3: il punto non cambia, l'AGPL v3 ha lo
stesso divieto al §10). L'AGPL v3 non ammette che si aggiungano restrizioni oltre le proprie a chi riceve il
codice, e la Community License ne aggiunge parecchie: tetti di fatturato, di sviluppatori, di dipendenti, e un
rinnovo annuale. Il punto **non è** se ZeroErp sia idonea — quasi certamente lo è — ma che **non può trasmettere a
valle** una libertà che lei stessa riceve con condizioni.

⚠️ **Con la doppia licenza il punto pesa su due fronti.** Oltre alla versione AGPL, ZeroErp si vende anche con
**licenza commerciale**: chi la compra riceverebbe un prodotto che dipende da una libreria con tetti di fatturato,
sviluppatori e rinnovo annuale che ZeroErp non controlla e non può sublicenziare. Una dipendenza permissiva (MIT,
BSD, Apache-2.0) è l'unica che va bene per **entrambe** le licenze — è anche la regola di
[CONTRIBUTING.md](https://github.com/Tito-it/ZeroErp/blob/main/CONTRIBUTING.md) per il codice di terzi.

⚠️ Questa non è consulenza legale, e chi scrive non è un legale. È un segnale: la decisione appartiene a Tid come
titolare del copyright, e va presa apposta, non per inerzia da un `npm i`.

### Attenuanti concrete (per non allarmarsi più del dovuto)

- `primeicons` 8 **non contiene codice**: zero dipendenze, spedisce solo `fonts/`, `raw-svg/` e `primeicons.css`.
  Nessuna chiave, nessun avviso a video. Il meccanismo di licenza è di **PrimeVue 5**, non suo.
- **ZeroErp oggi non distribuisce il frontend buildato**: il `Dockerfile` costruisce solo il backend Django e la
  CI non esegue `vite build`. I font finiscono in `frontend/dist/` solo in locale. Il giorno in cui si aggiungesse
  uno stage frontend, cambierebbe.
- **MIT non si revoca.** 4.5.5, 2.0.3 e 7.0.0 sono state pubblicate sotto MIT e restano MIT per sempre.
  «Congelati» non è «scaduti».

---

## 8-bis. «Non possiamo restare sulla 4.x per sempre» — l'uscita

> La prima parte di questa sezione — il muro tecnico, il costo d'uscita misurato, i primitivi, l'inventario delle
> liste coi Gruppi A e B — sta nella storia, §8-bis. Il succo che serve qui: il vincolo tecnico vero è **Vue**
> (`@primevue/core` 4.5.5 chiede `vue ^3.5.0`), e il costo di lasciare PrimeVue sta quasi tutto in **DataTable**,
> che oggi passa da due sedi (`ListaConfigurabile` e `SearchDetailTable`) più le 17 grezze del registro.

### La decisione del 2026-11-14 — si resta sulla 4.5.5, e ci si prepara a uscire

**Decisione di Tid, 2026-11-14:** opzione 1 dell'elenco qui sotto, cioè restare sulla 4.5.5 (MIT), e
**predisporre il passaggio ad altro**. Il motivo: *«non voglio rimanere senza aggiornamenti, prima o poi qualche
cosa potrebbe non funzionare su browser più aggiornati»*. Per ora **si aspetta** che un fork maturi.

**La strada d'uscita, nell'ordine (Tid, 2026-11-14):**

1. **OpenVue**, tenuto sotto osservazione. È la preferita: la migrazione è meccanica e **conserva Aura**. Il
   pacchetto `@openvue/themes` 1.1.1 contiene il preset `aura` completo, componente per componente (verificato sul
   tarball il 2026-11-14). Tid tiene all'aspetto di Aura: *«mi sembra minimale e mi andava bene»*.
2. **Vuetify**, la riserva, se OpenVue non matura o si ferma. Il motivo è sul modello: licenza MIT, un team (non
   una persona sola), una tabella lato server (`VDataTableServer`) che corrisponde a `ListaConfigurabile`, drawer,
   dialog e traduzione in italiano. Il prezzo è **la grafica**: Material Design, lontano da Aura. In una prova si
   guarderà quanto il suo tema (`density="compact"`, colori, bordi) riesce ad avvicinarsi a un aspetto minimale.
   Quasar è la seconda riserva. Element Plus (debole su touch) e Naive UI (un solo maintainer) sono scartate.

Le opzioni 2 e 3 sono scartate. La Community License e la licenza commerciale aggiungono condizioni (tetti,
rinnovo annuale, chiave, OEM per chi sviluppa sopra il prodotto) che ZeroErp non può trasmettere a valle: né a chi
riceve il codice AGPL, né ai clienti della licenza commerciale. §6.4 (nella storia) non si esegue.

#### Il fork c'è: OpenVue

| Cosa | Al 2026-11-14 | **Al 2026-12-13** |
| --- | --- | --- |
| Che cos'è | Fork con licenza MIT di PrimeVue **4.5.5**, della *OpenVI Foundation* (`github.com/openvi-foundation/openvue`) | invariato |
| Versioni | repo creato il 2026-07-14, il giorno prima della 5.0.0. `1.0.0` il 2026-09-10, `1.1.0` il 2026-10-29, `1.1.1` il 2026-11-04 | **`1.2.0` il 2026-11-24**; ultimo push al repository il 2026-12-10 |
| Pacchetti | `openvue`, `@openvue/core` (peer `vue ^3.5.0`), `@openvue/themes`, `@openvue/icons`, `@openvue/migrate`, sopra uno strato `@openuxkit/*` che prende il posto di `@primeuix/*`. Tutti MIT | non riletti |
| Migrazione | `npx @openvue/migrate` rinomina `primevue` → `openvue` e `@primevue/*` → `@openvue/*` in `package.json`, import e configurazione Vite: sulla carta è meccanica | non riletta |
| Diffusione | ~11 mila download a settimana contro ~1,05 milioni di `primevue` (7-13 novembre), circa l'1%. 443 stelle | **~16,5 mila** contro ~1,14 milioni (6-12 dicembre), circa l'1,4%. **478** stelle |
| ⚠️ Fragilità | **2 maintainer** sul pacchetto npm; 567 issue aperte (in buona parte ereditate da PrimeVue) | ancora **2 maintainer**; **535** issue aperte |

Fonti: registro npm, API dei download npm e API GitHub del repository; il 2026-11-14 anche issue di progetti terzi
che ne discutono l'adozione. Sono numeri datati: dicono dov'era il fork quel giorno, e sono fatti per S4, non un
motivo per decidere.

#### Predisposizione

**P1 — il cricchetto sugli agganci al DOM di PrimeVue. ✅ Fatto il 2026-11-14** (BE/FE, `ba8426e865`, PR #118).
`npm run guard:classi-interne` (`frontend/scripts/check-classi-interne-baseline.mjs`, registro
`classi-interne.baseline.json`) conta le coppie **file → classe** `.p-*` e gli attributi `data-pc-*` nei `.css`,
`.vue` e `.js` di `src/` (commenti esclusi, `.spec.js` esclusi). Nelle **sedi** dichiarate nel registro, ciascuna
col suo motivo, l'aggancio è il loro mestiere; **fuori dalle sedi il registro può solo calare**, e cala quando si
tocca un file per altri motivi: P1 ferma la crescita, non apre una campagna. Al 2026-12-13: **11 agganci in 8
file** fuori dalle sedi. La specifica, le scelte fatte scrivendolo e i numeri del 2026-11-14 stanno nella storia,
§8-bis «Predisposizione — P1».

**P2 — prova di OpenVue, senza adottarla. Non avviata: per ora si osserva (Tid, 2026-11-14).** Su un branch
usa-e-getta: migrazione automatica, `vite build`, suite FE, collaudo a video delle pagine con
`ListaConfigurabile`, `AppDrawer`, `AppDialog` e menu kebab, più il registro di P1 riletto (OpenVue rinomina le
classi interne o le lascia intatte? oggi non lo sappiamo). L'esito si scrive qui. ⛔ Serve l'ok di Tid alla
dipendenza nuova (AGENTS.md), anche solo per la prova.

Le regole per la prova, dalle trappole del piano originale (storia, §7 e §8):

- **prima la licenza, poi il resto**: `npm view <pacchetto> license` di ogni pacchetto nuovo, prima di ogni analisi
  tecnica;
- **misurare prima di installare**: `npm pack` + `tar` rispondono senza toccare `package.json` e `node_modules`;
- **un cambio per commit**, e **non aggiornare `vue` nello stesso giro**;
- **il build verde non basta**: Vite compila anche una UI sballata, e un'analisi statica dice che una classe esiste,
  non dove sta. Il kebab aperto a video è la verifica che nessun controllo statico sostituisce;
- **rollback**: `git revert` (o si butta il branch) + `npm ci`, non `npm install`.

**Non è una campagna sui primitivi.** Un wrapper si estrae quando copre il caso reale, non per preparare una
migrazione (storia, §8-bis «I primitivi»).

#### I segnali che fanno scattare l'uscita

Si rileggono periodicamente. Uno qualunque riapre la decisione:

- **S1** — un difetto a video su un browser aggiornato, dentro un componente PrimeVue, che sulla 4.5.5 non si
  corregge senza una patch nostra;
- **S2** — un avviso di sicurezza su `primevue` 4.x o sulle sue dipendenze;
- **S3** — Vue 4, o una 3.x che `@primevue/core` 4.5.5 non regge più;
- **S4** — OpenVue diventa adottabile: rilasci regolari, più di due maintainer, prova P2 verde. Allora la strada
  preferita è OpenVue, perché la migrazione è meccanica. Se invece OpenVue si ferma, resta l'opzione 4 (un'altra
  libreria con licenza permissiva).

Lettura del 2026-12-13: nessuno è scattato. OpenVue rilascia con regolarità (una minore al mese), ma ha ancora due
maintainer e P2 non è stata fatta; `vue` è a 3.5.x.

### Le opzioni, per quando sarà il momento

Elencate perché siano note; la 1 è quella scelta il 2026-11-14, la 2 e la 3 sono scartate:

1. **Restare sulla 4.5.5** congelata (MIT, nessuna scadenza fino a Vue 4).
2. **Accettare la Community License** — ZeroErp con ogni probabilità è idonea; ma va allora affrontata l'AGPL (il
   passaggio GPL → AGPL del 2026-11-02 non la risolve: ha lo stesso divieto di restrizioni aggiuntive), e restano
   esposti i clienti della licenza commerciale.
3. **Licenza commerciale** — toglie il problema dell'idoneità, non quello dell'AGPL verso valle.
4. **Migrare a un'altra libreria** — costo dominato da DataTable.
5. **Fork comunitario della 4.x** — MIT lo consente a chiunque. È OpenVue, trovato il 2026-11-14.

---

## Il debito rimasto dal binario delle liste

Il binario delle liste si è chiuso nei suoi brief (storia, §9 «2026-11-14»). Restano fuori, secondo il §6 di
[brief-db-liste-datatable-grezze-secondo-giro](../work-done/2026/brief-db-liste-datatable-grezze-secondo-giro.md):

- il **Gruppo C**, i due master-detail di amministrazione `CollectionEditorPanel` e `DefinizioneEditorView`: due
  `DataTable` grezze, registrate in `datatable.baseline.json` col motivo, debito dichiarato nel commento sopra
  l'import;
- le **eccezioni con motivo scritto** dello stesso registro, che non sono debito.

**Decisione di Tid, 2026-12-13: il Gruppo C resta in questo piano**, non in un brief suo, e si fa: prima i seed
(DB), poi le liste lato server (BE), poi la conversione (FE).

### Il Gruppo C — piano a spunta

- [x] **C-1 · DB, i seed delle sette liste** — 2026-12-13
- [ ] **C-2 · BE, R-C1**: le sette GET di lista
- [ ] **C-3 · FE, R-C2**: la conversione dei due file, e i due file fuori da `datatable.baseline.json`
- [ ] **C-4 · collaudo a video** dell'editor delle definizioni (Tid)

#### Il modello

Le sei sotto-collezioni dell'editor e gli step della definizione hanno un numero di righe qualsiasi e un endpoint
loro: per il criterio in tre domande (storia, §8-bis, Gruppo B) sono **Gruppo A**, come le righe dei documenti, e
vanno sulle liste configurabili col form di riga sotto (lo schema di `RigheMasterDetailTable`). Prima del giro C-1
quegli endpoint avevano solo POST, PATCH e DELETE: le righe arrivavano tutte annidate dalla GET del dettaglio
(`definizioni_service.get_definizione_dettaglio`), e gli archi portavano gli id degli step, che il frontend
traduceva in codice dal vettore `steps` dello stesso payload. Una lista configurabile ordina e cerca lato server,
quindi il codice dello step lo deve portare la riga.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-13): `gestione-pratiche` coerente;
`configurazione-liste` coerente (§5.1.1, la lista registrata con la vista vuota); `gestione-pratiche-configurazione`
**indietro** — diceva che una UI di amministrazione del workflow non c'era ancora («⏳ futuro»), e c'è da tempo
(*Amministrazione software → Definizioni workflow*): corretta nello stesso giro, §1 e §8; `gestione-commesse`,
`risorse-umane-e-accessi`, `uso-di-obsoleto` toccano gli oggetti per altro, nessun esito.

#### C-1 · DB — cosa è stato scritto (2026-12-13)

Righe in coda ai quattro CSV di `80_data/sql/ui/` (li caricano i mirror `runOnChange`). Per tutte: `schema_dati`
`pratiche`, `vista_sql` vuota (le righe le serve il BE, come `pratiche.flussi`), `perimetro_emittente = t`,
`multi_emittente = f` (una lista mostra i figli di **una** edizione, quindi di un emittente solo, o del preset di
sistema), `uso_misura` `COMPATTA`, ricerca da 3 caratteri, un preset di `sistema` acceso per lista. Le intestazioni
riusano le chiavi `amministrazione.definizioni_workflow.ed_col_*` e `common.col_azioni` che i tab usano oggi: il
guard i18n resta verde senza chiavi nuove.

| id | Codice | Filtro del padre | Colonne (codice → campo sorgente) | Ordinamento del preset |
| --- | --- | --- | --- | --- |
| 120 | `pratiche.definizione_step` | la definizione | `sequenza`, `codice` (identificatore), `descrizione`, `obbligatorio`, `direzione`, `modalita_esito`, `attivo`, `azioni` | `sequenza` |
| 121 | `pratiche.step_canali` | lo step | `canale` → `canale_codice` (identificatore), `descrizione` → `canale_descrizione`, `canale_codice_interno`, `attivo`, `azioni` | `canale` |
| 122 | `pratiche.step_handler_eventi` | lo step | `evento` (identificatore), `handler` → `handler_key`, `esito_richiesto`, `sequenza`, `attivo`, `azioni` | `sequenza` |
| 123 | `pratiche.step_competenze` | lo step | `unita` → `unita_organizzativa_descrizione` (identificatore), `risorsa` → `risorsa_umana_display`, `attivo`, `azioni` | `unita` |
| 124 | `pratiche.step_prerequisiti` | lo step | `prerequisito` → **`prerequisito_codice`** (identificatore), `esito_richiesto`, `azioni` | `prerequisito` |
| 125 | `pratiche.definizione_formule_tempo` | la definizione | `da` → **`template_flusso_da_codice`** (identificatore), `a` → **`template_flusso_a_codice`**, `giorni_esecuzione`, `giorni_warning`, `giorni_critico`, `attivo`, `azioni` | `da` |
| 126 | `pratiche.definizione_regole_generazione` | la definizione | `origine` → **`template_flusso_origine_codice`** (identificatore), `tipo_dest` → **`tipo_prestazione_dest_descrizione`**, `dest` → **`template_flusso_dest_codice`**, `esito_richiesto`, `auto`, `attivo`, `azioni` | `origine` |

In grassetto i campi che il BE oggi **non** restituisce (R-C1). Gli id: `max(id)` letto su CSV, scratch e dbdev,
119 / 1230 / 119 in tutti e tre.

**Prova** (2026-12-13, sullo scratch, in `ROLLBACK`): i quattro mirror **simulati** (un `INSERT … ON CONFLICT`
generato dal CSV, che non prova il caricatore) con `scripts/prova_changeset.py`, verde coi guard di
`ui.lista_preset` e `ui.lista_colonna`. pgTAP con la simulazione in testa: `test-lista-definizione-perimetro-emittente`
8/8, `test-lista-ricerca-min-caratteri` 16/16, `test-fn-resolve-lista-config` 13/13 verdi;
`test-lista-definizione-multi-emittente` 4 ok / 5 rossi e `test-seed-primo-impianto-ui-installazione` 13 ok / 6 rossi,
**identici senza e con** i seed: sono i rossi di chi gira da proprietario (la prova non è il runner) e due liste di
prova `tst.p2b.*` rimaste sullo scratch, e nessuno nomina le liste nuove. CSV: campi contati dopo l'ultima
scrittura, nessun ritorno carrello; `guardrail_forme_changeset.py` e `check_i18n_keys.py` verdi. ⚠️ **Non girati**: i
test Django che leggono i CSV delle liste (`apps.core.tests.test_liste_configurabili_seed`,
`test_perimetro_emittente_copertura`, `test_vuoto_come_massimo_seed`), perché su questa macchina manca
`backend/.env.systemd`. Li lancia il BE con R-C1, dove comunque cambiano.

#### La richiesta al BE/FE

**R-C1 · BE — le sette GET di lista.** Oggi gli endpoint delle sotto-collezioni non hanno la GET.

| File | Cosa |
| --- | --- |
| `backend/apps/pratiche/api/views_definizioni.py` | `get()` su `ApiDefinizioneSteps` (lista 120), `ApiDefinizioneStepFigli` (121-123 secondo `child_kind`) e `ApiDefinizioneArchi` (125-126 secondo `edge_kind`), con l'envelope di lista e l'ordinamento ammesso dal catalogo. Per i **prerequisiti** (124) la lista è **per step** (oggi `StepPrerequisitiTab` filtra a mano): o una GET su `archi/prerequisiti/` col filtro dello step obbligatorio, o un percorso `steps/<step_id>/prerequisiti/`; decide il BE |
| `backend/apps/pratiche/api/urls_v1.py` | solo se si sceglie il percorso nuovo per i prerequisiti |
| `backend/apps/pratiche/services/definizioni_service.py` | le sette funzioni di lista (ordinamento, ricerca, filtro del padre) |
| il repository delle definizioni (`list_*_definizione`) | i campi in grassetto della tabella qui sopra: il codice degli step agli estremi degli archi e la descrizione del tipo di prestazione di destinazione, con un join, invece della traduzione nel frontend. Lo step di destinazione di una regola può stare in un'altra edizione: il join è sull'id, non sulla definizione |
| `backend/apps/core/tests/test_liste_configurabili_seed.py` e `test_perimetro_emittente_copertura.py` | i sette codici nei registri (`_LISTE`, whitelist, cancello del perimetro). Il perimetro: la riga appartiene all'emittente dell'edizione, oppure al preset di sistema (emittente vuoto) |

La GET del dettaglio (`definizioni/<id>/`) può restare com'è per l'intestazione; se `steps` e `archi` annidati
servono ancora a qualcuno, lo dice il BE.

**R-C2 · FE — la conversione**, dopo R-C1.

| File | Cosa |
| --- | --- |
| `frontend/src/amministrazione/components/CollectionEditorPanel.vue` | la tabella passa sulla lista configurabile (schema di `RigheMasterDetailTable`: lista + form di riga sotto), col codice di lista da prop; resta la sede unica dei sei tab |
| `StepCanaliTab.vue`, `StepHandlerEventiTab.vue`, `StepCompetenzeTab.vue`, `StepPrerequisitiTab.vue`, `ArchiFormuleTab.vue`, `ArchiRegoleTab.vue` | passano il codice (121-126) e tolgono le `<Column>`; restano gli slot di cella: `attivo` (l'interruttore), `evento` ed `esito_richiesto` (le etichette i18n di oggi). `stepCodice` e `tipoLabel` non servono più nelle colonne |
| `frontend/src/amministrazione/views/DefinizioneEditorView.vue` | la tabella degli step sulla lista 120, con la **selezione dello step** che oggi guida i tab figli: da verificare che la lista configurabile la offra, altrimenti è un building block da estendere (catalogo BB FE) |
| `frontend/scripts/datatable.baseline.json` | i due file escono dal registro (`--baseline`) |
