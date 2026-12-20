## 📘 Documentazione Concettuale – Funzione `script.fn_get_uo_id_for_user`

> **Ultimo aggiornamento**: 20 dicembre 2026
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
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola della veste utilizzabile, che questa funzione non usa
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

---

### Nessuna unità non è un errore

La risposta è nulla, senza errori, in tutti i casi in cui l'unità non c'è: utente inesistente, nessuna veste OPERATORE accesa, rapporto spento, rapporto senza unità. È voluto: chi la usa lavora in lettura, dove un operatore senza reparto è uno stato legittimo, e il perimetro che la riceve tratta il nulla come «nessun reparto».

---

### ⚠️ Che cosa oggi non copre

* **La veste e il rapporto si giudicano col solo flag acceso.** La funzione non usa [fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile), la regola che usano il super admin, l'identità attiva e i profili applicabili: non guarda le date di inizio e di fine della veste e del rapporto, né il soggetto attivo. Una veste o un rapporto scaduti ma ancora accesi danno ancora l'unità, e quell'unità entra nel perimetro delle mail.
* **Più rapporti accesi per lo stesso soggetto-ruolo.** La funzione prende quello iniziato per ultimo. Il modello delle risorse umane ammette un solo rapporto per soggetto-ruolo, e la scelta difende da un caso che il modello esclude.

---

### Test

`db/pgtap/script/test-fn-get-uo-id-for-user.sql`.

---

### Note di migrazione

* 2026-04-19 — nasce per raccogliere in una sede le ricerche dell'unità dell'operatore corrente sparse nei resolver.

---

{% include-markdown "signature-core.md" %}
