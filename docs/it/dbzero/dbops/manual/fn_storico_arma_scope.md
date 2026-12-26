## 📘 Documentazione Concettuale – Funzione `dbops.fn_storico_arma_scope`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.storico_scope_policy](/dbzero/dbops/tabelle/storico_scope_policy) — la mappa che decide se la shadow si arma
> * [dbops.audit_log](/dbzero/dbops/tabelle/audit_log) — dove finiscono le azioni fatte e i salti
>
> Approfondimento funzioni:
>
> * [dbops.fn_storico_arma_scope_tutte](/dbzero/dbops/funzioni/fn_storico_arma_scope_tutte) — la applica a ogni madre col trigger di storico
> * [dbops.fn_ensure_storico_table](/dbzero/dbops/funzioni/fn_ensure_storico_table) — la chiama sulla shadow appena creata
> * [dbops.fn_storico_backfill_scope](/dbzero/dbops/funzioni/fn_storico_backfill_scope) — attribuisce le versioni già scritte, e completa il `NOT NULL` lasciato aperto qui
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il predicato della policy di lettura
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — il trigger che scrive le due colonne
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — la sezione «Di chi è una versione»

---

### 🎯 Scopo Principale

Porta la shadow `storico.<tabella>` di una madre alla sua forma, facendo solo ciò che manca: le
colonne di origine e di scope con il loro indice, le due colonne dell'autore della versione, la sola
lettura per l'applicazione e, se la mappa dice che la madre è protetta, la row level security con la
sua policy di lettura.

È la **sede unica** di quella forma: la usano sia il generatore, sulla shadow che nasce, sia la
convergenza, sulle shadow che ci sono già.

---

### Che cosa aggiunge

1. **`origine_schema`**, lo schema della madre da cui viene una versione. Il nome della shadow è il
   nome nudo della madre e due madri omonime scrivono nella stessa shadow: senza lo schema due
   documenti con lo stesso `id` si chiuderebbero a vicenda. Su una shadow vuota la colonna nasce
   `NOT NULL`; su una con versioni già scritte resta nullable finché il backfill non le attribuisce.
2. **`scope_emittente_fiscale_id`**, con indice: l'emittente della riga al momento della fotografia.
   Vuoto vuol dire madre non protetta, o versione precedente non attribuibile.
3. **La sola lettura per `zeroerp_app`**: la revoca di inserimento, aggiornamento e cancellazione.
   La shadow la scrive solo il trigger dello storico, che gira come il proprietario; uno snapshot
   non si cancella, e la retention è del proprietario. I privilegi di default darebbero la scrittura
   a ogni shadow nuova; qui, dove la shadow converge, si toglie.
4. **L'autore della versione**: `user_insert` col default
   [script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione)
   (l'operatore, come nella madre) e `ruolo_sessione` col default `session_user` (la porta del
   database). `ruolo_sessione` nasce **senza** default e lo riceve subito dopo: aggiunta col default
   in un colpo solo, la colonna scriverebbe il nome di chi migra su tutte le versioni già scritte,
   che invece restano vuote. Il default di `user_insert` si riconosce dalla dipendenza dalla
   funzione, non dal testo, che cambia con il percorso di ricerca di chi legge.
5. **Se la madre è protetta** (riga di mappa con modo diverso da `NESSUNO`): la row level security
   accesa e una policy di lettura per la veste operatore sull'emittente congelato. La policy legge
   la veste e l'utente dalle loro sedi, come quelle delle madri.
6. **Via le policy di scrittura** `rls_sto_<tabella>_trg_ins` e `rls_sto_<tabella>_trg_upd`, dove ci
   sono ancora.

7. **Il commento delle quattro colonne** (origine, scope, `user_insert`, `ruolo_sessione`), il cui
   testo sta qui e solo qui. Si riporta a quel testo ogni volta che manca o è diverso, anche su una
   shadow già armata: un testo corretto arriva a tutte le shadow alla prossima convergenza, senza un
   changeSet che lo ricopi shadow per shadow.

---

### ⭐ Perché non ci sono policy di scrittura

La shadow la scrive il **trigger**, che gira come il **proprietario** (`SECURITY DEFINER`). Il
proprietario non passa dalla row level security, perché nessuna shadow ha `FORCE ROW LEVEL
SECURITY`, e l'applicazione non ha privilegi di scrittura: una policy di scrittura non servirebbe a
nessuno. Lasciata lì, riaprirebbe la shadow a chi ricevesse di nuovo la scrittura per sbaglio. La RLS
della shadow protegge la **lettura**; la scrittura la governano i privilegi, e li ha solo il
proprietario.

