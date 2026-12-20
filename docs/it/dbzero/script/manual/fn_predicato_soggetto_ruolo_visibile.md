## 📘 Documentazione Concettuale – Funzione `script.fn_predicato_soggetto_ruolo_visibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il catalogo che dice se un ruolo si cerca e quale tabella lo fa esistere
>
> Approfondimento funzioni:
>
> * [script.fn_search_soggetti_universale](/dbzero/script/funzioni/fn_search_soggetti_universale) — la lista della ricerca, che la usa
> * [script.fn_get_search_detail](/dbzero/script/funzioni/fn_get_search_detail) — il dettaglio della ricerca, che la usa
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — i ruoli di un soggetto e le loro tabelle

---

### 🎯 Scopo Principale

Decide chi si vede nella ricerca universale per un tipo di ruolo, e lo scrive una volta sola per la lista e per il dettaglio, che così non possono dare due risposte diverse sullo stesso soggetto.

Fa due cose:

1. **controlla il tipo ruolo**: deve esistere ed essere ricercabile
   (`config.tipi_ruoli.ricerca_visibile`). Altrimenti solleva l'errore, per la lista
   e per il dettaglio allo stesso modo;
2. **rende la condizione** che un soggetto-ruolo deve soddisfare per comparire, da
   inserire nella query di chi la chiama.

---

### La regola

Un soggetto-ruolo si mostra se:

* il suo ruolo ha una tabella in `config.tipi_ruoli.entita_esistenza` → ha **almeno
  una riga di quella tabella** che chi guarda vede;
* il suo ruolo non ce l'ha → esiste.

La tabella del ruolo è un dato del catalogo; per esempio:

| Ruolo | Tabella | Esempio di chi non si vede |
| --- | --- | --- |
| Cliente | `anagrafiche.clienti` | un soggetto col ruolo cliente ma nessun cliente, o con clienti tutti di un altro emittente |
| Fornitore | `anagrafiche.fornitori` | un soggetto col ruolo fornitore senza la sua scheda fornitore |
| Vettore | `anagrafiche.vettori` | un soggetto col ruolo vettore senza la sua scheda vettore |
| Banca | `anagrafiche.bank_branches` | un soggetto col ruolo banca senza filiale |
| Payment service provider | `anagrafiche.psp` | un soggetto col ruolo PSP senza la sua scheda |
| Reseller, distributore, venditore | — | nessuno: basta il ruolo |

**Chi guarda** conta per davvero: il perimetro lo fa la RLS della tabella. Per i
clienti è quella dell'emittente, quindi un operatore che lavora per l'azienda A non
vede i clienti dell'azienda B, né nella lista né nel dettaglio. La regola non ripete
il perimetro: si limita a chiedere «ne resta almeno uno?».

**Cosa non conta**, per decisione:

* **lo stato dell'entità**: un cliente chiuso o un fornitore disattivato si
  ritrovano. Il rapporto è finito, ma può avere fatture da incassare, resi,
  contestazioni;
* **`soggetti.attivo`**: il modello non ammette un soggetto-ruolo con il soggetto
  disattivato (un soggetto che ha ruoli non si disattiva, e a un soggetto disattivato
  non si dà un ruolo), quindi la regola non lo chiede.

---

### Perché rende una condizione e non un sì/no

La tabella dell'entità è un dato del catalogo, quindi va letta a runtime. Una funzione
che rispondesse sì o no per ogni soggetto-ruolo farebbe questa lettura **per ogni
riga** della lista, mentre il ruolo è uno solo per tutta la ricerca. Così invece la
regola si risolve **una volta**, e la condizione entra nella query della lista e in
quella del dettaglio.

Il chiamante passa il nome con cui, nella sua query, chiama la tabella
`anagrafiche.soggetti_ruoli` (di solito `sr`). Il nome deve essere un identificatore
semplice; la funzione lo controlla e lo quota.

---

### Codici errore

| Quando | Codice |
| --- | --- |
| tipo ruolo mancante o non positivo | `E_PARAMETRO_INVALIDO` |
| tipo ruolo che non esiste | `E_TIPO_RUOLO_NON_TROVATO` |
| tipo ruolo che esiste ma non si cerca (`ricerca_visibile = false`) | `E_TIPO_RUOLO_NON_RICERCABILE` |

Il menu della ricerca offre solo i ruoli ricercabili. Gli ultimi due errori arrivano
quindi da una richiesta costruita a mano: per la ricerca universale quel ruolo
«non c'è», e il backend risponde 404.

---

### Test

* `db/pgtap/script/test-search-soggetti-universale.sql` — la regola nella lista e nel dettaglio della ricerca.

---

### Note di migrazione

* 2026-10-08 — le due funzioni della ricerca smettono di filtrare i clienti a mano, con una copia della regola della
  RLS; la regola passa in `script.fn_check_soggetto_ruolo_visibile`, che nominava il ruolo cliente per nome: un
  cliente senza clienti spariva, un fornitore senza scheda compariva.
* 2026-10-10 — nasce questa funzione, che legge la tabella del ruolo dal catalogo, e quella di prima si ritira; la
  ricercabilità del ruolo, prima controllata solo dal backend, diventa una regola del database
  (`brief-db-codici-non-trovato-email-e-permessi`).

---

{% include-markdown "signature-core.md" %}
