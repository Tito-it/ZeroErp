## 📘 Documentazione Concettuale – Funzione `script.fn_crea_utente_tecnico`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il processo che riceve l'utente tecnico
> * [dbops.processi_identita](/dbzero/dbops/tabelle/processi_identita) — il legame fra processo e utente
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste `OPERATORE` tecnica
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — il perimetro: una sola azienda
>
> Approfondimento viste:
>
> * [dbops.vw_processi_dominio_senza_identita](/dbzero/dbops/views/vw_processi_dominio_senza_identita) — i processi che non hanno ancora un utente tecnico
> * [dbops.vw_emittenti_non_serviti](/dbzero/dbops/views/vw_emittenti_non_serviti) — le aziende che un processo non serve
>
> Approfondimento funzioni:
>
> * [script.fn_applica_crea_utente_tecnico](/dbzero/script/funzioni/fn_applica_crea_utente_tecnico) — la primitiva che crea, senza permesso
> * [script.fn_riattiva_utente_tecnico](/dbzero/script/funzioni/fn_riattiva_utente_tecnico) — la compagna: riaccende un utente che esiste
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il permesso
> * [script.fn_processo_ammette_utente_tecnico](/dbzero/script/funzioni/fn_processo_ammette_utente_tecnico) — quale processo può avere un utente tecnico
> * [dbops.fn_sessione_del_migratore](/dbzero/dbops/funzioni/fn_sessione_del_migratore) — l'eccezione dei seed
>
> Guide:
>
> * [I lavori automatici](/guide/processi-automatici-classe-e-identita) — il tesserino di un processo

---

### 🎯 Scopo Principale

Crea l'utente con cui un processo automatico lavora i documenti di un'azienda: un utente vero, con un perimetro
vero, che non può fare login. È il verbo del super admin; la creazione la fa la primitiva
`script.fn_applica_crea_utente_tecnico`.

Un lavoro notturno che emette fatture deve poter rispondere a «per conto di chi stai scrivendo?» come una persona
che usa l'applicazione. Questa funzione gli dà quella risposta.

---

### ⛔ Il permesso sta in prima riga

È `SECURITY DEFINER` col `search_path` fissato, e prima di ogni altra cosa chiede il `SUPER_ADMIN` all'utente di
sessione (`script.fn_guard_super_admin`): un altro operatore, o nessun utente, riceve `E_PERMESSO_NEGATO`. È lo
stesso controllo dell'endpoint dei processi.

Fa eccezione la **sessione del migratore** (`dbops.fn_sessione_del_migratore`): gli utenti tecnici di seed li crea
il software, senza un utente, e non passano dal guard.

Le regole della creazione le tiene la primitiva, che l'applicazione non esegue: chiamare lei direttamente
aggirerebbe il permesso.

---

### ⭐ L'azienda è obbligatoria, ed è costitutiva

Un utente ha **una sola** azienda; più aziende le vede solo il super admin. Non esiste quindi «l'utente tecnico
della fatturazione», ma «l'utente tecnico della fatturazione per l'azienda Rossi»: se le aziende sono tre, gli
utenti sono tre, e la funzione si chiama una volta per coppia (processo, azienda).

Lo username è `processo@azienda`, col codice dell'azienda come è salvato: il codice ricevuto si cerca nella sua
forma normalizzata, e due grafie dello stesso codice danno lo stesso utente.

---

### Che cosa costruisce, in un colpo solo

| Pezzo | Che cosa è |
| --- | --- |
| utente Django | password **inutilizzabile**: nessuno può entrare al posto del processo |
| soggetto | un soggetto dedicato, senza natura, col suo contatto di riferimento; tipo di contatto e stato sono quelli proposti dalla configurazione |
| ruolo del soggetto | di tipo `PROC_AUTO`, il tipo riservato ai processi, l'unico che non chiede la natura (`config.tipi_ruoli.natura_richiesta`) |
| veste | `OPERATORE` col flag `tecnica`, accesa da subito |
| perimetro | la riga in `config.user_emittenti_fiscali`: quell'azienda e basta |
| legame | la riga in `dbops.processi_identita` |

