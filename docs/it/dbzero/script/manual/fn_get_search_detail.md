## 📘 Documentazione Concettuale – Funzione `script.fn_get_search_detail`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il catalogo dei ruoli: codice, ricercabilità, tabella dell'entità
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — le righe del ramo cliente, sotto le policy
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori) — le righe del ramo fornitore
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_dettaglio](/dbzero/anagrafiche/views/vw_indirizzi_dettaglio) — l'indirizzo dell'istanza del cliente
>
> Approfondimento funzioni:
>
> * [script.fn_search_soggetti_universale](/dbzero/script/funzioni/fn_search_soggetti_universale) — il primo livello, la lista
> * [script.fn_predicato_soggetto_ruolo_visibile](/dbzero/script/funzioni/fn_predicato_soggetto_ruolo_visibile) — la regola unica di chi si vede, con la lista
> * [script.fn_get_entita_ruolo_detail](/dbzero/script/funzioni/fn_get_entita_ruolo_detail) — i dati dell'entità per gli altri ruoli
> * [script.fn_trova_indirizzo](/dbzero/script/funzioni/fn_trova_indirizzo) — quale indirizzo del soggetto ruolo si mostra

---

### 🎯 Scopo Principale

È il secondo livello della ricerca universale dei soggetti: dato un soggetto e un tipo di ruolo, restituisce le righe
di quel soggetto per quel ruolo, quando l'utente espande una riga della lista.

Il primo livello, la lista, è `script.fn_search_soggetti_universale`. Il dettaglio si chiede solo all'espansione, così
la ricerca non paga i collegamenti pesanti per righe che nessuno apre.

---

### ⭐ Nessun valore vuol dire «non c'è»

La funzione non restituisce niente quando il soggetto, con quel ruolo, non risulta a chi guarda:

1. il soggetto non esiste;
2. il soggetto esiste ma non ha quel ruolo;
3. il ruolo c'è, ma nessuna riga della sua entità è visibile a chi guarda: un cliente senza clienti visibili, un
   fornitore senza la sua riga in `fornitori`, un vettore senza la riga in `vettori`.

Il backend lo traduce in un 404 `E_SEARCH_NOT_FOUND`. Inesistente e fuori perimetro escono **uguali, di proposito**: il
404 non rivela che esiste un cliente di un'altra azienda. Non è un errore sollevato perché una lettura non deve
scrivere nel diario errori a ogni id sbagliato.

Quando il soggetto c'è, la risposta porta sempre il codice del ruolo e l'elenco delle righe. Un elenco vuoto è un
risultato vero: il soggetto c'è, ma il filtro per utility non ne trova.

---

### Chi si vede lo decide la regola della lista

Prima di comporre le righe la funzione chiede se il soggetto ruolo risulta a chi guarda. La regola non è scritta qui:
la dà `script.fn_predicato_soggetto_ruolo_visibile`, la **stessa** che la lista usa per filtrare. Lista e dettaglio non
possono dissentire su chi si vede.

La regola legge il catalogo dei ruoli e non nomina nessun ruolo:

* se il ruolo ha una tabella dell'entità (`config.tipi_ruoli.entita_esistenza`: cliente → `clienti`, fornitore →
  `fornitori`, vettore → `vettori`, banca → `bank_branches`), il soggetto ruolo c'è se ha **almeno una riga di quella
  tabella** che chi guarda vede;
* se non ce l'ha (reseller, distributore, venditore), c'è se il soggetto ruolo esiste.

**Lo stato dell'entità non conta**: un cliente chiuso o un fornitore disattivato si aprono, e il dettaglio ne mostra lo
stato. La verifica **non** applica il filtro per utility, che restringe le righe ma non decide se il soggetto c'è.

