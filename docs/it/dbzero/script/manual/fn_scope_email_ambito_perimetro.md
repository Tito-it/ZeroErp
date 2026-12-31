## 📘 Documentazione Concettuale – Funzione `script.fn_scope_email_ambito_perimetro`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — le mail da spedire, con la loro policy
> * [config.email_log](/dbzero/config/tabelle/email_log) — le mail spedite, con la loro policy
>
> Approfondimento funzioni:
>
> * [script.fn_scope_email_ambito](/dbzero/script/funzioni/fn_scope_email_ambito) — la domanda su una mail sola, che la compone
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto dell'azienda col perimetro
> * [script.fn_scope_identita_processo](/dbzero/script/funzioni/fn_scope_identita_processo) — «chi guarda è il processo che spedisce?»
> * [script.fn_scope_coda_lavori_perimetro](/dbzero/script/funzioni/fn_scope_coda_lavori_perimetro) — la stessa forma, per la coda dei lavori
>
> Guide:
>
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

La regola dell'ambito delle email: chi guarda può vedere e scrivere una mail con questo ambito, questa azienda, questo
reparto e questo autore? Ne è la sede unica, usata dalle policy delle bozze e del registro delle mail spedite.

| Ambito | Chi la vede |
| --- | --- |
| `SISTEMA` | il super admin, o l'identità del processo |
| `REPARTO` | il super admin o chi sta nello stesso reparto, **dentro l'azienda scelta**; oppure il processo, con l'azienda nel suo perimetro |
| `OPERATORE` | il super admin o chi l'ha creata, **dentro l'azienda scelta**; oppure il processo, con l'azienda nel suo perimetro |
| `AZIENDA` | chiunque lavori **dentro l'azienda scelta**, super admin compreso; oppure il processo, con l'azienda nel suo perimetro |
| altro | nessuno |

---

### ⭐ Dentro l'azienda scelta

Per le persone il perimetro deve essere di **una sola azienda**, ed essere quella della mail
(`script.fn_scope_email_azienda_scelta`). Chi ha in carico una sola azienda è già a posto. Chi ne ha più di una, o un
perimetro senza limiti come il super admin, deve sceglierne una: senza, non vede e non scrive posta d'azienda,
nemmeno la propria. Nessuno guarda insieme la posta di più aziende.

Il processo che spedisce resta fuori dall'obbligo: lavora per tutte le aziende che segue.

Le mail di sistema non hanno un'azienda, e il super admin le vede senza sceglierne una.

---

### Non è qui la lettura allargata

Chi ha il permesso `consulta_email_tutte` legge anche le mail di reparto e personali dei colleghi. Quella regola sta
in `script.fn_scope_email_consulta_perimetro`, e la usano le sole policy di lettura. Questa funzione decide anche le
scritture, e la lettura allargata non deve diventare il diritto di modificare la posta degli altri.

---

### Le risposte su chi guarda arrivano già calcolate

Le quattro cose che servono di chi guarda non dipendono dalla mail, e la funzione **non le calcola**: gliele passa la
policy, una volta per istruzione, in quattro sottoquery:

* se è super admin;
* il suo reparto;
* se è l'identità tecnica del processo che spedisce: nel registro delle mail spedite sì, perché chi spedisce deve
  poter rileggere; nelle bozze la policy passa «no», perché lì il processo non entra;
* il suo perimetro di aziende (`NULL` = senza limiti: il super admin che non ha scelto un'azienda).

Per ogni mail resta questa funzione: pura, senza letture, incorporata nel piano. `script.fn_scope_email_ambito` la
compone calcolando da sé le quattro risposte, per chi chiede di una mail sola.

---

### ⚠️ Due condizioni che restano strette

* Chi guarda senza reparto non vede le mail di reparto: il confronto col reparto mancante non è vero. È voluto.
* L'azienda vale anche per l'autore e per il processo: chi ha scritto una mail non la rivede se non sta lavorando
  dentro la sua azienda.

Un ambito fuori vocabolario, o una risposta mancante, vale «no»: il risultato non è mai `NULL`.

---

### Test

* `db/pgtap/script/test-fn-scope-email-ambito-perimetro-v1.sql` — ogni ramo, nei due versi.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — fra le funzioni economiche: non legge tabelle.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — chi guarda arriva in sottoquery,
  calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-21 — nasce come sede unica della regola dell'ambito, con le risposte su chi guarda calcolate dalla policy una
  volta per istruzione.
* 2026-12-20 — per le persone «l'azienda nel perimetro» diventa «dentro l'azienda scelta», super admin compreso.

---

{% include-markdown "signature-core.md" %}