⚠️ Per lo stesso motivo una shadow non prende `FORCE ROW LEVEL SECURITY`: senza policy di scrittura
fermerebbe il trigger.

La policy di lettura calcola il perimetro dell'operatore una volta per istruzione e lo confronta,
riga per riga, con l'emittente congelato.

---

### ⛔ La lettura non si disarma

È una rete che converge, non una migrazione:

* non registra niente su una shadow già allineata (commenti compresi);
* **la RLS e la policy di lettura non si tolgono mai**: una shadow condivisa fra una madre protetta
  e una `NESSUNO` resta armata, e una riga di mappa che torna a `NESSUNO` non spegne la RLS. Ciò che
  toglie sono i privilegi di scrittura dell'applicazione e le policy di scrittura;
* una policy si crea **se manca il nome**: una policy che esiste già con un'espressione diversa non
  si riscrive. Cambiare la forma di una policy già armata vuole un changeSet che la riscriva.

---

### ⚠️ Lavora solo chi ha i privilegi del proprietario della shadow

`ALTER TABLE`, `CREATE POLICY`, `DROP POLICY` e `REVOKE` li fa il proprietario della tabella. La funzione procede
solo se l'utente corrente **ha i privilegi** del proprietario della shadow: è il proprietario, un
suo membro che ne eredita i privilegi (`INHERIT`), o un superuser. Il controllo è sui privilegi,
non sul nome del ruolo: chi ne porta il nome senza averne i privilegi non basta, e chi li ha senza
portarne il nome sì. Altrimenti scrive un `WARN` nell'audit, non fa niente e restituisce il salto. Non ferma il migrate. Le shadow di un altro proprietario le allinea
`scripts/sql/provision_storico_scope.sql`, da superuser, che ne riassegna anche la proprietà.

Dal momento in cui il generatore cede ogni shadow nuova al proprietario della madre, e i job girano
come il proprietario, il caso resta per un database in cui qualcuno abbia creato shadow da
amministratore.

---

### Che cosa restituisce

Un oggetto con la madre, la shadow, l'esito e le azioni fatte (o, in simulazione, quelle che farebbe).
Gli esiti sono quattro: `ALLINEATA` (ha fatto qualcosa), `GIA_ALLINEATA`, `SKIP_OWNER` (shadow di un
proprietario di cui l'utente corrente non ha i privilegi), `NO_SHADOW` (la madre non ha ancora una shadow: non è un errore). In simulazione
non scrive niente, nemmeno il `WARN` del salto.

---

### Test

* `db/pgtap/storico/test-storico-scope-congelato-v1.sql` — ogni shadow di una madre col trigger ha
  le due colonne dello scope; ogni shadow di una madre protetta ha la RLS e la policy di lettura, e
  nessuna shadow è armata se tutte le sue madri sono `NESSUNO`; la policy di lettura è quella del
  perimetro per istruzione; nessuna shadow ha policy di scrittura; una shadow di prova nasce armata e
  il trigger la scrive come proprietario; l'applicazione non scrive nessuna shadow.
* `db/pgtap/storico/test-storico-scritto-dal-proprietario-v1.sql` — la postura dell'applicazione su
  tutto `storico`, le due colonne dell'autore su ogni shadow, nessun `FORCE`.
* `db/pgtap/dbops/test-comment-al-presente-v1.sql` (test 6) — il commento delle due colonne, su
  ogni shadow, non porta brief, marcatori di revisione, id di changeSet o hash.

---

### Note di migrazione

* 2026-09-11 — nasce con lo scope congelato (`brief-db-rls-storico-scope-congelato`, §4b).
* 2026-10-18 — la policy di lettura passa a `script.fn_scope_ef_perimetro`, con il perimetro
  calcolato una volta per istruzione invece che per riga (D-3b-2); le policy già armate le ha
  riscritte un changeSet a parte, perché la funzione non le tocca.
* 2026-11-08 — il proprietario si riconosce dai privilegi (appartenenza con `INHERIT`, o superuser),
  non più dal nome del ruolo.
* 2026-11-09 — il commento delle due colonne si descrive al presente e converge anche sulle shadow
  già armate; prima si scriveva solo quando la colonna nasceva.
* 2026-12-24 — la policy di lettura chiede la veste a `script.fn_ruolo_applicativo_di_sessione`
  (`20261224-31`); le policy già armate le riscrive un changeSet a parte (`20261224-42`).

---

{% include-markdown "signature-core.md" %}