**Il perimetro dei clienti lo fanno le policy.** La funzione gira coi permessi di chi chiama, quindi le policy di
`anagrafiche.clienti` valgono dentro di lei: l'operatore vede i clienti dei billing account della sua azienda.
I fornitori sono di un'azienda, come i clienti: l'operatore trova quelli del suo perimetro. Vettori e banche non hanno
policy: per loro «visibile» vuol dire «esiste».

---

### La forma delle righe dipende dal ruolo

Il codice interno del ruolo (che non cambia: lo blocca il lucchetto delle colonne) sceglie la forma delle righe, non chi
si vede:

* **Cliente**: una riga per ogni cliente del soggetto ruolo, con billing account, istanza e utility, lo stato del
  cliente (codice interno, descrizione, macro-stato), le date del rapporto e l'indirizzo. L'indirizzo è quello
  dell'istanza; se l'istanza non ne ha, quello del soggetto ruolo. Le righe sono ordinate per utility e
  stato, e il filtro per utility le restringe.
* **Fornitore**: una riga per fornitore, cioè per azienda fra quelle che chi legge vede, con l'azienda, il codice, se è attivo e
  l'indirizzo, in ordine di azienda e codice.
* **Ogni altro ruolo**: una riga sola col soggetto ruolo e l'indirizzo; i dati propri dell'entità (azienda,
  vettore, banca…) li dà `script.fn_get_entita_ruolo_detail`, e stanno accanto alle righe, non dentro.

**L'indirizzo del soggetto ruolo** è il primo che c'è fra residenza, sede legale e domicilio fiscale; per il fornitore la
sede operativa sta davanti. Così una persona mostra dove abita e una società, che non ha una residenza, la sua sede.
Ogni tipo si cerca sul ruolo e poi sul soggetto. Se non se ne trova nessuno, la riga porta un testo vuoto.

Per un ruolo nuovo con righe sue basta un ramo nuovo; se il ruolo ha una sua entità, la si dichiara nel catalogo, e la
regola di chi si vede la legge da lì.

---

### Codici errore

* `E_PARAMETRO_INVALIDO`: soggetto assente; tipo di ruolo assente o non positivo.
* `E_TIPO_RUOLO_NON_TROVATO`: il tipo di ruolo non esiste.
* `E_TIPO_RUOLO_NON_RICERCABILE`: il ruolo non è ricercabile (`config.tipi_ruoli.ricerca_visibile` spento).

I tre controlli sul tipo di ruolo li fa la regola unica, gli stessi della lista.

---

### Test

* `db/pgtap/script/test-search-soggetti-universale.sql`: i guard, la forma della risposta, il filtro per utility.
* `db/pgtap/script/test-search-regola-unica-visibile-v1.sql`: la regola di chi si vede per cliente, fornitore e
  vettore, e che i rami cliente e fornitore leggono le tabelle che il catalogo dichiara.
* `db/pgtap/script/test-search-scope-interno-v1.sql`: il perimetro dei clienti sotto le policy.
* `db/pgtap/anagrafiche/test-fornitore-per-azienda-v1.sql`: le righe del fornitore, una per azienda fra quelle visibili.
* `db/pgtap/script/test-catena-indirizzo-unica-v1.sql`: l'indirizzo mostrato per una società cliente e fornitore.
* Backend: `backend/apps/core/tests/db/test_search_detail_non_trovato_db.py`, il 404 sul «non c'è».

---

### Note di migrazione

* 2026-10-08 — il perimetro dei clienti passa alle policy, e «non c'è» diventa una risposta vuota invece di un errore.
* 2026-10-10 — esce il parametro degli emittenti, che dal 2026-10-08 non si leggeva più; la regola di chi si vede
  diventa la stessa della lista, letta dal catalogo dei ruoli.
* 2026-12-25 — l'indirizzo si cerca in un elenco di tipi. Prima si chiedeva la sola residenza, o la sede operativa per il
  fornitore, e una società usciva senza indirizzo.
* 2026-12-27 — la riga del fornitore dice di quale azienda è.

---

{% include-markdown "signature-core.md" %}
