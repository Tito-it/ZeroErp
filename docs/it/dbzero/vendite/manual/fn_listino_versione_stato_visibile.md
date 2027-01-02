## 📘 Documentazione Concettuale – Funzione `vendite.fn_listino_versione_stato_visibile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — le versioni di cui dice lo stato
> * [config.stati_doc_listino_versioni](/dbzero/config/tabelle/stati_doc_listino_versioni) — lo stato scritto: in bozza o attivata
>
> Approfondimento funzioni:
>
> * [script.fn_validita_finita](/dbzero/script/funzioni/fn_validita_finita) — quando una fine è passata
> * [vendite.fn_listino_versione_ferma](/dbzero/vendite/funzioni/fn_listino_versione_ferma) — quando non cambia più niente
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — in che stato è una versione

---

### 🎯 Scopo Principale

Dice in che stato è una versione di listino **come lo vede l'operatore**: in bozza, futura, in vigore o finita.

---

### I quattro stati

| Ordine | Stato | Quando |
| --- | --- | --- |
| 1 | `IN_BOZZA` | lo stato scritto è quello iniziale, qualunque siano le date |
| 2 | `FUTURA` | attivata, comincia dopo oggi |
| 3 | `IN_VIGORE` | attivata, e oggi sta nel suo periodo |
| 4 | `FINITA` | attivata, e la fine è prima di oggi |

«Oggi» è il giorno operativo dell'azienda. L'ultimo giorno è compreso: una versione che finisce oggi è ancora in vigore.

---

### ⭐ Uno stato scritto e tre che vengono dalle date

Il database scrive solo «in bozza» o «attivata». Il resto cambia da sé col passare dei giorni: se fosse scritto, qualcuno dovrebbe
aggiornarlo ogni notte, e fino ad allora direbbe il falso.

La funzione riceve i valori della riga (stato, inizio, fine), non l'id. Così serve anche a dire in che stato una versione **resterebbe** con
una fine diversa, prima di salvarla.

---

### A che cosa servono le tre risposte

Il **codice** guida l'applicazione e la traduzione a video; l'**ordine** ordina una lista nel senso della vita di una versione; la
**descrizione** compone la frase di un messaggio del database.

L'interruttore `attivo` non si guarda: una bozza spenta non si attiva, e fuori dalla bozza l'interruttore non si tocca. Una versione spenta è
quindi sempre in bozza.

---

### ⚠️ Che cosa oggi non copre

* Le descrizioni sono parole italiane scritte nella funzione, non nel vocabolario dei messaggi: chi lavora in un'altra lingua le trova in
  italiano dentro l'errore del guard della versione (LI-8).

---

### Test

* `db/pgtap/vendite/test-listino-versione-finita-dalle-date-v1.sql` — i quattro stati coi loro bordi, la bozza con la fine passata, l'ultimo
  giorno.
* `db/pgtap/vendite/test-srf-una-riga-rows-v1.sql` — esce sempre una riga sola.

---

### Note di migrazione

* 2026-12-16 — nasce quando «chiusa» smette di essere uno stato scritto: che una versione sia finita lo dicono le date.

---

{% include-markdown "signature-core.md" %}
