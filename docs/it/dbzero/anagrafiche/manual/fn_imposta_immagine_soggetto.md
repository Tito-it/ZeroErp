## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_imposta_immagine_soggetto`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — la riga che il verbo scrive
> * [config.soggetti_immagini_formati](/dbzero/config/tabelle/soggetti_immagini_formati) — i formati ammessi
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_immagine_soggetto_modificabile](/dbzero/anagrafiche/funzioni/fn_check_immagine_soggetto_modificabile) — chi può
> * [anagrafiche.fn_togli_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_togli_immagine_soggetto) — il verbo che toglie l'immagine

---

### 🎯 Scopo Principale

`anagrafiche.fn_imposta_immagine_soggetto` mette l'immagine di un soggetto, o sostituisce quella che c'è, e rende la chiave dello storage di prima.

---

### Il file di prima lo cancella chi chiama

Il database non tocca lo storage. Chi carica scrive il file nuovo, chiama il verbo, e **dopo il commit** cancella il file
la cui chiave il verbo ha reso; se il verbo rifiuta, cancella il file appena scritto. Una chiave vuota in risposta vuol dire
che il soggetto non aveva un'immagine.

⛔ Il file nuovo ha sempre una chiave nuova. La stessa chiave di prima è rifiutata: chi chiama cancellerebbe il file che ha
appena scritto.

---

### Due caricamenti insieme si mettono in fila

Il verbo prende la riga del soggetto prima di leggere l'immagine. Il secondo di due caricamenti contemporanei trova quindi
la chiave scritta dal primo e la rende: senza la fila, uno dei due file resterebbe nello storage senza una riga.

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_MODIFICA_RISERVATA_AMMINISTRATORE` — il primo motivo della check, col soggetto come bersaglio.
* `E_SOGGETTO_IMMAGINE_FORMATO_NON_AMMESSO` — il formato non è nella lista; la frase dice il file e il formato.
* `E_SOGGETTO_NOT_FOUND` — il soggetto non esiste.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — manca un argomento, o la chiave è quella dell'immagine da sostituire.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (7-22, 32, 33).

---

{% include-markdown "signature-core.md" %}
