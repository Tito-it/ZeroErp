## 📘 Documentazione Concettuale – Tabella `anagrafiche.identita_digitali`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo d'impresa a cui la veste appartiene
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto che la veste dell'operatore umano pretende
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — lo stato della password, che è della credenziale e non della veste
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — il profilo di accesso legato alla veste
> * [config.identita_scope_bindings](/dbzero/config/tabelle/identita_scope_bindings) — il perimetro dei dati legato alla veste
> * [dbops.processi_identita](/dbzero/dbops/tabelle/processi_identita) — il processo automatico dietro un'identità tecnica
>
> Approfondimento viste:
>
> * [dbops.vw_credenziali_da_sanare](/dbzero/dbops/views/vw_credenziali_da_sanare) — le credenziali che il modello non ammette
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola «la veste vale oggi»
> * [anagrafiche.fn_sync_auth_user_is_active](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_is_active) — accende o spegne la credenziale secondo le sue vesti
> * [anagrafiche.trgfn_identita_digitali_guard_coerenza](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_coerenza) — il tipo di veste coerente col ruolo
> * [anagrafiche.trgfn_identita_digitali_guard_natura_credenziale](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_natura_credenziale) — persona o macchina, non tutte e due
> * [anagrafiche.trgfn_identita_digitali_guard_ultimo_super_admin](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_ultimo_super_admin) — il sistema non resta senza amministratore
> * [anagrafiche.fn_crea_operatore](/dbzero/anagrafiche/funzioni/fn_crea_operatore) — crea l'operatore, con la sua veste spenta
> * [anagrafiche.fn_invita_veste](/dbzero/anagrafiche/funzioni/fn_invita_veste) — l'invito: crea la veste del cliente o del fornitore, spenta
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — la madre della veste esterna
> * [anagrafiche.trgfn_identita_digitali_guard_conto_azienda](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_conto_azienda) — il cliente ha un conto con l'azienda della veste
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti con cui si entra da una porta
> * [anagrafiche.fn_accendi_veste](/dbzero/anagrafiche/funzioni/fn_accendi_veste) — accende la veste
> * [anagrafiche.fn_revoca_veste](/dbzero/anagrafiche/funzioni/fn_revoca_veste) — l'amministratore revoca la veste
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il nuovo invito toglie la revoca
> * [anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca_dal_verbo) — il segno della revoca solo dai verbi (a05)
> * [anagrafiche.trgfn_identita_digitali_guard_revoca](/dbzero/anagrafiche/funzioni/trgfn_identita_digitali_guard_revoca) — una veste revocata non si riaccende (a10)
> * [script.fn_crea_utente_tecnico](/dbzero/script/funzioni/fn_crea_utente_tecnico) — crea l'identità tecnica di un processo
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — vesti, credenziali e il blocco del login
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le porte del software e le loro vesti
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli d'impresa

---

### 🎯 Scopo Principale

`anagrafiche.identita_digitali` contiene le **vesti**: ogni riga lega un ruolo d'impresa di un soggetto
(`soggetto_ruolo_id`) a una credenziale Django (`auth_user_id`), e dice con quale porta del software quella
credenziale entra (`ruolo_applicativo`).

I tipi di veste sono quattro: l'operatore interno (`OPERATORE`), il cliente nell'area clienti (`CLIENTE`), il
fornitore nel suo portale (`FORNITORE_PORTALE`) e il sistema esterno integrato (`API_CLIENT`). La veste è
facoltativa: un soggetto che non usa il software non ne ha.

⭐ **La veste del cliente è per azienda.** Porta l'azienda da cui il cliente entra
(`emittente_soggetto_ruolo_id`), obbligatoria per `CLIENTE` e vuota per gli altri tipi
(`chk_identita_digitali_azienda_del_cliente`). Il cliente vede i conti del suo soggetto con quell'azienda, e alla
fine della transazione in cui la veste nasce, cambia chiave o si accende deve averne almeno uno
(`trgfn_identita_digitali_guard_conto_azienda`, `E_VESTE_AZIENDA_SENZA_CONTO`); la revoca passa sempre. Dall'altro
lato, il conto che cambia azienda non lascia una veste accesa senza conti
(`trgfn_efba_guard_vesti_accese_conto`). Lo stesso cliente che compra da
due aziende ha due vesti, una per azienda. Portale e shop non sono più due porte: l'area clienti è una sola, e i tipi
`CLIENTE_PORTALE` e `SHOP_CUSTOMER` sono ritirati (li rifiuta `chk_identita_digitali_ruolo_non_ritirato`).

