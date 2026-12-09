## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_cf_libero`

> **Ultimo aggiornamento**: 9 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — dove il codice deve essere libero
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_controllo](/dbzero/script/funzioni/fn_codice_fiscale_controllo) — il carattere di controllo, la sede unica dell'algoritmo
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto coi dati della persona, che il codice deve superare
> * [script.fn_valida_codice_fiscale](/dbzero/script/funzioni/fn_valida_codice_fiscale) — il validatore di forma
> * [dbops.fn_pgtap_piva_libera](/dbzero/dbops/funzioni/fn_pgtap_piva_libera) — la gemella per la partita IVA
> * [dbops.fn_pgtap_crea_operatore_umano](/dbzero/dbops/funzioni/fn_pgtap_crea_operatore_umano) — la fixture che la usa per la persona fisica
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — perché gli identificativi non si scrivono a mano

---

### 🎯 Scopo Principale

Restituisce un **codice fiscale valido e non ancora usato** in `anagrafiche.soggetti`, pronto
per una fixture.

---

### ⭐ Valido e libero, per due ragioni diverse

*Valido* perché i guard di dominio verificano la forma del codice fiscale e rifiuterebbero
una stringa inventata. *Libero* perché l'identificativo fiscale di un soggetto è unico, e i
soggetti lasciati da altre corse non si possono cancellare: un codice scritto a mano nel test
sbatterebbe sull'unicità alla seconda corsa, con un errore che non c'entra con ciò che il
test verifica.

⚠️ È anche il motivo per cui non si scrivono codici fiscali a mano nei test: due file che
usassero la stessa costante si romperebbero a vicenda, e solo quando girano insieme.

---

### ⭐ Il codice si compone con le funzioni di dominio

La fixture non reimplementa l'algoritmo del codice fiscale. Il codice è **coerente** coi dati
che il test scrive sul soggetto, perché il database li confronta
(`script.fn_check_codice_fiscale_coerente`): i primi quindici caratteri li compongono le stesse
funzioni che il confronto usa (`script.fn_codice_fiscale_cognome`, `_nome`, `_data`, `_luogo`),
il sedicesimo lo dice `script.fn_codice_fiscale_controllo`, la sede unica del carattere di
controllo. Se una regola cambia, la fixture la segue senza modifiche.

Per trovare un codice **libero** varia ciò che il test non ha fissato:

* **senza data di nascita**, la data, dal 1950-01-01 in avanti: un corpo per giorno;
* **con la data**, l'omocodia: le sette cifre del corpo si scrivono anche come lettere, 128
  combinazioni, tutte coerenti coi dati, come per due persone reali con gli stessi dati.

Il luogo è quello del comune passato, altrimenti `H501`. Il controllo è uno solo per corpo:
se il codice è occupato si passa al corpo seguente.

⚠️ Non è un generatore di codici fiscali reali: serve solo a superare validatore, coerenza e
unicità in un test.

---

### ⚠️ Libero adesso, non libero per sempre

La fixture vede anche le righe non ancora confermate della transazione, ma un codice diventa
occupato solo quando il soggetto che lo usa è scritto. Due chiamate prima di quella scrittura,
per esempio nella stessa istruzione, rispondono lo **stesso** codice. Chi ne vuole due li
chiede uno alla volta, scrivendo il soggetto in mezzo. A differenza della gemella per la
partita IVA, qui non c'è una variante che salta i primi codici liberi.

---

### Codici errore

Nessun codice registrato: se non trova un codice libero la fixture solleva un'eccezione
senza codice.

---

### Test

Nessun pgTAP dedicato: la esercitano i test che costruiscono persone fisiche, a partire da
quelli che usano [fn_pgtap_crea_operatore_umano](/dbzero/dbops/funzioni/fn_pgtap_crea_operatore_umano).

---

### Note di migrazione

* 2026-08-18 — nasce con la bonifica della baseline pgTAP di vendite (`brief-db-bonifica-baseline-pgtap-vendite`).
* 2026-11-28 — il corpo varia su due lettere: i 26 codici di prima erano esauriti dai soggetti residui e dai SUPER_ADMIN di fixture.
* 2026-12-09 — il carattere di controllo si calcola con `script.fn_codice_fiscale_controllo` invece di provare le 26 lettere col validatore (`20261208-68`).

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
