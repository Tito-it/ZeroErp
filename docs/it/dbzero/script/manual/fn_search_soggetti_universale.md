## 📘 Documentazione Concettuale – Funzione `script.fn_search_soggetti_universale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la riga del risultato: un soggetto in un ruolo
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i campi su cui si cerca e si ordina
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — la tabella del codice dell'entità e quella dell'esistenza, per ruolo
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — da dove vengono utility ed emittenti della riga
>
> Approfondimento funzioni:
>
> * [script.fn_predicato_soggetto_ruolo_visibile](/dbzero/script/funzioni/fn_predicato_soggetto_ruolo_visibile) — la regola unica di chi si vede, la stessa del dettaglio
> * [script.fn_get_search_detail](/dbzero/script/funzioni/fn_get_search_detail) — il secondo livello: il dettaglio di un risultato
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'emittente di ciascun billing account del cliente
> * [ui.fn_lista_colonne_ricerca_full](/dbzero/ui/funzioni/fn_lista_colonne_ricerca_full) — da dove il chiamante prende i campi su cui cercare
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto non ha un emittente: il legame passa dal billing account

---

### 🎯 Scopo Principale

Il primo livello della ricerca universale: dato un termine e un tipo di ruolo, restituisce una pagina di soggetti in quel ruolo che chi chiede vede, col totale delle corrispondenze.

Il secondo livello, il dettaglio di un risultato, è `script.fn_get_search_detail`. Le chiamano il backend
della ricerca e quello delle vendite, per scegliere un soggetto.

---

### Si cerca sui campi che il catalogo della lista accende

Il termine è obbligatorio e si cerca come sottostringa, senza distinguere maiuscole e minuscole. È un
letterale (`script.fn_like_letterale`): `%` e `_` digitati sono caratteri, non jolly. Non c'è
una lunghezza minima: la soglia sta nel catalogo della lista `anagrafiche.ricerca_soggetti`, come per ogni
lista, e la giudica il chiamante.

I campi su cui cercare li passa il chiamante, che li legge dal catalogo della stessa lista: conta
l'interruttore della ricerca, e una colonna che per l'utente è bloccata non si cerca, così non la si può
sondare. La funzione ammette tre campi:

* il **codice**: il codice del soggetto e anche il codice dell'entità del ruolo (il billing account per il
  cliente, il codice del fornitore…), letto dalla tabella e dalla colonna che `config.tipi_ruoli` indica
  per il ruolo; un ruolo senza tabella cerca solo il codice del soggetto;
* la **ragione sociale completa**;
* l'**identificativo fiscale** (codice fiscale o partita IVA).

Nessun campo indicato vuol dire tutti e tre; un elenco vuoto non trova niente; un campo fuori elenco è un
errore del chiamante.

---

### Chi si vede: la regola unica, la stessa del dettaglio

Il filtro di riga è il predicato di `script.fn_predicato_soggetto_ruolo_visibile`, la stessa regola con
cui il dettaglio decide se un soggetto c'è: lista e dettaglio non possono dissentire.

* Se il ruolo ha nel catalogo una tabella d'esistenza (il cliente, il fornitore, il vettore, la banca), il
  soggetto in quel ruolo si mostra quando ha almeno una riga di quella tabella che chi guarda vede. Il
  perimetro lo fa la sicurezza di riga di quella tabella, dove c'è: per i clienti, quella di
  `anagrafiche.clienti`, che risale all'emittente dal billing account.
* Se non ce l'ha, il soggetto in quel ruolo si mostra se esiste.

Lo stato dell'entità non conta: un cliente chiuso o un fornitore disattivato si trovano. Un soggetto con
il ruolo ma senza nessuna riga d'esistenza non compare a nessuno, nemmeno al super admin.

La funzione gira coi diritti di chi chiama, così la sicurezza di riga vale con la sua identità.

---

### Il totale è vero, e gli aggregati si calcolano per la pagina

Conteggio, ordine e pagina si fanno sulle colonne semplici del soggetto, su tutte le corrispondenze: il
totale è quello vero e le pagine sono contigue, senza soggetti ripetuti o saltati, perché a parità di
valore decide il soggetto-ruolo. Una pagina ha al più 200 righe.