⭐ **Le vesti del cliente sono sotto la RLS dell'azienda.** La veste `CLIENTE` la vedono l'operatore che ha la sua
azienda nel perimetro e la credenziale stessa; le vesti degli operatori, dei fornitori e dei processi le vedono
tutti. Le regole che decidono su tutte le vesti di una credenziale (la sincronizzazione dell'account, la natura della
credenziale) sono `SECURITY DEFINER`, e guardano anche le vesti che chi agisce non vede.

---

### Una credenziale, più vesti

Una credenziale è una persona, o un processo, che si autentica con una password sola; le sue vesti sono le porte in
cui entra. La stessa credenziale può avere la veste dell'operatore e quella del cliente, e lo stesso cliente può avere
più vesti, una per azienda da cui entra.

Gli indici unici valgono fra le vesti **accese**:

* `uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo` — una veste accesa per credenziale, ruolo d'impresa,
  tipo e azienda (un'azienda vuota conta come valore: `NULLS NOT DISTINCT`). Per il cliente e il fornitore è l'unica
  unicità: un cliente o un fornitore ha più referenti, un referente entra per più soggetti, e un cliente per più
  aziende, una veste per ciascuno;
* `uq_identita_digitali_auth_user_ruolo_attivo` — una credenziale ha al più una veste `OPERATORE` (o
  `API_CLIENT`) accesa;
* `uq_identita_digitali_sr_ruolo_attivo` — un ruolo d'impresa ha al più una veste `OPERATORE` (o
  `API_CLIENT`) accesa: una persona ha un solo accesso da operatore.

Gli ultimi due valgono solo per l'operatore e il client API, perché il resto del database e il backend danno
per scontato un operatore per credenziale. Per la stessa ragione un profilo personale (`AD_HOC`,
`SUPER_ADMIN`) si lega solo a una veste `OPERATORE`, e una veste che ne ha uno non cambia tipo
(`E_PROFILO_PERSONALE_SOLO_OPERATORE`): i profili si raccolgono per credenziale e tipo, e un profilo su una
veste di portale varrebbe per ogni soggetto della persona.

Le vesti spente non hanno limiti: restano, una per ogni volta che la porta è stata chiusa.

---

### ⭐ Una veste si spegne con `attivo = false` e tiene il suo tipo

Spegnere una veste vuol dire `attivo = false`, qualunque sia il tipo, e il tipo resta. `DISABILITATO` è una voce
storica dell'enum, che lo spegnimento dell'operatore scriveva al posto di `OPERATORE`: la tabella la rifiuta (il
CHECK `chk_identita_digitali_ruolo_non_ritirato`, e prima ancora il guard di coerenza), e resta nel tipo solo perché
la porta lo storico.

---

### La veste revocata non si riaccende

Quando la spegne l'amministratore, con `anagrafiche.fn_revoca_veste`, la veste porta il **segno della revoca**:
`revocata_at` (quando) e `revocata_da_user_id` (chi, la credenziale della sessione). Il CHECK
`chk_identita_digitali_revoca_coerente` vuole i due campi insieme, e una veste revocata spenta.

