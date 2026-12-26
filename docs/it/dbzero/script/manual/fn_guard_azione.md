## 📘 Documentazione Concettuale – Funzione `script.fn_guard_azione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — il catalogo delle azioni: un'azione che non c'è è un chiamante rotto
>
> Approfondimento funzioni:
>
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — la regola che applica, la stessa che usa il backend
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — da dove il verbo prende l'utente che passa al guard
> * [dbops.fn_pgtap_concedi_azione](/dbzero/dbops/funzioni/fn_pgtap_concedi_azione) — come un test concede l'azione all'operatore della fixture
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il modello dei guard nella prima riga del verbo

---

### 🎯 Scopo Principale

Il guard con cui il database applica un'azione di processo: si chiama nella prima riga di un verbo di scrittura, e se chi agisce non ha l'azione il verbo si ferma prima di toccare qualunque cosa.

Lo usano i verbi che **sono** un'azione di processo: le registrazioni di magazzino, le scritture contabili e i ripensamenti dei pagamenti, i passaggi di stato dei documenti di vendita, la pubblicazione dei modelli di documento. Il guard comune dei passaggi di stato, `script.fn_guard_passaggio`, lo chiama a sua volta quando il passaggio dichiara un'azione.

---

### ⭐ Una regola, due punti in cui si applica

Il guard non contiene la regola: chiede a `script.fn_check_azione_processo`, la stessa funzione che il backend chiama per decidere se mostrare un'azione e se accettarla. Dentro quella funzione ci sono tutti i passi della catena: il contesto (solo la veste OPERATORE), l'identità attiva, il super admin, l'eccezione del singolo utente, i profili e il **tetto d'area**.

Backend e database quindi non possono rispondere in modo diverso: fanno la stessa domanda alla stessa funzione. Cambia solo chi si ferma quando la risposta è no.

---

### Il guard controlla anche il livello d'area

Col tetto d'area un'azione vale solo se l'operatore arriva, sull'area dell'azione, al livello minimo che l'azione dichiara. Un operatore che ha l'azione dal profilo ma è bloccato sull'area si vede quindi rifiutare il verbo. Il super admin precede il tetto: per lui l'azione vale sempre.

---

### Che cosa risponde

| Situazione | Esito |
| --- | --- |
| L'utente ha l'azione | niente: il verbo prosegue |
| L'utente non ha l'azione, o la sua area non arriva al minimo | `E_PERMESSO_NEGATO`, lo stesso codice del backend |
| Nessun utente in sessione | `E_PERMESSO_NEGATO`, con il segno «senza utente» nel contesto: chi non dichiara chi è non scrive |
| L'azione non esiste nel catalogo | `E_CONFIG_MANCANTE`, anche per il super admin |

⚠️ **Perché l'azione inesistente ha un errore suo.** Con un nome sbagliato la regola risponderebbe «no» a tutti, per sempre: il verbo direbbe a ogni operatore «non hai i permessi», e si cercherebbe nei profili un difetto che sta nel codice. Il guard controlla l'esistenza prima di chiedere la regola, e così il verbo si ferma con l'errore giusto anche per il super admin.

⚠️ **Si controlla che l'azione esista, non che sia attiva**: la regola del backend non guarda se l'azione è attiva, e il guard non deve rispondere diversamente.

---

### L'utente arriva come parametro

Il verbo legge l'utente dalla sessione con `script.fn_utente_di_sessione`, la stessa lettura delle policy, e lo passa al guard. Se il verbo gira come proprietario, la sessione resta quella dell'operatore: le GUC non cambiano col proprietario della funzione.

---

### ⛔ Che cosa non fa

* **Non controlla il perimetro** (quale azienda): resta alle policy o, dentro un verbo che gira come proprietario, al predicato della policy chiamato dal verbo.
* **Non controlla il livello sull'oggetto**: per le scritture semplici su un oggetto il verbo usa `script.fn_guard_livello`.
* **Non protegge da un backend manomesso**: l'utente in sessione lo dichiara il backend. Protegge da un backend che sbaglia.

---

### Codici errore

* `E_CONFIG_MANCANTE` — il verbo nomina un'azione che il catalogo non ha.
* `E_PERMESSO_NEGATO` — l'azione non è concessa a chi agisce, o non c'è un utente in sessione.

---

### Test

* `db/pgtap/script/test-fn-guard-azione-v1.sql` — le risposte del guard: concessa, negata, senza utente, azione fuori catalogo, stesso operatore in una veste che non è OPERATORE.
* `db/pgtap/script/test-permessi-tetto-area-v1.sql` — il tetto d'area che ferma un'azione concessa dal profilo.
* `db/pgtap/magazzino/test-verbi-permesso-v1.sql` — i verbi di magazzino che lo chiamano nella prima riga.

---

### Note di migrazione

* 2026-09-24 — nasce col primo cantiere del modello «una scrittura = un verbo», sui verbi di magazzino.
* 2026-10-04 — la regola che chiama riceve il tetto d'area: da allora il guard controlla anche il livello dell'area dell'azione.

---

{% include-markdown "signature-core.md" %}