Si ordina per ragione sociale completa (se non si dice altro), codice o identificativo fiscale, in
direzione crescente o decrescente; ogni altra direzione vale crescente. Le colonne aggregate non sono
ordinabili: ordinarle vorrebbe calcolarle su tutte le corrispondenze.

---

### ⭐ L'emittente nella riga è un elenco, filtrato dal perimetro

Per i clienti la riga porta le utility e gli emittenti presso cui il soggetto è cliente, ciascuno come
elenco in una colonna sola. La colonna degli emittenti esiste per distinguere due clienti omonimi di due
aziende diverse, che altrimenti sarebbero due righe identiche.

È un elenco e non una riga per emittente perché la riga è un soggetto, e un soggetto non ha un emittente:
il legame passa dai suoi billing account, e un soggetto può averne sotto più emittenti. Moltiplicare le
righe romperebbe anche il totale, che conta soggetti. Per lo stesso motivo, a video la colonna non può
chiamarsi «Emittente»: mostra una relazione, non un attributo.

L'elenco passa dalla sicurezza di riga dei clienti: chi ha nel perimetro la sola azienda A, davanti a un
soggetto cliente di A e di B, legge «A» e non «A, B». Il super admin li legge tutti. Per i ruoli che non
sono clienti le due colonne sono vuote.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il tipo di ruolo manca o non è positivo, il termine manca o è fatto di soli
  spazi, o la colonna d'ordine non è fra quelle ammesse.
* `E_TIPO_RUOLO_NON_TROVATO`, `E_TIPO_RUOLO_NON_RICERCABILE` — il tipo di ruolo non esiste o non è
  ricercabile (dalla regola unica, che valida il ruolo prima del termine).
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — un campo di ricerca fuori elenco o vuoto.

---

### Test

* `test-search-soggetti-universale.sql` — i rifiuti del ruolo e del termine, zero righe per un termine che
  non c'è, il totale coerente con le righe;
* `test-search-universale-campi-ricerca-v1.sql` — i campi accesi, il codice dell'entità, l'elenco vuoto, i
  campi non ammessi, un termine di un carattere che trova;
* `test-search-universale-pagina-v1.sql` — il totale vero, l'ordine nelle due direzioni, le pagine
  contigue, gli aggregati della pagina, le utility non ordinabili;
* `test-search-regola-unica-visibile-v1.sql` — lista e dettaglio vedono gli stessi soggetti, compreso il
  fornitore senza la sua riga, il fornitore disattivato e il cliente chiuso;
* `test-search-scope-interno-v1.sql` — un cliente il cui billing account passa a un altro emittente sparisce
  dalla lista e dal dettaglio;
* `test-ba-emittente-risoluzione-v1.sql` — la colonna dell'emittente è dichiarata e interrogabile;
* `test-search-termine-letterale-v1.sql` — col soggetto costruito, `_` e `%` nel termine sono caratteri.

---

### Note di migrazione

* 2026-08-18 — nasce la colonna dell'emittente, aggregata per soggetto; la funzione smette di essere
  parallelizzabile.
* 2026-10-08 — il perimetro dei clienti passa alla sicurezza di riga di `anagrafiche.clienti`: prima la
  funzione risolveva da sé lo scope degli emittenti, con un parametro che poteva solo restringere.
* 2026-10-10 — chi si vede lo decide la regola unica condivisa col dettaglio, che legge il catalogo dei
  ruoli invece di nominare il cliente; conteggio, ordine e pagina si fanno prima degli aggregati, e cade il
  tetto di 10.000 corrispondenze, oltre il quale totale e pagine non dicevano il vero; le utility non sono
  più ordinabili.
* 2026-10-31 — i campi su cui cercare li dice il catalogo della lista.
* 2026-11-01 — cade la lunghezza minima di tre caratteri scritta nel corpo: la soglia è quella del catalogo
  della lista.
* 2026-12-20 — il termine diventa un letterale: prima `%` e `_` facevano da jolly.

---

{% include-markdown "signature-core.md" %}