Il guard `trgfn_identita_digitali_guard_revoca` fa valere il segno su tutta la **quaterna** (credenziale, ruolo
anagrafico, tipo di veste, azienda): la veste revocata non si accende, e sulla stessa quaterna non nasce né si accende
un'altra veste. Una revoca su un'azienda non ferma la veste dello stesso cliente su un'altra. Il segno lo scrivono e lo
tolgono solo i verbi (la revoca, il nuovo invito con `anagrafiche.fn_togli_revoca_veste`, la riattivazione di un
utente tecnico); una veste revocata non si cancella e non cambia quaterna. Questa strada la fa valere
`trgfn_identita_digitali_guard_revoca_dal_verbo`, in fase a05, prima dei guard di valore della tabella. I verbi chiedono il permesso sul tipo di
veste e, per il cliente, sull'azienda (`anagrafiche.fn_guard_gestione_veste`): l'operatore di un'azienda non gestisce
le vesti di un'altra (`E_SCOPE_EMITTENTE`). Il perché e il percorso
completo sono nella guida [Risorse umane e accessi](/guide/risorse-umane-e-accessi#la-revoca).

---

### Una veste nasce spenta, e si scrive dai verbi

`attivo` ha `DEFAULT false`: una veste inserita senza dire altro nasce spenta, e la accendono l'invito, la conferma
o un verbo che lo dichiara. La veste del cliente e del fornitore nasce dall'invito (`anagrafiche.fn_invita_veste`,
col permesso), che chiama la madre `anagrafiche.fn_crea_veste`, riservata al proprietario;
`script.fn_crea_utente_tecnico` fa nascere accesa la veste tecnica. Le scritture dello
stato passano dai verbi: l'accensione dal link dell'invito (`anagrafiche.fn_accetta_invito_veste`, dove il permesso è il token), la
revoca (`anagrafiche.fn_revoca_veste`), il nuovo invito (`anagrafiche.fn_emetti_invito_veste`), l'invito spedito
(`anagrafiche.fn_segna_invito_inviato`, col permesso del tipo di veste), la riattivazione di un utente tecnico.
L'applicazione le vesti le legge soltanto (lista `v_tabelle_sola_lettura_app` del loop dei grant). I test mettono
una veste nello stato del caso con `dbops.fn_pgtap_imposta_veste`, ne inseriscono una nuda con
`dbops.fn_pgtap_inserisci_veste` e la tolgono con `dbops.fn_pgtap_cancella_veste`: partono solo dove sono ammessi i dati di sviluppo.

---

### Le date: dal giorno operativo, aperte in fondo

`valido_dal` è obbligatoria e, se chi scrive non la passa, è il **giorno operativo**, la data di oggi nel fuso
dell'azienda (`script.fn_data_operativa`). `valido_al` è facoltativa: vuota vuol dire senza fine. La fine non viene
prima dell'inizio, e sulle date scatta anche il controllo comune delle finestre di validità.

---

### Accesa non vuol dire utilizzabile

Una veste è **utilizzabile** quando è accesa, oggi sta nelle sue date e il suo soggetto è attivo; la veste
dell'operatore umano pretende in più che il suo rapporto, la risorsa umana dello stesso ruolo, sia acceso e nelle
sue date. La regola ha una sede sola, `script.fn_veste_utilizzabile`.

La credenziale è accesa (`django.auth_user.is_active`) quando **almeno una** delle sue vesti è utilizzabile.
Spegnere una veste, o lasciarla scadere, spegne la credenziale solo se non le resta un'altra veste utilizzabile.
La allinea `anagrafiche.fn_sync_auth_user_is_active`, chiamata dai trigger della tabella e, per le date che
arrivano senza che nessuno scriva, da un passaggio periodico ogni ora: la sua scheda dice chi la chiama e che cosa
nessun trigger copre.

---

### ⭐ Persona o processo: il flag `tecnica`

`tecnica = true` dice che dietro la veste non c'è una persona ma un **processo automatico**. Il processo è un
operatore a tutti gli effetti (`OPERATORE`): attraversa le stesse regole di visibilità e lo stesso perimetro, e un
tipo di veste dedicato avrebbe voluto dire riscriverle una seconda volta.

Il flag non è libero: il guard di coerenza pretende, per l'operatore, un ruolo `PROC_AUTO` se la veste è tecnica e
un ruolo `RIS_UMANA` di una persona fisica pura se non lo è. Marcare tecnica la veste di una persona non passa. Il
default è `false`. Le identità tecniche le crea `script.fn_crea_utente_tecnico`, e il legame col processo sta in
`dbops.processi_identita`.

---

### Il tipo di veste deve essere coerente col ruolo

