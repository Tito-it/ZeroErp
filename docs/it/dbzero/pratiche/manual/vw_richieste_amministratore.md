## 📘 Documentazione Concettuale – Vista `pratiche.vw_richieste_amministratore`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.richieste_amministratore](/dbzero/pratiche/tabelle/richieste_amministratore) — l'oggetto e la modifica voluta
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — lo step, con esito e risposta
>
> Approfondimento funzioni:
>
> * [pratiche.fn_richieste_amministratore_di_tutte_le_aziende](/dbzero/pratiche/funzioni/fn_richieste_amministratore_di_tutte_le_aziende) — le richieste di ogni azienda
> * [pratiche.fn_invia_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_invia_richiesta_amministratore) — invia la richiesta
> * [pratiche.fn_chiudi_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_chiudi_richiesta_amministratore) — la chiude con una risposta
> * [pratiche.fn_ritira_richiesta_amministratore](/dbzero/pratiche/funzioni/fn_ritira_richiesta_amministratore) — la ritira
> * [pratiche.fn_segna_letta_risposta_amministratore](/dbzero/pratiche/funzioni/fn_segna_letta_risposta_amministratore) — segna letta la risposta
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Una riga per richiesta all'amministratore, pronta da mostrare: oggetto, rifiuto, modifica voluta e nota, azienda, richiedente,
scadenza, stato, esito e risposta.

---

### Che cosa vede chi la legge

| Chi | Righe |
| --- | --- |
| Un operatore | le richieste che ha aperto lui |
| Il `SUPER_ADMIN` con un'azienda scelta | quelle di quell'azienda |
| Il `SUPER_ADMIN` senza un'azienda scelta | tutte |

Con un'azienda scelta, quelle delle altre le rende `pratiche.fn_richieste_amministratore_di_tutte_le_aziende`.

⚠️ «Le mie richieste» si chiede filtrando sul richiedente: a un `SUPER_ADMIN` la vista mostra anche quelle degli altri.

---

### Le tre risposte già pronte

* `aperta`: la pratica è aperta, quindi si può chiudere con una risposta. Una richiesta sospesa non lo è, ma aspetta ancora.
* `ritirabile`: aperta e non ancora in lavorazione, quindi chi ha chiesto può ritirarla.
* `risposta_da_leggere`: l'amministratore ha risposto e chi ha chiesto non l'ha segnata come letta. Una richiesta ritirata non
  ha una risposta.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`
* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
