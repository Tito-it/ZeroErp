## 📘 Documentazione Concettuale – Tabella `config.email_outbox`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro: una riga per ogni tentativo d'invio della bozza
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati della bozza
> * [config.email_template](/dbzero/config/tabelle/email_template) — il testo da cui la bozza nasce
> * [config.email_account](/dbzero/config/tabelle/email_account) — l'account da cui parte
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la controparte di cui la mail parla
>
> Approfondimento funzioni:
>
> * [script.fn_scope_email_ambito](/dbzero/script/funzioni/fn_scope_email_ambito) — chi vede una mail
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — la regola d'ambito, per leggere e per scrivere
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — il modello della posta, i permessi, la mail di un documento

---

### 🎯 Scopo Principale

La tabella `config.email_outbox` contiene le **bozze** delle mail che un operatore prepara, corregge e conferma prima
dell'invio. È il passaggio fra il testo proposto dal template e la mail che parte.

---

### La bozza si scrive solo dai verbi

Nessuno inserisce o aggiorna una bozza a mano: ogni operazione ha la sua funzione, e ognuna controlla per prima cosa
il permesso `invia_email` di chi la chiama.

| Operazione | Funzione |
| --- | --- |
| nasce una bozza | `config.fn_email_bozza_crea`; per un documento stampato `config.fn_email_bozza_da_documento`, che la compone |
| si corregge | `config.fn_email_bozza_modifica`: destinatario, copia, oggetto, corpo |
| si allega e si toglie | `config.fn_email_bozza_allega_file`, `config.fn_email_bozza_allega_documento`, `config.fn_email_bozza_togli_allegato` |
| si conferma | `config.fn_email_bozza_conferma` |
| si annulla | `config.fn_email_bozza_annulla` |
| si chiude con l'esito | `config.fn_email_chiudi_esito`, che scrive il registro e porta la bozza al suo stato |

L'autore della bozza (`creato_da_user_id`) è chi la crea: lo scrive il verbo, non è un campo che si passa.

---

### ⭐ Lo stato parla di consegna, non di redazione

```text
DRAFT      la bozza si può modificare
  → READY      confermata: è nato un tentativo sul registro
      → SENT       il tentativo è riuscito
      → SIMULATA   l'invio non è stato tentato, di proposito (sviluppo)
      → DRAFT      il tentativo è fallito senza più riprove: l'operatore corregge e riconferma
DRAFT → CANCELLED  annullata
```

La colonna retrocede a `DRAFT` quando la consegna fallisce: descrive la consegna, non la scrittura del testo. Per
questo ha `SIMULATA`, gemella del valore omonimo del registro: una mail mostrata a video non è stata consegnata, e
`SENT` direbbe il contrario.

`email_log_id` punta all'**ultimo tentativo**: si scrive alla conferma, e resta anche quando la bozza torna `DRAFT`.
Finché un tentativo può ancora essere riprovato dal processo d'invio, la bozza resta `READY`.

---

### Il destinatario può mancare, finché è una bozza

Una bozza nasce anche senza destinatario: l'operatore lo scrive prima di confermare. In `READY`, `SENT` e `SIMULATA`
il destinatario c'è sempre, e la conferma di una bozza che non lo ha è rifiutata.

---

### La controparte: di chi parla la mail

`soggetto_ruolo_id` è il cliente o il fornitore di cui la mail parla, e serve allo storico della controparte. Non è il
destinatario: i destinatari sono liberi. Per la mail di un documento la controparte è quella del documento e la scrive
il verbo. Alla conferma passa sul registro.

Una mail ha una sola controparte e una sola azienda: gli allegati che citano un documento stampato devono essere di
quell'azienda e di quella controparte, e il database rifiuta anche il cambio di azienda o di controparte sulla bozza
che li renderebbe incoerenti.

---

### Chi vede e chi scrive una bozza

Ogni bozza ha un `ambito`:

* `SISTEMA`: solo il super admin. Non ha un'azienda;
* `REPARTO`: chi sta nel reparto della bozza, e il super admin. Vuole il reparto;
* `OPERATORE`: chi l'ha creata, e il super admin. Vuole l'autore;
* `AZIENDA`: chiunque lavori dentro l'azienda della bozza. È la mail che l'azienda manda da sola: la prepara il
  solo processo delle mail del negozio, non ha reparto, e porta in `rispondi_a` l'indirizzo dell'azienda a cui il
  cliente risponde. `rispondi_a` c'è su ogni bozza `AZIENDA` e solo su quelle
  (`chk_email_outbox_azienda_rispondi_a`), e non è mai vuoto. Non cambia ambito.

Fra `REPARTO` e `OPERATORE` si può cambiare finché è una bozza, con `config.fn_email_bozza_modifica`, e lo può fare
**solo l'autore**: passarla a personale la toglie dagli occhi dei colleghi. Il reparto e l'account di posta seguono
l'ambito, con la regola di `config.fn_email_ambito_bozza`; chi non ha un reparto resta `OPERATORE`. Una bozza di
sistema non cambia ambito.

Le bozze `REPARTO`, `OPERATORE` e `AZIENDA` sono di un'azienda, e si vedono e si scrivono solo **dentro quell'azienda**: il
perimetro di chi guarda deve essere di una sola azienda, ed essere quella. Chi ne ha più di una, o tutte come il
super admin, deve sceglierne una; senza, non vede posta d'azienda, nemmeno la propria.

Chi ha il permesso `consulta_email_tutte` **legge** anche le bozze di reparto e personali dei colleghi, dentro
l'azienda scelta. Non le scrive: le scritture seguono la sola regola d'ambito.

Nessun processo automatico apre le bozze.

---

### Una bozza si elimina solo se non ha lasciato traccia

Si elimina solo una bozza in `DRAFT` che non ha mai avuto un tentativo. Una bozza con un tentativo sul registro, anche
tornata `DRAFT`, non si elimina: si annulla. Spedita, simulata, in partenza o annullata resta al suo posto.

---

### Codici errore

* `E_EMAIL_BOZZA_NOT_FOUND` — la bozza non esiste, o chi chiama non la vede: la stessa risposta nei due casi.
* `E_EMAIL_NON_BOZZA` — la mail non è più in `DRAFT`.
* `E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` — cambia l'ambito chi non ha scritto la bozza.
* `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` — si chiede un ambito diverso dai due, o si cambia una bozza di sistema.
* `E_EMAIL_BOZZA_SENZA_DESTINATARIO` — si conferma una bozza senza destinatario.
* `E_EMAIL_ACCOUNT_NON_CONFIGURATO` — alla conferma non c'è un account acceso da cui spedire.
* `E_DELETE_EMAIL_CON_TENTATIVI` — si elimina una bozza che ha già un tentativo sul registro.
* `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE` — il cambio di azienda o di controparte
  lascerebbe un documento allegato che non è più della mail.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — i verbi: il permesso in ognuno, la nascita, la modifica, gli
  allegati e i loro limiti, la conferma, l'annullamento.
* `db/pgtap/config/test-email-bozza-ambito-v1.sql` — l'ambito che cambia: chi lo può fare, che cosa lo segue.
* `db/pgtap/config/test-email-esito-v1.sql` — la bozza chiusa dall'esito, e riportata a `DRAFT` sul fallimento.
* `db/pgtap/config/test-email-colonne-forma-v1.sql` — il destinatario facoltativo in bozza, la controparte.
* `db/pgtap/config/test-email-guard-solo-bozza.sql` — che cosa si può fare fuori dalla bozza.
* `db/pgtap/rls/test-rls-email-ambito-reparto-operatore.sql` — l'ambito, l'azienda scelta, la lettura allargata.

---

### Note di migrazione

* 2026-09-06 — l'ambito diventa una regola del database, con l'azienda come seconda dimensione.
* 2026-09-11 — nasce `SIMULATA`: prima una mail solo mostrata a video risultava `SENT`.
* 2026-12-20 — con la mail del documento stampato: la controparte, il destinatario facoltativo in bozza, i verbi come
  unica strada di scrittura, la posta dentro un'azienda scelta anche per il super admin, la lettura allargata.
* 2026-12-21 — l'autore può cambiare l'ambito della sua bozza.

---

{% include-markdown "signature-core.md" %}