La veste dell'operatore sta su un ruolo `RIS_UMANA` (di una persona fisica pura) o `PROC_AUTO`; quella del cliente
su un ruolo cliente `CL`, con la sua azienda; quella del portale dei fornitori su un ruolo `FO`, senza azienda
(`E_VESTE_AZIENDA_INCOERENTE`). La veste del
sistema esterno non ha vincoli sul ruolo. Lo controlla, a ogni scrittura,
`anagrafiche.trgfn_identita_digitali_guard_coerenza`.

---

### Una credenziale è di una persona o di una macchina

Tutte le vesti di una credenziale, anche le spente, hanno la stessa natura: di macchina se sono del sistema
esterno o tecniche, di persona altrimenti. Lo impone `anagrafiche.trgfn_identita_digitali_guard_natura_credenziale`.
Su questa regola poggia la categoria di una credenziale (`script.fn_categoria_accesso`), cioè il tab dell'area
«Accessi» in cui sta.

---

### Lo stato della password non è della veste

Tentativi sbagliati, blocco e cambio di password obbligatorio sono della **credenziale**, perché la password è una
sola per tutte le porte: stanno in `config.credenziali`, non qui.

---

### L'amministratore è un profilo legato alla veste

Il passaggio oltre tutti i permessi non è una colonna della veste: è il **profilo** di tipo `SUPER_ADMIN`, legato a
una veste dell'operatore con una riga di `config.profili_accesso_bindings`. Il profilo non ha un id scritto da
nessuna parte: lo risolve `config.fn_profilo_super_admin_id`. Il legame lo scrive, alla creazione dell'operatore,
`anagrafiche.fn_crea_risorsa_umana` (che `fn_crea_operatore` chiama); dopo, lo mettono e lo tolgono
`config.fn_lega_profilo_identita` e `config.fn_slega_profilo_identita`. Chi è amministratore lo dice
`script.fn_is_super_admin`.

La veste dell'operatore nasce **spenta** e la accende l'attivazione dell'invito; i suoi legami coi profili, quello
`SUPER_ADMIN` compreso, nascono invece attivi, perché porta e profili non si legano sull'`attivo`. Una veste spenta
tiene i suoi legami, che servono al reinvito. Che il sistema non resti senza un amministratore lo presidia la
scheda di `trgfn_identita_digitali_guard_ultimo_super_admin`.

---

### Che cosa fanno i trigger della tabella

Oltre ai tre guard sul tipo, sulla natura e sull'ultimo amministratore, i trigger della tabella controllano le date,
impediscono di spegnere una veste che ha ancora un perimetro dei dati attivo in `config.identita_scope_bindings`,
allineano la credenziale dopo ogni scrittura che cambia la validità, e tengono audit, identificativo di transazione
e storico. L'elenco, con l'ordine, sta nella scheda.

---

### La chiave esterna verso Django

`auth_user_id` punta a `django.auth_user`, e una credenziale con delle vesti non si cancella (`ON DELETE RESTRICT`).
La chiave esterna nasce solo dove lo schema Django c'è già quando la migrazione gira: su un database ricostruito da
zero, dove Liquibase gira prima delle migrazioni Django, manca.

Anche `revocata_da_user_id`, l'autore della revoca, punta a `django.auth_user`, con `ON DELETE NO ACTION`: chi ha
revocato una veste non si cancella finché il segno c'è. Non si può svuotare la colonna al suo posto, perché il CHECK
della revoca vuole quando e chi insieme. Nasce con la stessa regola di `auth_user_id`: dove lo schema Django non
c'è ancora, manca.

---

### ⚠️ Che cosa oggi non copre

* **Il flag `tecnica` su una veste che non è dell'operatore.** Il guard di coerenza legge il flag solo per
  `OPERATORE`: una veste del cliente o del fornitore con `tecnica = true` passa, e fa della sua credenziale una
  credenziale di macchina.
* **Il profilo `SUPER_ADMIN` su un'identità tecnica.** Un processo non deve passare oltre tutti i permessi, ma nessun
  controllo impedisce di legare quel profilo a una veste con `tecnica = true`.

---

### Codici errore

* `E_RUOLO_APPLICATIVO_RITIRATO` — una veste di un tipo ritirato (`DISABILITATO`, `CLIENTE_PORTALE`,
  `SHOP_CUSTOMER`); il CHECK `chk_identita_digitali_ruolo_non_ritirato` lo ripete alla tabella.
