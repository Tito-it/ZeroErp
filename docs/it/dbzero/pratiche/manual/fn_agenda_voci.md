## 📘 Documentazione Concettuale – Funzione `pratiche.fn_agenda_voci`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica, la sua scadenza e il suo reparto
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — gli step
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — l'albero dei reparti
>
> Approfondimento viste e funzioni:
>
> * [pratiche.fn_agenda_contesto](/dbzero/pratiche/funzioni/fn_agenda_contesto) — chi guarda, e le soglie
> * [pratiche.fn_agenda_conteggi](/dbzero/pratiche/funzioni/fn_agenda_conteggi) — quante voci per fascia
> * [pratiche.vw_richieste_amministratore](/dbzero/pratiche/views/vw_richieste_amministratore) — le richieste
> * [pratiche.vw_stati_pratica_vivi](/dbzero/pratiche/views/vw_stati_pratica_vivi) — le pratiche ancora vive
> * [pratiche.vw_stati_flusso_aperti](/dbzero/pratiche/views/vw_stati_flusso_aperti) — gli step ancora aperti
> * [pratiche.fn_coda_lavoro_operatore](/dbzero/pratiche/funzioni/fn_coda_lavoro_operatore) — la coda, che risponde a un'altra domanda
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Le cose da fare di chi è collegato, ordinate per data, ognuna con la sua fascia. La coda di lavoro dice «che cosa mi tocca e che
cosa posso prendere»; l'agenda dice «che cosa scade, e quando».

---

### Le voci

| Tipo | Che cos'è | Chi la vede |
| --- | --- | --- |
| `ATTIVITA` | uno step aperto | chi l'ha in carico, o il suo reparto |
| `PRATICA` | una pratica viva **senza step aperti** | chi l'ha in carico, o il suo reparto |
| `RICHIESTA_DA_CHIUDERE` | una richiesta all'amministratore senza risposta | il `SUPER_ADMIN`, per ogni azienda |
| `RICHIESTA_INVIATA` | una propria richiesta che aspetta | chi ha chiesto |
| `RISPOSTA_DA_LEGGERE` | la risposta non ancora letta | chi ha chiesto |

⭐ **Una cosa compare una volta sola.** Una richiesta non è mai anche un'attività o una pratica di chi l'ha in carico, e un amministratore che
ha mandato una richiesta la vede solo fra quelle da chiudere, finché la sua pratica è viva.

⭐ **Uno step in errore è lavoro da fare**: si può far ripartire, quindi resta in agenda.

---

### Le fasce

* **Le scadenze**: `SCADUTA`, `OGGI`, `PRESTO`, `PROSSIMA`, `OLTRE`, `SENZA_DATA`.
* **Fuori dalle scadenze**: `RISPOSTA` (un evento, in testa), `IN_ATTESA` (la richiesta tocca a un altro) e `SOSPESA` (è fermo lo
  step o la sua pratica).

La scadenza è quella dello step o, se manca, della pratica.

---

### La vista del reparto

Comprende il reparto di chi guarda e tutti i suoi sotto-reparti, mai il reparto padre né quelli accanto. Entra il lavoro
instradato a uno di questi reparti, anche se nessuno l'ha preso, e quello assegnato a una loro persona. Uno step che non dice il
reparto prende quello della pratica.

* Le pratiche riservate e le richieste all'amministratore non ci sono, nemmeno per un `SUPER_ADMIN`.
* Chi non ha un reparto la vede vuota.
* ⚠️ È uno strumento di controllo, **non una riservatezza**: chi legge le pratiche dell'azienda legge già gli step dei colleghi.
  Non dà nemmeno diritti in più: prendere in carico e assegnare restano alle loro regole.

---

### Che cosa sapere per usarla

* L'azienda la decide la sessione. Le richieste da chiudere fanno eccezione, e arrivano da tutte.
* Chi non può leggere le pratiche riceve solo le sue richieste.
* L'elenco è già in ordine e non ha un tetto: lo mette chi legge, conservando l'ordine.
* Per una richiesta la colonna `richiesta` porta la riga intera di `pratiche.vw_richieste_amministratore`; descrizione, priorità
  e soggetto restano vuoti.

---

### Test

* `pratiche/test-agenda-operatore-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con l'agenda dell'operatore (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
