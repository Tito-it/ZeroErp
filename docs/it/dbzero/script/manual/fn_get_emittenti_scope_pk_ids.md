## 📘 Documentazione Concettuale – Funzione `script.fn_get_emittenti_scope_pk_ids`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — le aziende assegnate all'operatore
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende, la cui chiave è ciò che la funzione restituisce
>
> Approfondimento funzioni:
>
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto della riga col perimetro, nelle policy
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la domanda su un'azienda sola, che chiede il perimetro a questa
> * [script.fn_get_emittenti_scope_sr_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_sr_ids) — lo stesso perimetro tradotto in soggetto_ruolo
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda di una riga che non la porta in chiave
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — il caso «tutte le aziende»
> * [script.fn_has_identita_attiva](/dbzero/script/funzioni/fn_has_identita_attiva) — la veste operatore utilizzabile
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'assegnazione delle aziende e l'azienda di lavoro
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il perimetro emittente nel quadro dei permessi
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Restituisce le aziende (chiavi di `anagrafiche.emittenti_fiscali`) che un utente vede: è la sede unica delle regole del perimetro emittente dell'operatore, per le policy, i verbi, i guard e il backend.

Il risultato ha tre stati:

| Valore | Significato |
| --- | --- |
| `NULL` | tutte le aziende (il super admin senza azienda di lavoro) |
| insieme vuoto | nessuna azienda |
| un elenco | solo quelle aziende |

---

### Le regole, in quest'ordine

1. **Super admin**: il perimetro di diritto è «tutte». È l'unico attore che lavora su più aziende.
2. **Nessuna veste operatore utilizzabile** (spenta, fuori dalle sue date, soggetto disattivato, o nessun utente):
   nessuna azienda. È la risposta più stretta, e la funzione esce subito.
3. **Operatore**: le aziende delle sue righe in `config.user_emittenti_fiscali`. Un operatore **senza righe** non vede
   niente: la riga mancante è un difetto di configurazione, non un permesso.
4. **L'azienda di lavoro della sessione** (`app.current_emittente_id`), se c'è, restringe chiunque, super admin
   compreso: il perimetro diventa quell'azienda sola se il perimetro di diritto la contiene, altrimenti nessuna.

Il super admin si chiede prima della veste: l'esito è lo stesso (un super admin ha per forza una veste operatore
utilizzabile), ma la veste si verifica una volta sola.

Le aziende disattivate non si filtrano qui: un'azienda con operatori assegnati non si può disattivare, e a un'azienda
disattivata non si assegna un operatore.

---

### ⭐ Una sede sola, chiamata una volta per istruzione

Le regole sono scritte solo qui. Le leggono:

* **le policy** delle tabelle con l'azienda, che la chiamano in una sottoquery che non dipende dalla riga (PostgreSQL
  la valuta una volta per istruzione) e passano il risultato a `fn_scope_ef_perimetro`, oppure ai compositori che la
  usano (le note, la coda dei lavori, le email);
* **la domanda su un'azienda sola**, `fn_check_user_emittente_scope`, che chiede l'insieme a questa funzione e lo
  interroga con lo stesso confronto delle policy;
* **la traduzione in soggetto_ruolo**, `fn_get_emittenti_scope_sr_ids`;
* **il backend**, per le liste che filtrano a mano.

È `SECURITY DEFINER` con il percorso di ricerca bloccato: legge vesti e assegnazioni senza dipendere dalla RLS di chi
chiama. Ha un costo dichiarato alto perché legge tabelle ed è nominata dalle policy.

---

### Quale perimetro per quale colonna

Lo stesso perimetro si applica a righe che portano l'azienda in due modi:

| La riga porta | Come la policy la confronta |
| --- | --- |
| la chiave dell'azienda (`emittente_fiscale_id`, per esempio gli ordini, i preventivi, le copie dello storico) | questa funzione, con la colonna della riga |
| il soggetto_ruolo dell'azienda (`emittente_soggetto_ruolo_id`: fatture, commesse, listini) | questa funzione, con l'azienda ricavata dal risolutore `fn_resolve_emittente_fiscale_id` |
| il soggetto_ruolo, nella famiglia del conto di fatturazione (conti, clienti, identità, iscrizioni, istanze, consumi, rivenditori) | la gemella `fn_get_emittenti_scope_sr_ids`, col soggetto_ruolo dell'azienda del conto |

Le due forme per il soggetto_ruolo danno la stessa risposta. Un documento nuovo segue la seconda riga.

---

### Test

* `db/pgtap/script/test-fn-get-emittenti-scope-pk-ids-and-parity.sql` — le regole, e la parità con la domanda su
  un'azienda sola e con la gemella in soggetto_ruolo.
* `db/pgtap/script/test-scope-emittenti-fail-closed-v1.sql` — l'operatore senza righe e senza veste non vede niente.
* `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` — l'azienda di lavoro restringe anche il super
  admin.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — nelle policy il perimetro sta in una
  sottoquery calcolata una volta per istruzione.

---

### Note di migrazione

* 2026-05-02 — diventa la sede dei controlli, e la gemella in soggetto_ruolo la chiama invece di ripeterli
  (`refactor-emittente-id-canonico`).
* 2026-08-04 — l'azienda di lavoro si interseca in un punto solo, anche per il super admin.
* 2026-08-18 — l'operatore senza righe non vede più tutte le aziende.
* 2026-10-18 — diventa la sede delle regole anche per la domanda su un'azienda sola, che prima le scriveva una
  seconda volta; le policy la chiamano una volta per istruzione (`brief-db-plancache-funzioni-con-query-incorporate`).

---

{% include-markdown "signature-core.md" %}