* `E_VESTE_AZIENDA_INCOERENTE` — una veste `CLIENTE` senza azienda, o un altro tipo con un'azienda.
* `E_VESTE_AZIENDA_SENZA_CONTO` — a fine transazione il cliente non ha un conto con l'azienda della veste.
* `E_SOGGETTI_RUOLI`, `E_AUTH_USER_SOGGETTO_CON_PIVA`, `E_AUTH_USER_SOGGETTO_SENZA_CF`,
  `E_RUOLO_APPLICATIVO_NON_GESTITO` — il tipo di veste incoerente col ruolo (la scheda del guard di coerenza).
* `E_CREDENZIALE_PERSONA_E_SISTEMA` — una credenziale che mescolerebbe persona e macchina.
* `E_VESTE_REVOCATA` — una veste accesa sulla quaterna di una veste revocata.
* `E_VESTE_REVOCA_SOLO_DAL_VERBO` — il segno della revoca scritto o tolto fuori dai verbi, o una veste revocata
  cancellata o spostata.

---

### Test

* `db/pgtap/anagrafiche/test-identita-digitali-unique-multi-veste.sql` — gli indici unici sui casi costruiti: due
  referenti dello stesso cliente, una persona su due clienti e su due fornitori, la stessa terna rifiutata, la spenta
  che non conta, l'operatore uno per credenziale e uno per persona. Ogni caso dice quale indice rifiuta.
* `db/pgtap/config/test-profilo-personale-solo-operatore-v1.sql` — il profilo personale solo sulla veste
  `OPERATORE`, nei due versi: il legame nuovo e la veste che cambia tipo.
* `db/pgtap/anagrafiche/test-veste-operatore-spenta-v1.sql` — la veste dell'operatore si spegne con `attivo = false`
  e tiene il tipo, `DISABILITATO` rifiutato.
* `db/pgtap/anagrafiche/test-identita-tecnica.sql` — il flag `tecnica`, il suo default e i presidi dei processi.
* `db/pgtap/anagrafiche/test-area-accessi-v1.sql` — la natura della credenziale e la categoria.
* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` — il segno della revoca, il guard, i due verbi col loro permesso,
  lo stato `REVOCATA`.
* `db/pgtap/anagrafiche/test-veste-accensione-invito-fixture-v1.sql` — la veste che nasce spenta, l'accensione senza
  utente in sessione, l'invito spedito col suo permesso, la fixture dei test, lo stato `REVOCATA` nell'aggregato di
  `anagrafiche.vw_accessi_altri`.
* `db/pgtap/anagrafiche/test-vesti-postura-app-v1.sql` — la postura dell'applicazione: legge soltanto.
* `db/pgtap/config/test-token-verbi-v1.sql` — l'invito e il suo link, dai verbi.

---

### Note di migrazione

* 2026-04-20 — modello a più vesti: una credenziale può avere più vesti accese, una per tipo. Prende il posto del
  ponte `risorse_umane_auth_user`, che legava la sola risorsa umana alla credenziale e che dal 2026-09-12 non esiste
  più, nemmeno come vista. Il privilegio di amministratore, che era una colonna del ponte, diventa un profilo.
* 2026-09-04 — nasce il flag `tecnica`.
* 2026-09-25 — tentativi sbagliati, blocco e cambio password escono dalla veste e vanno in `config.credenziali`;
  la veste dell'operatore nasce spenta.
* 2026-10-02 — `DISABILITATO` non è più un tipo di veste; nasce la regola «persona o macchina».
* 2026-11-28 — sui portali una veste accesa per credenziale, soggetto e tipo: più referenti per un cliente o un
  fornitore, più soggetti per un referente. L'operatore resta uno per credenziale e uno per persona, e un profilo
  personale sta solo sulla sua veste.
* 2026-12-04 — la veste del cliente è per azienda: `CLIENTE` prende il posto di `CLIENTE_PORTALE` e `SHOP_CUSTOMER`,
  la veste porta l'azienda, l'unicità e la revoca sono per quaterna, e le vesti del cliente stanno sotto la RLS
  dell'azienda.

---

{% include-markdown "signature-core.md" %}
