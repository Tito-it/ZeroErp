## 📘 Documentazione Concettuale – Tabella `anagrafiche.soggetti_immagini`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — di chi è l'immagine
> * [config.soggetti_immagini_formati](/dbzero/config/tabelle/soggetti_immagini_formati) — i formati ammessi
> * [documenti.template_asset](/dbzero/documenti/tabelle/template_asset) — il logo delle stampe, che è un'altra cosa
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_imposta_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_imposta_immagine_soggetto) — mette o sostituisce l'immagine
> * [anagrafiche.fn_togli_immagine_soggetto](/dbzero/anagrafiche/funzioni/fn_togli_immagine_soggetto) — la toglie
> * [anagrafiche.fn_check_immagine_soggetto_modificabile](/dbzero/anagrafiche/funzioni/fn_check_immagine_soggetto_modificabile) — chi può farlo
> * [script.fn_get_identita_soggetti_perimetro](/dbzero/script/funzioni/fn_get_identita_soggetti_perimetro), [script.fn_scope_soggetto_perimetro](/dbzero/script/funzioni/fn_scope_soggetto_perimetro) — le immagini che vede un cliente
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «L'immagine del soggetto»

---

### 🎯 Scopo Principale

La tabella `anagrafiche.soggetti_immagini` porta l'immagine di un soggetto, al più una: il logo di un'azienda, la foto di una persona.

L'azienda emittente e l'operatore sono soggetti con un ruolo, quindi una sede sola serve tutti, clienti e fornitori
compresi. La riga descrive il file; il file sta nello storage, e il database non lo tocca.

---

### Il logo delle stampe non sta qui

Il logo che finisce su un documento è una risorsa dei modelli, in `documenti.template_asset`: lì un file non cambia
e non si cancella, perché ci si regge la ristampa fedele. Un'immagine a video si deve poter sostituire e togliere. Le
due regole sono opposte, e per questo le sedi sono due: cambiare il logo a video non cambia quello delle stampe.

---

### ⛔ Non ha storico

Quando l'immagine si sostituisce, il file di prima si cancella. Una versione di storico porterebbe la chiave di un
file che non c'è più, e la foto che una persona ha tolto lascerebbe una traccia. Chi ha messo l'immagine di oggi, e
quando, lo dicono le colonne di audit.

---

### È una parte del soggetto

Come i contatti e gli indirizzi, l'immagine non ferma lo spegnimento del soggetto e si cambia anche a soggetto
spento. Il soggetto della riga non cambia: un'immagine sbagliata si toglie e si ricarica.

Un soggetto che ha un'immagine **non si cancella**: prima si toglie l'immagine, dal verbo, che rende la chiave del file.
Una cancellazione a cascata lascerebbe il file nello storage senza una riga che lo nomina.

---

### L'impronta fa da versione

`sha256` cambia quando cambia l'immagine: chi la mostra sa da lì se deve ricaricarla. Non è unica, perché due soggetti
possono avere lo stesso logo. `storage_key` invece è di una riga sola: togliere l'immagine di un soggetto non deve
cancellare il file di un altro.

---

### Chi la vede

* L'**operatore** vede ogni immagine, come vede ogni soggetto: il soggetto è comune a tutte le aziende.
* Il **cliente** vede la propria e il logo dell'azienda da cui entra. Mai quella di un operatore o di un altro cliente.
* Ogni altra veste, e una sessione senza veste, non ne vede nessuna.

L'applicazione legge soltanto: a scrivere sono i due verbi.

---

### Codici errore

* `E_COLONNA_NON_MODIFICABILE` — si prova a cambiare il soggetto della riga.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` — la forma, chi scrive, chi vede, il soggetto spento.

---

{% include-markdown "signature-core.md" %}
