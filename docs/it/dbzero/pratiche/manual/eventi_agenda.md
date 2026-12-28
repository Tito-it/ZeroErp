## 📘 Documentazione Concettuale – Tabella `pratiche.eventi_agenda`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — l'albero dei reparti
>
> Approfondimento funzioni:
>
> * [pratiche.fn_salva_evento_agenda](/dbzero/pratiche/funzioni/fn_salva_evento_agenda) — crea un evento, o lo riscrive
> * [pratiche.fn_salta_data_evento_agenda](/dbzero/pratiche/funzioni/fn_salta_data_evento_agenda) — toglie una data da una serie
> * [pratiche.fn_elimina_evento_agenda](/dbzero/pratiche/funzioni/fn_elimina_evento_agenda) — elimina l'evento, con tutta la serie
> * [pratiche.fn_agenda_eventi](/dbzero/pratiche/funzioni/fn_agenda_eventi) — gli eventi di un periodo
> * [pratiche.fn_evento_occorrenze](/dbzero/pratiche/funzioni/fn_evento_occorrenze) — in quali giorni cade una serie
> * [script.fn_scope_evento_agenda](/dbzero/script/funzioni/fn_scope_evento_agenda) — chi legge un evento
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Gli eventi descrittivi dell'agenda di un operatore: una riunione, un promemoria, un'assenza. Non sono lavoro da fare: non hanno una
scadenza né uno stato, e un evento passato non è «scaduto».

---

### Quando

Un evento ha un **orario** (`inizio`, `fine`, `fuso`) oppure dura **giornate intere** (`giorno_dal`, `giorno_al`, compresi). Mai tutte
e due le cose.

⭐ **Una riga per evento, anche se si ripete.** Le occorrenze non sono scritte: si calcolano quando si legge. Il nome del fuso serve a
questo: una riunione alle 9 resta alle 9 anche dopo il cambio dell'ora.

La ripetizione è in quattro colonne: `ripeti_ogni` quante `ripeti_unita` (giorni, settimane, mesi, anni), in quali `ripeti_giorni` se
sono settimane, fino a `ripeti_fino_al` o senza fine. `date_saltate` elenca le occorrenze tolte.

⛔ **Chi si ripete dura meno dell'intervallo con cui si ripete.** Il conto è sul calendario, dalla prima occorrenza: ogni tre mesi un evento può
durare tutto il trimestre, ogni giorno una giornata intera. Senza limite, una serie con l'anno di fine sbagliato si sovrapporrebbe a sé
stessa sempre di più. Lo ferma `chk_eventi_agenda_ricorrenza_durata`.

---

### Chi lo legge

* `PERSONALE`: solo chi l'ha creato. ⛔ Nessun altro, **nemmeno il `SUPER_ADMIN`**.
* `REPARTO`: anche chi sta nel reparto dell'evento o in un suo sotto-reparto, nella stessa azienda. Il reparto **sopra** no.

Il reparto è quello del proprietario **quando ha condiviso**. Se poi cambia reparto, l'evento resta a chi lo leggeva.

---

### L'azienda e il collegamento

L'evento è dell'azienda di lavoro di chi lo crea (`emittente_soggetto_ruolo_id`, il ruolo dell'emittente). Può non averne una solo se è `PERSONALE` e senza collegamento: è il caso del
`SUPER_ADMIN` che non ha scelto un'azienda.

Si può collegare a un conto cliente **oppure** a una pratica, della stessa azienda. Il collegamento non dà diritti: chi legge l'evento
ma non la pratica sa solo che c'è. Se la pratica si cancella, il collegamento si svuota e l'evento resta.

---

### Chi lo scrive

Solo i tre verbi, e solo per chi l'ha creato. L'applicazione ha la sola lettura.

Un evento non impedisce di spegnere il suo reparto o la sua azienda: le due chiavi sono fra le eccezioni dei blocchi automatici.

La tabella **non ha storico**: sarebbe un secondo posto in cui proteggere delle note private.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).
* 2026-12-28 — `20261228-10`: il limite di durata di chi si ripete.

---

{% include-markdown "signature-core.md" %}
