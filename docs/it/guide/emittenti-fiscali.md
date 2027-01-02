# Guida — Gli Emittenti Fiscali

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> **Destinatari**: amministratori dell'installazione (super admin), analisti funzionali, sviluppatori database, backend e frontend
>
> **Vedi anche** — schemi DB:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende che emettono documenti: una riga per azienda, il ruolo `EF` di un soggetto
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — per quale azienda fattura ogni billing account, e il gestore globale
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto che fattura: ha sempre il suo collegamento, e non si cancella
> * [config.valute](/dbzero/config/tabelle/valute) — il catalogo delle valute
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le utilities che l'azienda gestisce, coi suoi parametri d'importo facoltativi
> * [config.utilities_tipi_ruolo](/dbzero/config/tabelle/utilities_tipi_ruolo) — la matrice delle utilities ammesse per tipo di ruolo
> * [config.regimi_fiscali](/dbzero/config/tabelle/regimi_fiscali) — il catalogo dei regimi fiscali (RF01…RF19)
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'azienda dell'operatore: una al massimo
> * [config.user_emittente_attivo](/dbzero/config/tabelle/user_emittente_attivo) — l'azienda di lavoro scelta dal super admin, riproposta al login
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte dell'azienda: gli indirizzi da cui entrano i suoi clienti
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [anagrafiche.fn_crea_emittente_fiscale](/dbzero/anagrafiche/funzioni/fn_crea_emittente_fiscale) — il verbo che fa nascere un emittente, col suo ruolo `EF`
> * [anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_guard_codice_forma) — la forma della sigla
> * [anagrafiche.trgfn_emittenti_fiscali_guard_ruolo_emi_fis](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_guard_ruolo_emi_fis) — la riga è il ruolo `EF` di un soggetto
> * [anagrafiche.trgfn_emittenti_fiscali_guard_regime_conferma](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_guard_regime_conferma) — la conferma del regime non si scrive a mano
> * [anagrafiche.trgfn_emittenti_fiscali_regime_conferma](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_regime_conferma) — chi ha dichiarato il regime, e quando
> * [anagrafiche.trgfn_emittenti_fiscali_default_bootstrap](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_default_bootstrap) — il primo emittente diventa il gestore globale
> * [anagrafiche.trgfn_emittenti_fiscali_default_guard](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_default_guard) — il gestore globale è uno e uno solo
> * [anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_guard_ritiro_gestore) — il gestore globale e la data di ritiro non stanno sulla stessa azienda
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — niente di nuovo nasce su un'azienda ritirata
> * [dbops.trgfn_child_requires_non_obsolete_via_ponte](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_via_ponte) — nemmeno un cliente nuovo su un billing account che c'è già
> * [vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato](/dbzero/vendite/funzioni/trgfn_contratti_guard_rinnovo_emittente_ritirato) — il contratto di un'azienda ritirata non si rinnova
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — la data di ritiro confrontata con la data operativa
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — i parametri d'importo effettivi, con quelli dell'azienda
> * [anagrafiche.fn_utilities_emittente](/dbzero/anagrafiche/funzioni/fn_utilities_emittente) — le utilities di un'azienda: ammesse, gestite, coi parametri effettivi
> * [anagrafiche.fn_utility_aperte_iscrizione](/dbzero/anagrafiche/funzioni/fn_utility_aperte_iscrizione) — le utilities che l'azienda apre a chi si iscrive da sé
> * [script.fn_guard_utility_tipo_ruolo](/dbzero/script/funzioni/fn_guard_utility_tipo_ruolo) e [anagrafiche.fn_lookup_utilities_per_ba](/dbzero/anagrafiche/funzioni/fn_lookup_utilities_per_ba) — le utilities ammesse per un ruolo nella scrittura, e quelle proponibili per un billing account
> * [config.trgfn_utilities_tipi_ruolo_guard_uscita_ef](/dbzero/config/funzioni/trgfn_utilities_tipi_ruolo_guard_uscita_ef) — un'utility gestita resta ammessa per `EF`
> * [anagrafiche.trgfn_emittenti_fiscali_ba_set_utility](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_ba_set_utility) — il collegamento del billing account porta la sua utility
> * [anagrafiche.fn_get_emittente_fiscale_id](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_id) / [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) — l'azienda che fattura un billing account, col suo ruolo o col suo `id`
> * [vendite.trgfn_emittenti_fiscali_provision_registri](/dbzero/vendite/funzioni/trgfn_emittenti_fiscali_provision_registri) — i registri di numerazione, quello standard delle fatture compreso, alla nascita e alla riattivazione
> * [vendite.fn_coppie_fattura_scoperte](/dbzero/vendite/funzioni/fn_coppie_fattura_scoperte) — i documenti fiscali che un emittente non saprebbe numerare
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'azienda di un billing account
> * [anagrafiche.trgfn_billing_account_link_ef](/dbzero/anagrafiche/funzioni/trgfn_billing_account_link_ef) — il billing account nasce collegato: all'azienda di chi lavora, o al gestore globale
> * [script.fn_get_ba_nuovo_emittente_sr_id](/dbzero/script/manual/fn_get_ba_nuovo_emittente_sr_id) — l'azienda a cui nasce legato un billing account: chi agisce, poi la predefinita
> * [anagrafiche.trgfn_efba_guard_storia_emittente](/dbzero/anagrafiche/funzioni/trgfn_efba_guard_storia_emittente) / [anagrafiche.fn_guard_ba_cambio_emittente](/dbzero/anagrafiche/funzioni/fn_guard_ba_cambio_emittente) — il cambio d'azienda, solo senza documenti
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — la storia: qualunque documento, anche in bozza
> * [anagrafiche.fn_guard_albero_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_emittente) — padre e figli sulla stessa azienda
> * [anagrafiche.fn_guard_istanza_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_ba_emittente) — i billing account di un'istanza sulla stessa azienda
> * [script.trgfn_prevent_modification_generic](/dbzero/script/funzioni/trgfn_prevent_modification_generic) — il collegamento non si cancella e non si sposta
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — ogni documento di vendita, fattura compresa, è dell'azienda del suo billing account
> * [script.fn_check_user_can_create_ba](/dbzero/script/funzioni/fn_check_user_can_create_ba) — chi può creare un billing account
> * [script.fn_change_user_emittenti_scope](/dbzero/script/funzioni/fn_change_user_emittenti_scope) — il verbo che assegna un operatore a un'azienda, riservato al super admin
> * [script.fn_get_user_emittenti_scope](/dbzero/script/funzioni/fn_get_user_emittenti_scope) — l'azienda dell'operatore, come la mostra il drawer
> * [script.fn_check_ultimo_super_admin_attivo](/dbzero/script/funzioni/fn_check_ultimo_super_admin_attivo) — l'ultimo super admin non si sposta
> * [config.trgfn_user_emittenti_fiscali_guard_delete](/dbzero/config/funzioni/trgfn_user_emittenti_fiscali_guard_delete) — l'assegnazione non si cancella fuori dal verbo
> * [config.fn_imposta_emittente_attivo](/dbzero/config/funzioni/fn_imposta_emittente_attivo) — la scelta dell'azienda di lavoro
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi è super admin
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — l'utente può lavorare su quest'azienda?
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — le aziende che l'utente vede
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'azienda su cui agisce chi lavora
> * [script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale) — l'azienda di una riga nuova, presa da chi la scrive
> * [script.fn_get_setup_status](/dbzero/script/funzioni/fn_get_setup_status) — i contatori del banner degli operatori
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) / [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — i verbi del super admin che aprono, correggono, accendono e spengono una porta
> * [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — la forma canonica dell'indirizzo di una porta, quella del confronto
> * [script.fn_porta_url_canonico](/dbzero/script/funzioni/fn_porta_url_canonico) — la forma dell'indirizzo pubblico di una porta, quella dei link
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — la porta da cui arriva una richiesta: l'azienda, l'indirizzo pubblico, il percorso
> * [script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale) — l'indirizzo della porta principale di un'azienda, da cui partono i link ai suoi clienti
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti che una porta apre a chi entra
> * [dbops.vw_emittenti_regime_non_confermato](/dbzero/dbops/views/vw_emittenti_regime_non_confermato) — le aziende attive col regime mai dichiarato
> * [dbops.vw_operatori_senza_emittente](/dbzero/dbops/views/vw_operatori_senza_emittente) — gli operatori che non vedono nessuna azienda
> * [dbops.vw_emittenti_non_serviti](/dbzero/dbops/views/vw_emittenti_non_serviti) — le aziende che un processo automatico non serve
>
> **Vedi anche** — API e service backend:
>
> * [API Emittenti Fiscali](/backend/anagrafiche/manual/api_emittenti_fiscali) — anagrafica dell'emittente, billing account e utilities
> * [API Amm. Software](/backend/amm-software/manual/api_amm_software) — l'azienda degli operatori e lo stato dell'impianto
> * [API User Profile](/backend/core/manual/api_user_profile) — `/me/` e l'emittente di lavoro
>
> **Vedi anche** — guide correlate:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli; perché il soggetto non ha un emittente
> * [Generazione di un Cliente](/guide/generazione-cliente) — l'emittente del cliente, che si sceglie una volta
> * [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il perimetro per azienda, le policy e i guard di scrittura
> * [Contratto GUC applicativo](/guide/contratto-guc-app) — `app.current_emittente_id`, l'azienda della sessione
> * [Risorse Umane e Accessi](/guide/risorse-umane-e-accessi) — il ciclo di vita dell'operatore e il primo amministratore; le vesti del cliente, una per azienda
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il login del cliente dalla porta della sua azienda
> * [Numerazione Documenti e Codici](/guide/numerazione-documenti-e-codici) — i registri per azienda e la sigla nei codici
> * [Configurazione Liste](/guide/configurazione-liste) — le liste certificate «multi-emittente»
> * [Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri) — i parametri per azienda

---

## Introduzione

Un **emittente fiscale** è un'azienda per cui l'installazione emette documenti: fatture, DDT, ordini, contratti.
Un'installazione può averne una sola, la ditta che usa il programma, oppure più di una: un gruppo con tre società,
uno studio che fattura per conto di più clienti. Ogni documento, ogni billing account e ogni operatore sta sotto
**un** emittente, e chi lavora vede i dati dell'emittente in cui sta lavorando.

Due persone hanno a che fare con gli emittenti, in due modi diversi:

* il **super admin** li definisce, decide per quale emittente lavora ciascun operatore e può lavorare dentro
  qualunque emittente;
* l'**operatore** lavora dentro il suo emittente e non lo sceglie: lo trova già deciso.

**Cosa troverai in questa guida:**

* che cos'è un emittente, e che cosa nasce con lui;
* come il super admin lo definisce, lo collega ai clienti, gli apre le porte, lo spegne o lo ritira;
* come il super admin assegna gli operatori;
* l'emittente di lavoro: come lo vive l'operatore, come lo sceglie il super admin;
* che cosa è rifiutato, e perché.

---

## Il modello in sintesi

```text
soggetto con partita IVA (chi è)
    └── ruolo EF (soggetti_ruoli)
            └── emittenti_fiscali (l'azienda che emette)
                    │   codice (sigla) · regime fiscale · bollo · arrotondamento · valuta · attivo
                    │
                    ├── emittenti_fiscali_billing_account   per quale azienda fattura ogni cliente
                    │       └── una riga «gestore globale» (is_default): l'azienda di riserva
                    ├── emittenti_fiscali_utilities          le utilities che l'azienda gestisce
                    ├── emittenti_fiscali_porte              gli indirizzi da cui entrano i suoi clienti (accesi o spenti)
                    ├── registri di numerazione              uno per famiglia di documento
                    │
                    ├── user_emittenti_fiscali               l'operatore che lavora per quest'azienda (una per operatore)
                    └── user_emittente_attivo                l'azienda scelta dal super admin, riproposta al login
```

* **Emittente** = il ruolo `EF` di un soggetto, più le impostazioni dell'emissione. Il nome non è suo: è la ragione
  sociale del soggetto.
* **Assegnazione** = l'unico emittente per cui un operatore lavora.
* **Porta** = un indirizzo dell'azienda (per esempio `clienti.rossi.it` o `portale.it/rossi`) da cui i suoi clienti
  entrano, nel portale come nel negozio. Il cliente che entra da lì vede i suoi dati con quell'azienda.
* **Emittente di lavoro** = l'azienda della sessione. Per l'operatore è sempre la sua; il super admin la sceglie
  dalla barra in alto.

### Due chiavi per la stessa azienda

L'emittente ha due identificativi: l'`id` della riga di `emittenti_fiscali` e il `soggetto_ruolo_id` del suo ruolo
`EF`. Alcune tabelle puntano al primo (ordini, contratti, l'assegnazione degli operatori), altre al secondo
(fatture, commesse, registri, listini, il collegamento dei billing account). Quale tabella usa quale chiave, e
perché, lo spiega [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici), §5b.

L'azienda che fattura un billing account si chiede con una chiave o con l'altra: `fn_get_emittente_fiscale_id`
risponde il ruolo, `fn_get_emittente_fiscale_pk` l'`id`. Tutte e due partono dal **billing account**, non da una
delle due chiavi, e rispondono con il suo collegamento. Un id che non è un billing account è rifiutato: un id
sbagliato non diventa un'azienda, né quella di chi agisce né il gestore globale. Senza billing account (un lotto
di fatturazione, che raccoglie clienti diversi) `fn_get_emittente_fiscale_id` risponde il gestore globale.

---

## Chi fa che cosa

| | Super admin | Operatore |
| --- | --- | --- |
| Vede la pagina **Amm. Software → Emittenti Fiscali** | sì | no: il menu non c'è, e la rotta porta a «accesso negato» |
| Crea, modifica, spegne un emittente | sì | no |
| Collega billing account e utilities a un emittente | sì | no |
| Apre, corregge, accende o spegne una porta dell'emittente | sì | no |
| Assegna un operatore a un emittente | sì | no |
| Lavora dentro un emittente | in quello che sceglie, oppure in «Tutti gli emittenti» in sola lettura | sempre e solo nel suo |
| Cambia l'emittente di lavoro | sì, dalla barra in alto | no: vede il logo e il nome del suo |
| Vede i dati | di tutti gli emittenti, o di quello scelto | del suo emittente; nessuno se non è assegnato |

**Super admin** vuol dire avere attivo il profilo `SUPER_ADMIN` sull'identità operatore
([script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin)). Lo si concede dal drawer dell'operatore,
con l'interruttore «Accesso Super Admin». Il superuser di Django non conta. Il primo super admin di
un'installazione nuova nasce col verbo di primo impianto: lo racconta
[Risorse Umane e Accessi](/guide/risorse-umane-e-accessi).

⚠️ **Un super admin assegnato a un emittente è un «admin di emittente»**: ha tutti i permessi del super admin, ma
vede e lavora solo dentro quell'emittente, come un operatore, e non ha la scelta in alto. Il super admin che sceglie
fra tutti gli emittenti è quello **senza** assegnazione.

---

## Parte 1 — Il super admin definisce l'emittente

La pagina è **Amm. Software → Emittenti Fiscali**. La lista mostra codice, ragione sociale, identificativo fiscale,
partita IVA, stato, valuta e regime, e si filtra per testo e per stato. Il pulsante «Nuovo emittente fiscale» apre
il drawer, e un clic su una riga apre lo stesso drawer in modifica. Dal menu della riga si aprono i drawer dei
billing account, delle utilities e dei registri di numerazione.

### Il soggetto: un'azienda con partita IVA

L'emittente si crea **da un soggetto che esiste già**, scelto nel drawer, e il soggetto deve avere la **partita
IVA**. Senza, il drawer lo dice e nasconde il resto del modulo. Un soggetto ha un emittente al massimo: il
secondo è rifiutato.

Il soggetto riceve il ruolo `EF`, se non ce l'ha già, e l'emittente **è** quel ruolo. Il legame non si cambia dopo:
un emittente non passa a un altro soggetto. Ragione sociale, partita IVA, sede e forma giuridica restano sul
soggetto e si modificano lì. L'emittente non ha una descrizione sua.

La partita IVA dell'azienda segue la regola di ogni identificativo fiscale: una volta scritta la corregge, finché
nessun documento fiscale la porta, l'operatore col livello `Tutto` sui soggetti che ha l'azienda nel suo
perimetro; poi solo il super admin. Le fatture dell'azienda chiudono la finestra come quelle dei suoi clienti
(vedi [Soggetti e ruoli anagrafici](soggetti-e-ruoli-anagrafici.md), «L'identificativo fiscale, una volta scritto, non si cambia»).

### Il codice: la sigla dell'azienda

Il **codice** è una sigla da 2 a 10 caratteri, solo lettere e cifre (`A-Z`, `0-9`). Il database la scrive in
maiuscolo e rifiuta tutto il resto: un trattino non viene tolto in silenzio, viene respinto
(`E_EMITTENTE_CODICE_FORMA_NON_VALIDA`). Il drawer blocca già i caratteri non ammessi mentre si scrive.

⛔ **La sigla non si cambia dopo la creazione** (`E_CODICE_NON_MODIFICABILE`), ed è unica nell'installazione. Va
scelta con cura perché entra nei codici dei documenti, per esempio quello della commessa `CMM-<sigla>-<anno>-<numero>`
([Numerazione Documenti e Codici](/guide/numerazione-documenti-e-codici)).

### Il regime fiscale: si dichiara, e resta scritto chi l'ha fatto

Il **regime fiscale** (RF01 ordinario, RF17 IVA per cassa…) si sceglie dal catalogo `config.regimi_fiscali` e
decide, fra le altre cose, l'esigibilità dell'IVA sui documenti: un emittente RF17 emette a esigibilità differita.

La **conferma** del regime è derivata dal database. Ogni volta che il regime viene scritto, anche con lo stesso
valore, il database annota data e autore (`regime_fiscale_confermato_il`, `_da`); nessuno scrive quelle due colonne a
mano (`E_EMITTENTE_REGIME_CONFERMA_DERIVATA`). Nel drawer si vede una di tre righe: «Regime confermato il … da …»,
«Regime non ancora confermato» col pulsante «Conferma il regime», oppure «Il regime sarà confermato al salvataggio».

⚠️ Un emittente creato senza regime nasce **RF01 non confermato**: il valore c'è, ma nessuno l'ha dichiarato. Le
aziende attive in questo stato stanno in `dbops.vw_emittenti_regime_non_confermato`, che deve restare vuota.

### Bollo, arrotondamento e valuta

* **Bollo automatico**, con la sua **soglia**: la soglia si compila solo se il bollo automatico è acceso.
* **Arrotondamento** del totale a pagare: `UP`, `DOWN`, `HALF_UP`, `HALF_DOWN`. Gli importi di riga restano ai centesimi.
* **Valuta** predefinita dei documenti: una valuta del catalogo (`config.valute`), come quella di un billing account.

I valori proposti alla creazione vengono dai parametri `EMITTENTE_DEFAULT_BOLLO_AUTO`, `EMITTENTE_DEFAULT_BOLLO_SOGLIA`
e `EMITTENTE_DEFAULT_ROUNDING_POLICY` ([Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri)).

### Che cosa nasce insieme all'emittente

La creazione è **un'operazione sola**
([anagrafiche.fn_crea_emittente_fiscale](/dbzero/anagrafiche/funzioni/fn_crea_emittente_fiscale)): il ruolo `EF`,
la riga dell'emittente e la conferma del regime, se è stato indicato. Con lei nascono, da sole:

* i **registri di numerazione delle famiglie non fiscali** (DDT, ordini, commesse, resi): l'emittente può emetterli
  subito. Rinascono anche quando un emittente spento si riaccende;
* il **registro standard delle fatture**, valido per tutte le utility e collegato a ogni coppia tipo documento e
  natura che l'emittente non ha già coperto con un registro suo: la prima fattura si può numerare subito;
* se è il **primo emittente** dell'installazione, la riga del **gestore globale** (vedi sotto).

⚠️ **Il registro standard è dell'emittente, non un ripiego comune.** Ogni registro è intestato a un'azienda: un
registro generico fra aziende non c'è, ed è voluto, perché è meglio fermarsi che numerare sul progressivo di
un'altra azienda. Chi vuole serie separate, per esempio un registro per una sola utility, le configura dal drawer
«Registri di numerazione» dell'emittente: il registro di **una** utility vale per quella, e lo standard continua a
coprire le altre. Quali documenti un emittente non saprebbe numerare lo dice
[vendite.fn_coppie_fattura_scoperte](/dbzero/vendite/funzioni/fn_coppie_fattura_scoperte).

### Il gestore globale

Fra i collegamenti dei billing account c'è **una riga speciale, senza billing account**: il **gestore globale**
(`is_default`). È l'azienda con cui nasce un billing account quando non c'è un utente che lavora (un processo
notturno, una migrazione) o quando chi lo crea non ha un'azienda sua. Decide solo i billing account che
**nasceranno**: ogni billing account già nato ha il suo collegamento, e spostare il gestore globale non cambia
l'azienda di nessun cliente.

* Il primo emittente creato diventa gestore globale da solo.
* Il gestore globale è **uno e uno solo** (`E_EMITTENTE_DEFAULT_SINGLETON`): si può spostare su un'altra azienda, ma
  non può sparire: si sposta modificando la sua riga, che non si cancella (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`) e non
  diventa il collegamento di un billing account (`E_BA_COLLEGAMENTO_NON_SI_SPOSTA`). Nel drawer dei billing account
  di un emittente l'unico gesto è «Rendi predefinita», che **sposta** la riga su quell'emittente (`POST` a corpo
  vuoto); è spento quando l'emittente lo è già, e quando ha una data di ritiro (lo dice sotto il pulsante).
* Il gestore globale e una data di ritiro **non stanno sulla stessa azienda**, nemmeno con una data futura
  (`E_EMITTENTE_RITIRO_GESTORE_GLOBALE`): prima di ritirare l'azienda che lo ha, si rende predefinita un'altra; e il
  gestore non si sposta su un'azienda che ha una data di ritiro.
* Senza nessun emittente non nasce nessun billing account (`E_EMITTENTE_DEFAULT_MISSING`): un cliente fattura sempre
  per un'azienda.
* ⛔ **Il gestore globale non è l'azienda di chi lavora.** Un operatore senza assegnazione, o un super admin in
  «Tutti gli emittenti», non ricade sul gestore globale: non ha un'azienda su cui scrivere.

### I billing account: per quale azienda fattura un cliente

Il cliente non ha un emittente: ce l'ha il suo **billing account**, uno solo, e sempre. Il collegamento nasce quando
nasce il billing account, con l'azienda in cui lavora chi lo crea o, senza, col gestore globale; dal drawer
«Vedi billing account» il super admin vede i collegamenti, in consultazione. Un collegamento **non si cancella** e **non passa a un
altro billing account** (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`, `E_BA_COLLEGAMENTO_NON_SI_SPOSTA`), e il billing account
stesso non si cancella (`E_BA_NON_SI_CANCELLA`): un cliente si chiude annullandolo. Un cliente cambia azienda solo
**modificando l'azienda sul suo collegamento**. Come si decide l'azienda di un cliente, e quando non si può più
cambiare, lo spiega [Generazione di un Cliente](/guide/generazione-cliente). In breve, ogni cambio passa da tre
cancelli:

* **la storia**: un billing account con almeno un documento, di qualunque famiglia e in qualunque stato, **anche in
  bozza**, non cambia azienda (`E_BA_EMITTENTE_CON_STORIA`). La finestra per correggere c'è finché il billing account
  non ha nessun documento; chi ha sbagliato azienda e ha già scritto documenti li cancella prima;
* **l'albero**: un billing account padre e i suoi figli stanno sotto la stessa azienda (`E_ALBERO_EMITTENTE_MISTO`);
* **l'istanza**: i billing account di una stessa istanza di servizio stanno sotto la stessa azienda
  (`E_ISTANZA_EMITTENTI_DIVERSI`, o `E_MODIFICA_RISERVATA_AMMINISTRATORE` se l'altro billing account è di un'azienda che chi agisce non
  vede).

Lo spostamento si ferma anche se il billing account era l'ultimo conto del cliente con l'azienda di prima e lì il
cliente ha un accesso al portale acceso (`E_VESTE_AZIENDA_SENZA_CONTO`): l'accesso non vedrebbe più niente. Si
revoca prima l'accesso ([Risorse umane e accessi](/guide/risorse-umane-e-accessi)).

Si ferma, alla conferma, anche il billing account che ha un reseller: il reseller è di un'azienda, e quello di
prima non segue il cliente nella nuova (`E_BA_RESELLER_ALTRA_AZIENDA`). Si toglie prima il reseller, e nella nuova
azienda se ne dà uno suo.

I cancelli guardano solo il collegamento di un billing account che nasce o cambia azienda: lo spostamento del
gestore globale non tocca nessun cliente, e non si giudica.

### Le utilities che l'azienda gestisce

Un'utility è un tipo di business ([che cosa vuol dire](/guide/tipo-di-business-utility)). Ogni azienda **gestisce**
un elenco di utilities, e tratta solo quelle: una riga in
[anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) per
utility. Un'azienda senza righe non ne gestisce nessuna. L'elenco lo scrive il super admin, e un'utility si può
attivare solo se la matrice Utilities/Ruoli la ammette per il ruolo `EF`
([Configurazione Liste](/guide/configurazione-liste), §11.1).

Quali utilities un'azienda può attivare, quali gestisce e con quali parametri lo dice una funzione sola,
[anagrafiche.fn_utilities_emittente](/dbzero/anagrafiche/funzioni/fn_utilities_emittente); la tendina delle
utilities di un billing account propone solo quelle gestite.

Il database lo fa valere dove la coppia azienda e utility nasce:

* un **billing account** nasce solo su un'utility che la sua azienda gestisce, e passa a un'altra azienda solo se
  anche quella la gestisce (accanto agli altri cancelli del cambio d'azienda, sopra). Il controllo si fa alla
  conferma, sull'azienda finale: un cliente che nasce sull'azienda predefinita e si sposta subito non si ferma a
  metà;
* i documenti che portano l'azienda senza passare dal billing account (listini, listini per categoria di cliente,
  commesse, fatture, registri e lotti di fatturazione) stanno su un'utility gestita. Un registro o una fattura
  **senza utility** non si giudica;
* gli altri documenti di vendita prendono l'utility dal loro billing account. Un DDT o un reso senza cliente non
  hanno nemmeno l'utility: utility e billing account ci sono insieme o mancano insieme
  (`chk_ddt_ba_utility_insieme`, `chk_resi_ba_utility_insieme`).

Il rifiuto arriva come violazione della chiave esterna verso la riga dell'azienda, e l'applicazione lo traduce in
`E_UTILITY_NON_GESTITA` («l'azienda non gestisce questa utility»), sul campo dell'utility.

Un'utility attivata non si spegne: la riga resta finché l'azienda la gestisce. Un'attivazione sbagliata si
**cancella**, finché nessun billing account e nessun documento la usano; dopo, la cancellazione è respinta. Finché
un'azienda gestisce un'utility, l'utility resta ammessa per il ruolo `EF` nella matrice
(`E_UTILITY_EF_GESTITA`).

Sulla stessa riga il super admin può configurare i **parametri d'importo** dell'azienda per l'utility, tutti
facoltativi: i decimali del totale a pagare (da 0 a 2), il metodo di arrotondamento, le soglie minima e massima di
fatturazione (tutte e due o nessuna). Senza un valore valgono la policy dell'azienda e i parametri di sistema
([anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility)).

**Le utilities aperte all'iscrizione.** Sulla stessa riga l'azienda dice se l'utility è **aperta** a chi si iscrive
da sé dalle sue porte (`aperta_iscrizione`). Chi si iscrive sceglie l'utility del suo conto fra quelle aperte; se ne
è aperta una sola nasce su quella, e se non ne è aperta nessuna l'iscrizione dalle porte dell'azienda è chiusa
(`E_ISCRIZIONE_CHIUSA`). Un'utility non aperta si rifiuta (`E_ISCRIZIONE_UTILITY_NON_APERTA`), e con più utility
aperte la scelta è obbligatoria (`E_ISCRIZIONE_UTILITY_DA_SCEGLIERE`). Le
legge [anagrafiche.fn_utility_aperte_iscrizione](/dbzero/anagrafiche/funzioni/fn_utility_aperte_iscrizione). Un'utility
che chiede il PDP non si apre, perché chi si iscrive non ne ha ancora uno (`E_UTILITY_PDP_NON_APRIBILE`); e
un'utility aperta in qualche azienda non passa a chiedere il PDP finché non la chiudono tutte
(`E_UTILITY_APERTA_ISCRIZIONE`).

**Le utilities col negozio.** Sulla stessa riga l'azienda dice anche se su quell'utility ha il **negozio
dell'area clienti** (`aperta_negozio`): i clienti che hanno il conto su di lei, su quell'utility, vedono il catalogo e
ordinano. Senza il segno il cliente non compra, e nell'area clienti rilegge soltanto gli ordini già fatti. Il segno
nasce spento, è indipendente dall'apertura all'iscrizione, e si accende anche su un'utility che chiede il PDP: il
negozio serve anche chi ha il contatore. Si accende solo se l'azienda ha un'email fra i suoi contatti predefiniti
(`E_SHOP_NEGOZIO_SENZA_EMAIL_AZIENDA`): da lì rispondono i clienti alle mail del negozio. Chi lo legge, e le altre condizioni per cui il negozio
è aperto a un cliente, stanno in [Negozio dell'area clienti](/guide/negozio-area-clienti).

### Le porte: da dove entrano i clienti dell'azienda

Un cliente non sceglie l'azienda di cui è cliente: la dice l'indirizzo da cui entra. Ogni azienda ha le sue
**porte**, uno o più indirizzi: un nome a sé (`clienti.rossi.it`) o un nome condiviso con un percorso
(`portale.it/rossi`). Il portale e il negozio passano dalla stessa porta. Chi è cliente di due aziende ha una veste
per ciascuna, ed entrando dalla porta di una vede solo quello che ha con lei: i suoi conti, i documenti, gli
ordini di quell'azienda.

Le regole della porta:

* **Una porta ha due forme dello stesso indirizzo.** L'**indirizzo pubblico** è quello che il super admin scrive e
  che va nei link mandati ai clienti: con `http://` o `https://` (se manca, vale `https://`), con `www.` se il sito
  lo usa, con la porta di rete se non è quella solita
  ([script.fn_porta_url_canonico](/dbzero/script/funzioni/fn_porta_url_canonico)). La **chiave del confronto** ne
  deriva e non guarda maiuscole, schema, `www.` in testa, porta di rete e barra finale
  ([script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico)): `https://www.rossi.it`
  e `http://rossi.it:8080/` sono lo stesso indirizzo. Uno che non ha la forma di un indirizzo web è rifiutato
  (`E_PORTA_INDIRIZZO_NON_VALIDO`).
* **Un indirizzo è di una sola azienda**, e resta suo anche spento: un indirizzo già usato, acceso o spento, non si
  dà a un'altra porta (`E_PORTA_INDIRIZZO_OCCUPATO`).
* **Una porta per azienda è la principale.** Da lì partono i link che non nascono da una richiesta del cliente, come
  l'invito che l'operatore gli manda ([script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale)).
  La prima porta di un'azienda nasce principale, e lo diventa anche una porta nuova di un'azienda che non ne ha;
  il super admin sposta il titolo su un'altra porta accesa. Una porta spenta non è principale: spegnere la
  principale lascia l'azienda senza, finché il super admin non ne indica un'altra. Senza porta principale l'invito
  di un cliente non parte (`E_AZIENDA_SENZA_PORTA`): il cliente non avrebbe da dove entrare.
* **L'azienda della porta non cambia.** Una porta data all'azienda sbagliata si spegne, e se ne apre un'altra.
* **Una porta non si cancella: si spegne.** Spenta, non apre più il login, e l'indirizzo resta occupato.
* **La porta più precisa vince.** Fra `portale.it` e `portale.it/rossi`, chi entra da `portale.it/rossi/ordini` è
  della seconda. Un percorso combacia solo a una barra: `portale.it/rossi` non apre `portale.it/rossini`.
* **Le scrive solo il super admin**, con due verbi:
  [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) apre una porta
  accesa, [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) ne
  corregge l'indirizzo, la accende o la spegne e ne decide il titolo di principale. L'applicazione le legge e basta.
  A video stanno nella lista degli emittenti, voce **«Porte del portale»** del menu di riga
  (`GET`/`POST /api/v1/anagrafiche/emittenti-fiscali/<id>/porte/`, `PATCH …/porte/<porta_id>/`): una lista a
  catalogo (`anagrafiche.emittenti_fiscali_porte`) con l'indirizzo pubblico, la chiave del confronto, la
  principale e lo stato, che si cerca sui due indirizzi. Il clic su una porta ne apre il modulo sotto la lista,
  dove si scrive l'indirizzo pubblico; dal menu della riga si spegne, si riaccende e, su una porta accesa che non
  lo è, si rende principale.

Quale porta corrisponde a un indirizzo lo dice una regola sola
([script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo)): rende la porta, la sua azienda,
l'indirizzo pubblico e il percorso, scritto come nell'indirizzo pubblico (`/Rossi` anche per chi è arrivato da
`/rossi`; vuoto per una porta che è solo un nome). Un link che nasce da una
richiesta, come quello per reimpostare la password, si scrive con l'indirizzo pubblico della porta trovata, mai con
l'indirizzo dichiarato da chi chiama. Lo stesso percorso è la base delle pagine del frontend, che la chiede
all'avvio (`GET /api/v1/core/porta/`): `portale.it/Rossi/login` è la pagina di login della porta di Rossi. Al login il programma chiede al database quali vesti la porta apre a chi entra
([script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta)): le vesti cliente con l'azienda della
porta, e le vesti del fornitore, che non hanno un'azienda e si aprono da ogni porta. L'operatore non entra da una
porta. Un indirizzo che non è una porta accesa risponde `E_PORTA_NON_TROVATA`. Il percorso del login e la scelta
della veste li racconta [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth).

Le porte non hanno un perimetro per operatore: un indirizzo non è un dato del cliente.

### Spegnere o ritirare un emittente, mai cancellarlo

⛔ **Un emittente non si cancella** (`E_DELETE_NOT_ALLOWED`). Ha due gesti, che rispondono a due domande diverse
(la regola è quella di ogni voce con un ritiro: [Uso di obsoleto](/guide/uso-di-obsoleto)):

* **Spegnere** (togliere «Attivo») vuol dire «questa azienda non esiste»: serve solo per l'azienda **vuota**,
  creata per errore. Con qualunque cosa collegata (billing account, utilities gestite, operatori assegnati, documenti
  come ordini, contratti, preventivi, DDT e fatture, il magazzino, i registri, le contabili, i parametri per
  azienda) lo spegnimento è respinto con `E_ATTIVO_BLOCK_SI_RITIRA`: «si ritira con una data di ritiro».
  L'elenco completo delle righe che lo fermano, e le eccezioni volute (le stampe, la configurazione delle liste, il
  registro degli eventi), stanno nella scheda [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali).
* **Ritirare** (scrivere «Ritirato dal») è per l'azienda che ha lavorato e smette. Da quella data **non nasce niente di
  nuovo**, e quello che c'è **arriva in fondo**. Una data futura è un ritiro programmato: fino a quel giorno l'azienda
  lavora come sempre. Togliere la data la rimette in uso.

Che cosa si ferma dalla data, sempre con `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` («la voce a cui si collega è
ritirata»):

* un billing account nuovo, o il cambio d'azienda di un billing account verso di lei;
* un cliente nuovo, anche su un billing account che c'è già;
* un'utility attivata;
* preventivo, offerta, contratto, ordine, anche per i clienti che ci sono già: il ritiro è dell'azienda, non del
  cliente. Un preventivo o un'offerta accettati prima del ritiro non diventano un ordine dopo la data;
* un listino, una categoria–listino, un magazzino;
* una bolla senza un documento d'origine, cioè una vendita nuova.

Che cosa continua, perché discende da qualcosa nato prima: la bolla di un ordine in corso, il reso, la fattura
(anche del periodo di un contratto in corso), la nota di credito, l'incasso e i conti su cui l'azienda incassa, le
distinte, i registri (le note di credito di un anno nuovo vogliono il registro dell'anno), i processi automatici, gli
operatori assegnati. Il
contratto in corso arriva alla sua scadenza e non si rinnova: allungarne la scadenza, o toglierla, è respinto
(`E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA`); accorciarla resta possibile.

L'azienda ritirata si può ancora scegliere come azienda di lavoro: serve per incassare e rettificare. Nella lista
degli emittenti la colonna «Ritirato dal» mostra la data, vuota per l'azienda in uso, e il segno «Ritirata» quando
l'azienda è ritirata oggi, alla data operativa. Una data futura è un ritiro programmato: la colonna mostra la data,
senza il segno. Ordinando per quella colonna, la data vuota conta come la più lontana: «senza fine».

Il verso opposto dello spegnimento: niente di nuovo nasce sotto un emittente spento (`E_ATTIVO_PADRE_NON_ATTIVO`).

---

## Parte 2 — Il super admin assegna gli operatori

### Un operatore, un emittente

Un operatore lavora per **un emittente al massimo**: la riga in `config.user_emittenti_fiscali` è una per utente.
L'assegnazione si fa nel drawer dell'operatore (**Amm. Software → Operatori**), scheda «Dati», solo in modifica, nel
riquadro «Scope emittenti fiscali»:

* «**Un solo emittente**» e la scelta dall'elenco: l'operatore lavora per quell'azienda;
* «**Tutti gli emittenti (solo SUPER_ADMIN)**»: solo per un super admin, che non ha assegnazione e vede tutte le
  aziende. A un operatore normale il riquadro la mostra spenta.

Il salvataggio passa dal verbo [script.fn_change_user_emittenti_scope](/dbzero/script/funzioni/fn_change_user_emittenti_scope),
che solo un super admin può chiamare (`E_PERMESSO_NEGATO`) e che **sposta** l'operatore: toglie l'assegnazione di
prima e scrive la nuova nello stesso momento. Fuori dal verbo l'assegnazione di un utente attivo non si cancella
(`E_USER_EMITTENTE_DELETE_VIETATO`), e l'azienda di una riga non si riscrive (`E_EMITTENTE_NON_MODIFICABILE`).

⛔ **Un operatore normale non è mai «globale».** Per chi non è super admin il riquadro offre solo «Un solo
emittente»: un operatore appena creato lo trova già scelto, con l'elenco vuoto, e il Salva resta spento finché non
si sceglie l'azienda. Lo decide il database
([script.fn_get_user_emittenti_scope](/dbzero/script/funzioni/fn_get_user_emittenti_scope)), e il verbo rifiuta di
togliere l'azienda a un operatore normale (`E_OPERATORE_SCOPE_GLOBALE_SOLO_SUPER_ADMIN`). Per spostarlo si sceglie
un'altra azienda; per fermarlo si spegne l'operatore.

Il motivo: senza assegnazione un operatore normale **non vede nessuna azienda**. Non vede dati e non può creare
billing account finché esistono emittenti attivi.

### Chi non è ancora assegnato

«Non assegnato» non è «globale»: è lo stato di un operatore appena creato, che aspetta la sua azienda. Ci finisce
anche un super admin senza azienda a cui si toglie il profilo `SUPER_ADMIN`: diventa un operatore come gli altri, e va
assegnato.

Nella lista degli operatori un banner conta quelli non ancora assegnati a un emittente
([script.fn_get_setup_status](/dbzero/script/funzioni/fn_get_setup_status)). Sono le persone che mostra
`dbops.vw_operatori_senza_emittente`, che deve restare a zero righe: la regola è scritta solo lì, e il banner e il
controllo danno sempre lo stesso numero. È da assegnare chi può entrare nell'applicazione (veste di operatore
utilizzabile oggi, account acceso), non è super admin e non ha un'azienda. Gli utenti tecnici dei processi automatici non
entrano nel conto: la loro azienda la guarda `dbops.vw_emittenti_non_serviti`.

### L'ultimo super admin non si sposta

Se l'operatore è l'**ultimo super admin attivo**, il riquadro è spento e il suggerimento spiega perché
(`E_PROFILO_ULTIMO_SUPER_ADMIN`): assegnarlo a un'azienda gli toglierebbe la vista su tutte le altre, e
l'installazione resterebbe senza nessuno che la amministri per intero.

### I processi automatici hanno bisogno di un utente per azienda

Un processo automatico di dominio (un job notturno, una coda) lavora con un **utente tecnico**, e anche l'utente
tecnico ha la sua azienda. Un emittente attivo che un processo vivo non serve sta in
`dbops.vw_emittenti_non_serviti`: quando si aggiunge un emittente, si guarda lì quali utenti tecnici mancano.
Il modello delle identità dei processi sta in [Processi automatici: classe e identità](/guide/processi-automatici-classe-e-identita).

---

## Parte 3 — L'emittente di lavoro

Ogni sessione lavora **dentro un emittente**. Il backend lo porta nel token di accesso e, a ogni richiesta, lo
consegna al database come `app.current_emittente_id`, dopo aver controllato che l'azienda sia ancora attiva
([Contratto GUC applicativo](/guide/contratto-guc-app)). Il database lo usa **solo per restringere**: l'emittente di
lavoro non allarga mai ciò che l'utente può vedere.

### L'operatore: il suo emittente, sempre

L'operatore **non sceglie**: al login lavora nell'emittente a cui è assegnato.

* In alto, al posto della scelta, c'è il **nome** del suo emittente, come testo.
* Nei moduli il campo emittente è in **sola lettura** e porta già la sua azienda: ciò che crea nasce lì
  ([script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale)).
* Vede **solo** i dati del suo emittente. Le policy del database filtrano le righe, e i guard di scrittura
  respingono una riga di un'altra azienda (`E_SCOPE_EMITTENTE`), anche quando la si raggiunge per riferimento, come
  un lotto o una matricola di un'altra azienda (`E_RIFERIMENTO_DI_ALTRO_EMITTENTE`). Le regole stanno in
  [Architettura Permessi e Autorizzazioni](/guide/architettura-permessi-e-autorizzazioni), §6.3 e §7.
* Un operatore non assegnato non vede niente: va assegnato (Parte 2).

### Il super admin: sceglie dove lavorare

Il super admin senza assegnazione **sceglie** l'emittente di lavoro.

* **Al primo accesso** si apre la finestra «Seleziona l'emittente di lavoro», che non si chiude con ESC: si sceglie
  un'azienda e si preme «Inizia», oppure «Continua senza selezionare». Con un solo emittente la scelta è già
  proposta. Con nessun emittente la finestra non compare.
* **Dopo**, la scelta sta nella barra in alto: «Tutti gli emittenti» in testa, poi le aziende attive, ognuna col suo
  logo se ce l'ha (è [l'immagine del suo soggetto](/guide/soggetti-e-ruoli-anagrafici)). Sul telefono si vede il solo logo. Cambiare chiede
  conferma, **chiude le schede aperte e ricarica la pagina**; la conferma dice quante schede hanno modifiche non
  salvate, che andrebbero perse.
* La scelta è una **preferenza**, non un permesso
  ([config.fn_imposta_emittente_attivo](/dbzero/config/funzioni/fn_imposta_emittente_attivo)): al login successivo
  viene riproposta, se l'azienda è ancora attiva. Se nel frattempo è stata spenta, la preferenza si cancella e la
  sessione riparte da «Tutti gli emittenti».

### ⛔ «Tutti gli emittenti» è sola lettura

In «Tutti gli emittenti» il super admin vede i dati di tutte le aziende, ma **non crea documenti**: una riga nuova
non saprebbe di quale azienda è (`E_EMITTENTE_NON_RISOLTO`), e un billing account nuovo è respinto finché esistono
emittenti attivi (`E_BA_ADMIN_GLOBALE_VIETATO`). Il modulo lo dice: «Stai lavorando su tutti gli emittenti: scegline
uno dalla barra in alto per poter creare.» Non c'è un ripiego sul gestore globale.

Altri tre segni della modalità «tutti»:

* una **lista non certificata multi-emittente**, che non mostra da quale azienda viene ogni riga, non si apre e
  chiede di scegliere un emittente («Scegli un emittente per continuare»). Le liste certificate si aprono, e la
  ricerca avvisa che voci con lo stesso nome possono appartenere ad aziende diverse
  ([Configurazione Liste](/guide/configurazione-liste), §11.6);
* le **schede KPI** portano l'etichetta «— tutti gli emittenti»;
* un **parametro per azienda** si scrive sull'emittente scelto in alto: in «tutti» non c'è un'azienda su cui
  scriverlo ([Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri)).

### Un esempio: due società, tre persone

Un gruppo ha due società, ALFA e BETA. Anna è super admin senza assegnazione, Bruno è operatore di ALFA, Carla è
operatrice di BETA.

* Bruno entra e lavora in ALFA: vede i clienti e le fatture di ALFA, e quello che crea nasce in ALFA. I dati di BETA
  per lui non esistono.
* Carla, lo stesso in BETA.
* Anna, al primo accesso, sceglie ALFA. Vede ciò che vede Bruno e crea in ALFA. Passa a «Tutti gli emittenti» per un
  controllo d'insieme: vede ALFA e BETA insieme, ma per emettere una fattura di BETA sceglie BETA in alto.
* Se Anna assegnasse sé stessa a BETA, diventerebbe un'amministratrice di BETA: niente più scelta in alto, niente più
  dati di ALFA. Se è l'ultima super admin, il drawer non glielo lascia fare.

---

## Che cosa è rifiutato

| Situazione | Codice |
| --- | --- |
| Sigla vuota, troppo corta o lunga, con caratteri diversi da lettere e cifre | `E_EMITTENTE_CODICE_FORMA_NON_VALIDA` |
| Sigla modificata dopo la creazione | `E_CODICE_NON_MODIFICABILE` |
| Emittente spostato su un altro soggetto | `E_EMITTENTE_SOGGETTO_IMMUTABILE` |
| Conferma del regime scritta a mano | `E_EMITTENTE_REGIME_CONFERMA_DERIVATA` |
| Una chiave che la creazione non conosce | `E_CAMPO_NON_AMMESSO` |
| Cancellazione dell'emittente | `E_DELETE_NOT_ALLOWED` |
| Spegnimento di un'azienda che ha qualcosa collegato | `E_ATTIVO_BLOCK_SI_RITIRA` |
| Una radice nuova (billing account, cliente, utility, preventivo, offerta, contratto, ordine, listino, categoria–listino, magazzino, bolla senza origine, reseller) su un'azienda ritirata | `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` |
| La scadenza di un contratto di un'azienda ritirata allungata o tolta | `E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA` |
| La data di ritiro sull'azienda del gestore globale, o il gestore spostato su un'azienda con la data | `E_EMITTENTE_RITIRO_GESTORE_GLOBALE` |
| Una riga nuova sotto un emittente spento | `E_ATTIVO_PADRE_NON_ATTIVO` |
| Un cliente, un listino, una commessa, una fattura, un registro o un lotto su un'utility che l'azienda non gestisce; un cliente spostato su un'azienda che non la gestisce | violazione delle chiavi esterne `fk_…_utility_gestita`, che l'applicazione traduce in `E_UTILITY_NON_GESTITA` |
| Nessun gestore globale, con almeno un emittente (solo da una via di servizio: la sua riga non si toglie) | `E_EMITTENTE_DEFAULT_SINGLETON` |
| Un secondo gestore globale | violazione dell'indice unico `uq_emittenti_fiscali_ba_default` |
| L'azienda chiesta per un id che non è un billing account | `E_BILLING_ACCOUNT_NOT_FOUND` |
| I parametri d'importo chiesti per un ruolo che non è un emittente | `E_PARAMETRO_INVALIDO` |
| Un billing account con documenti, anche in bozza, che cambia azienda | `E_BA_EMITTENTE_CON_STORIA` |
| Il collegamento di un billing account, o la riga del gestore globale, cancellato | `E_BA_COLLEGAMENTO_NON_SI_TOGLIE` |
| Il collegamento passato a un altro billing account, o trasformato in gestore globale (o il contrario) | `E_BA_COLLEGAMENTO_NON_SI_SPOSTA` |
| Un billing account cancellato | `E_BA_NON_SI_CANCELLA` |
| Un billing account che nasce senza nessun emittente nell'installazione | `E_EMITTENTE_DEFAULT_MISSING` |
| Una valuta che non è nel catalogo | violazione di chiave esterna verso `config.valute` |
| Un albero di billing account su due aziende | `E_ALBERO_EMITTENTE_MISTO` |
| I billing account di un'istanza su due aziende | `E_ISTANZA_EMITTENTI_DIVERSI` |
| Un billing account creato in «Tutti gli emittenti» | `E_BA_ADMIN_GLOBALE_VIETATO` |
| Una riga nuova senza un'azienda di lavoro | `E_EMITTENTE_NON_RISOLTO` |
| Una riga, o un suo riferimento, di un'altra azienda | `E_SCOPE_EMITTENTE`, `E_RIFERIMENTO_DI_ALTRO_EMITTENTE` |
| Un operatore assegnato a più di un'azienda | `E_OPERATORE_SCOPE_MULTI_NON_AMMESSO` |
| «Tutti gli emittenti» per un operatore che non è super admin | `E_OPERATORE_SCOPE_GLOBALE_SOLO_SUPER_ADMIN` |
| L'assegnazione cambiata da chi non è super admin | `E_PERMESSO_NEGATO` |
| L'ultimo super admin assegnato a un'azienda | `E_PROFILO_ULTIMO_SUPER_ADMIN` |
| L'assegnazione di un utente attivo cancellata fuori dal verbo | `E_USER_EMITTENTE_DELETE_VIETATO` |
| Un emittente di lavoro spento o fuori dal perimetro dell'utente | `E_EMITTENTE_ATTIVO_NON_VALIDO` |
| L'indirizzo di una porta senza la forma di un indirizzo | `E_PORTA_INDIRIZZO_NON_VALIDO` |
| L'indirizzo di una porta già usato da un'altra porta, accesa o spenta | `E_PORTA_INDIRIZZO_OCCUPATO` |
| Una porta aperta o modificata da chi non è super admin | `E_PERMESSO_NEGATO` |
| Il login o la domanda d'iscrizione da un indirizzo che non è una porta accesa | `E_PORTA_NON_TROVATA` |
| La domanda d'iscrizione da un'azienda che non tiene aperta nessuna utility, o su un'utility non aperta | `E_ISCRIZIONE_CHIUSA`, `E_ISCRIZIONE_UTILITY_NON_APERTA` |
| Una porta spenta e principale insieme, nella stessa modifica | `E_SCRIPT_CHIAMATA_NON_VALIDA` |
| Il link o l'invito di un cliente su un'azienda senza porta principale | `E_AZIENDA_SENZA_PORTA` |

I testi dei messaggi stanno in `config.messaggi_errore`
([Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log)).

---

## Che cosa oggi non copre

* **Dopo il rilascio, fino alla passata delle automazioni**, le fatture, le commesse, i registri, i listini, i lotti
  di fatturazione, le contabili e le sistemazioni non fermano ancora lo spegnimento da sé: il controllo che le conta
  lo genera l'automazione ATTIVO, la sera o alla convergenza del rilascio. Nel frattempo le fermano le righe di mezzo
  (il collegamento del billing account, la riga dell'utility gestita).
* **La coda dei lavori** (`dbops.coda_lavori`) non ferma lo spegnimento: un lavoro è di passaggio.

---

## Buone pratiche

* **Prima l'emittente, poi gli operatori.** Un'installazione nuova: il super admin crea gli emittenti, poi assegna
  ogni operatore al suo. Il percorso completo sta in [Preparare ZeroERP all'uso](/configurazione-iniziale).
* **Scegliere la sigla una volta**: corta, leggibile, stabile. Non si cambia.
* **Dichiarare il regime** alla creazione, e tenere vuota `dbops.vw_emittenti_regime_non_confermato`.
* **Decidere le serie delle fatture prima della prima fattura**: il registro standard c'è già; chi vuole serie
  separate le configura prima di emettere.
* **Un'azienda che smette si ritira, non si spegne**: si scrive «Ritirato dal», dopo aver spostato il gestore globale
  se lo ha. Lo spegnimento è per l'azienda creata per errore.
* **Assegnare subito ogni operatore nuovo** al suo emittente: finché non lo è, non vede niente. «Globale» è la
  modalità del super admin, e per un operatore normale il database non la ammette.
* **Lavorare dentro un emittente** quando si crea; «Tutti gli emittenti» serve a guardare.
* **Controllare gli utenti tecnici** dei processi quando si aggiunge un emittente (`dbops.vw_emittenti_non_serviti`).

---

## I test

* `db/pgtap/anagrafiche/test-fn-crea-emittente-fiscale-v1.sql` — la creazione: il ruolo `EF`, i valori proposti, il
  regime RF01 non confermato, la conferma del regime dichiarato, i registri, le chiavi rifiutate, i doppioni.
* `db/pgtap/anagrafiche/test-emittenti-fiscali.sql` — il primo emittente fa nascere il gestore globale, il billing account
  che nasce collegato, il cambio d'azienda fatto modificando il collegamento, lo spegnimento respinto.
* `db/pgtap/anagrafiche/test-emittenti-fiscali-codice-forma.sql` — la forma della sigla.
* `db/pgtap/anagrafiche/test-emittente-ritirato-v1.sql` — il ritiro: le radici che si fermano, le conseguenze che
  passano, il contratto che non si rinnova, la data futura, la riapertura, il gestore globale, lo spegnimento che
  risponde «si ritira».
* `db/pgtap/anagrafiche/test-emittente-soggetto-immutabile-v1.sql` — l'emittente resta sul suo soggetto.
* `db/pgtap/anagrafiche/test-ba-cambio-emittente-storia-v1.sql`, `test-ba-storia-qualunque-documento-v1.sql`,
  `test-guard-albero-ba-omogeneo-v1.sql` — i cancelli dei billing account: la storia (anche una bozza), l'albero, e
  lo spostamento del gestore globale che non tocca nessuno.
* `db/pgtap/anagrafiche/test-billing-account-sempre-collegato-v1.sql` — il billing account nasce sempre collegato, il
  collegamento non si cancella né si sposta, il billing account non si cancella.
* `db/pgtap/anagrafiche/test-valuta-fk-billing-account-emittente-v1.sql` — la valuta dell'emittente e del billing
  account esiste nel catalogo.
* `db/pgtap/anagrafiche/test-billing-account-auto-link-ef.sql` — il collegamento alla nascita del billing account, e
  il divieto in «tutti».
* `db/pgtap/script/test-fn-change-user-emittenti-scope.sql` — l'assegnazione: un emittente o nessuno, mai due,
  l'ultimo super admin.
* `db/pgtap/config/test-user-emittenti-fiscali-immutable.sql`, `test-porta-scope-emittenti-v1.sql` — l'assegnazione
  non si riscrive e non si cancella fuori dal verbo.
* `db/pgtap/script/test-scope-emittenti-fail-closed-v1.sql` — l'operatore senza assegnazione non vede nulla.
* `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` — l'emittente di lavoro restringe, non allarga.
* `db/pgtap/script/test-trgfn-default-emittente-fiscale-v1.sql` — l'azienda di una riga nuova, e il rifiuto in
  «tutti».
* `db/pgtap/vendite/test-registri-per-emittente-v1.sql` — i registri per emittente.
* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` — le porte: la forma dell'indirizzo, l'indirizzo occupato anche
  da una porta spenta, i verbi del super admin, la porta più precisa che vince, le vesti che una porta apre.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — l'indirizzo pubblico e la chiave che ne deriva, la porta
  principale e le sue regole, la porta di un indirizzo col suo percorso, l'invito che senza porta principale non parte.

---

## Area tecnica — esempi

**Le aziende attive col regime mai dichiarato** — da tenere vuota:

```sql
SELECT * FROM dbops.vw_emittenti_regime_non_confermato;
```

**Gli operatori che non vedono nessuna azienda** — da assegnare dal drawer dell'operatore:

```sql
SELECT * FROM dbops.vw_operatori_senza_emittente;
```

**Le aziende che un processo automatico non serve** — mancano utenti tecnici:

```sql
SELECT * FROM dbops.vw_emittenti_non_serviti;
```

**Lo stato dell'impianto** — aziende attive e operatori assegnati, come li conta il banner:

```sql
SELECT jsonb_pretty(script.fn_get_setup_status());
```

---

{% include-markdown "signature-core.md" %}
