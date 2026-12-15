## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_ricalcola_catena_istanze_pdp`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — gli stati del cliente e i loro codici interni
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [anagrafiche.fn_stati_cliente_fornitura](/dbzero/anagrafiche/funzioni/fn_stati_cliente_fornitura) — gli stati che fanno anello
> * [anagrafiche.fn_chiave_lucchetto_catena_pdp](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_catena_pdp) — la chiave del lucchetto di un PDP
> * [anagrafiche.trgfn_istanze_utilities_ricalcola_catena](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_ricalcola_catena) — il trigger delle istanze
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — la catena dei subentri
> * [Il catasto delle istanze](/guide/catasto-delle-istanze) — il catasto che segue la precedente

---

### 🎯 Scopo Principale

`anagrafiche.fn_ricalcola_catena_istanze_pdp` ricalcola, intera, la catena delle istanze di un punto di
prelievo: ogni istanza che ha avuto una fornitura su quel PDP punta a quella della fornitura precedente.

---

### Gli anelli e il perimetro

Un anello è un'istanza del PDP con almeno un cliente con un periodo in uno stato di fornitura
(`anagrafiche.fn_stati_cliente_fornitura`). Ogni anello parte dalla prima attivazione dei suoi clienti; in
fila per quella data e per id, ognuno ha per precedente quello prima. Il perimetro sono **tutte** le istanze
del PDP: quelle che non sono anelli (senza clienti, col solo pre-contrattuale, annullate) restano senza
precedente.

---

### ⭐ Vede tutte le aziende

Il PDP è un luogo fisico, e sullo stesso punto nel tempo si succedono clienti di aziende diverse. La
funzione gira coi privilegi del proprietario: il cliente di un'altra azienda è un anello anche se chi
scrive non lo vede, e la catena non salta.

---

### Chi la chiama

`anagrafiche.fn_ricalcola_catena_dell_istanza`, per l'istanza con un PDP; e, per il PDP che si lascia, il
trigger delle istanze (l'istanza che cambia PDP). Il trigger dei clienti non la chiama direttamente: il PDP di un
cliente è la copia di quello dell'istanza, e il PDP lasciato lo ricalcola il trigger delle istanze. Prende il
lucchetto del PDP (`anagrafiche.fn_chiave_lucchetto_catena_pdp`) prima di leggere.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il PDP manca (vuoto o non positivo).

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (5-23) — l'annullato che esce, l'inserimento fra due, lo spostamento in testa senza cicli,
  l'aggiornamento che non riscrive, il cliente di un'altra azienda, il pre-contrattuale, il primo PDP.
* `db/pgtap/anagrafiche/test-catena-istanze-cancellazione-v1.sql` (1, 2) — il cliente cancellato esce dalla catena del PDP.
* `db/pgtap/anagrafiche/test-istanza-cliente-chain.sql` e `db/pgtap/anagrafiche/test-simula-subentro.sql` — la
  catena del subentro.

---

### Note di migrazione

* 2026-12-15 — il trigger dei clienti smette di chiamarla per il PDP lasciato: lo fa solo il trigger delle istanze.
  La descrizione nel catalogo nomina tutti i chiamanti.
* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
