## 📘 Documentazione Concettuale – Funzione `script.fn_get_uo_id_for_user`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste OPERATORE dell'utente
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto di lavoro, che porta l'unità organizzativa
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola della veste utilizzabile, con cui questa funzione giudica la veste
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — il perimetro delle mail, che riceve l'unità da qui
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti e il rapporto di lavoro dell'operatore

---

### 🎯 Scopo Principale

Dato un utente, restituisce l'unità organizzativa del suo rapporto di lavoro come operatore, oppure nulla se non ne ha una.

È la sede della domanda «a quale reparto appartiene l'operatore?»: la usano il perimetro delle mail in uscita e del loro registro, nelle policy e nella lettura dell'ambito.

---

### Dalla veste OPERATORE al rapporto di lavoro

La funzione parte dall'identità OPERATORE dell'utente, passa al rapporto di lavoro dello stesso soggetto-ruolo e ne restituisce l'unità organizzativa. Gli altri tipi di veste non hanno un rapporto di lavoro, e per loro la risposta è nulla.

La veste conta solo se è utilizzabile, con la stessa regola che usano il super admin, l'identità attiva e i profili applicabili ([fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile)): accesa e nelle sue date, col soggetto attivo. Il rapporto deve essere acceso e in corso alla data operativa: un rapporto chiuso non porta un'unità, anche per una veste tecnica, che la regola della veste esonera dal rapporto. Per soggetto-ruolo c'è un solo rapporto, e per utente una sola veste OPERATORE accesa: la risposta è una sola.

---

### Nessuna unità non è un errore

La risposta è nulla, senza errori, in tutti i casi in cui l'unità non c'è: utente inesistente, nessuna veste OPERATORE utilizzabile, rapporto spento o fuori dalle sue date, rapporto senza unità. È voluto: chi la usa lavora in lettura, dove un operatore senza reparto è uno stato legittimo, e il perimetro che la riceve tratta il nulla come «nessun reparto».

---

### Quanto costa

Nelle policy delle mail la funzione sta in una sottoquery non correlata: si calcola una volta per istruzione, non per riga. La misura sta nel presidio dei costi delle funzioni delle policy (`db/pgtap/script/test-policy-funzioni-cost-v1.sql`).

---

### Test

`db/pgtap/script/test-fn-get-uo-id-for-user.sql` — con utenti costruiti: la sola veste cliente e il rapporto senza unità non ne danno nessuna, l'operatore ha la sua anche quando è pure cliente; la veste scaduta e il rapporto chiuso non la danno più.

---

### Note di migrazione

* 2026-04-19 — nasce per raccogliere in una sede le ricerche dell'unità dell'operatore corrente sparse nei resolver.
* 2026-12-20 — la veste si giudica con `script.fn_veste_utilizzabile` e il rapporto con le sue date: prima bastavano i due flag accesi, e una veste scaduta o un rapporto chiuso davano ancora l'unità al perimetro delle mail.

---

{% include-markdown "signature-core.md" %}