⭐ È **un'unità sola**: o esistono tutti i pezzi, o nessuno. Un utente creato a metà (con la veste ma senza
perimetro, o il contrario) sarebbe peggio di nessun utente: girerebbe, e vedrebbe le cose sbagliate.

---

### ⭐ Il profilo, di norma, non si passa

Un profilo porta permessi applicativi, e un processo automatico non preme pulsanti: fa una cosa sola, col proprio
codice. Il default è quindi **nessun profilo**, il minimo privilegio. Se serve, dev'essere un profilo `AD_HOC`
acceso; ⛔ mai `SUPER_ADMIN`, che darebbe al processo il passaggio su ogni perimetro.

---

### Quali processi possono avere un utente tecnico

Un processo vivo (il ritiro, se programmato, non ancora raggiunto), di classe `DOMINIO`, su canale `PGAGENT`,
`COMMAND` o `CODA_AUTOMATICA`. ⛔ Un processo sul canale `CODA` si rifiuta: gira con l'identità dell'operatore che
lo accoda, e un utente tecnico cancellerebbe il nome di quella persona. La regola sta in
`script.fn_processo_ammette_utente_tecnico`, e la chiede anche la riattivazione.

Un processo ha al più un utente tecnico acceso per azienda. Se lo username esiste già ma l'utente è spento, la
creazione si ferma e indica il verbo giusto: l'utente non si rifà, si riaccende con
`script.fn_riattiva_utente_tecnico`.

---

### ⚠️ Gli utenti tecnici sono dati della macchina, non catalogo

Le chiamate che li creano stanno nei changeSet del contesto `dati_macchina`, che la CI non esegue: dipendono dalle
aziende di quell'installazione e scrivono righe in `django.auth_user`. Un ambiente nuovo nasce quindi **senza**
utenti tecnici, e i presidi `dbops.vw_processi_dominio_senza_identita` e `dbops.vw_emittenti_non_serviti` lo dicono
subito, invece di lasciarlo scoprire alla prima fatturazione muta.

---

### Codici errore

* `E_PERMESSO_NEGATO` — l'utente di sessione non è `SUPER_ADMIN`, o non c'è.
* `E_PROCESSO_NON_TROVATO` — il processo non esiste.
* `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` — il processo esiste ma è ritirato, non è di classe `DOMINIO` o non è
  su un canale ammesso.
* `E_UTENTE_TECNICO_EMITTENTE_NON_VALIDO` — l'azienda non esiste o è spenta.
* `E_UTENTE_TECNICO_PROFILO_VIETATO` — il profilo indicato non esiste, è spento o non è `AD_HOC`.
* `E_UTENTE_TECNICO_GIA_ESISTE` — il processo ha già un utente tecnico acceso per quell'azienda.
* `E_UTENTE_TECNICO_DA_RIATTIVARE` — lo username esiste già, spento: va riattivato, non rifatto.

---

### Test

* `db/pgtap/script/test-fn-crea-utente-tecnico.sql` — la fabbrica non è di `PUBLIC`; la password inutilizzabile;
  la veste `OPERATORE` tecnica senza profilo; un'azienda sola; il contatto di riferimento; i rifiuti del profilo
  non `AD_HOC`, del processo di coda e del doppione; il codice dell'azienda in un'altra grafia.
* `db/pgtap/script/test-fn-riattiva-utente-tecnico.sql` — la creazione che trova lo username spento si ferma
  indicando la riattivazione.

---

### Note di migrazione

* 2026-09-04 — nasce col cantiere dell'identità e del perimetro dei processi automatici; l'azienda diventa
  obbligatoria e gli utenti tecnici di seed si rifanno uno per azienda.
* 2026-11-25 — il permesso passa a DB: prima lo chiedeva solo l'endpoint.

---

{% include-markdown "signature-core.md" %}
