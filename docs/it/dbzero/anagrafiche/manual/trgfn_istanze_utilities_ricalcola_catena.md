## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_istanze_utilities_ricalcola_catena`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_prendi_lucchetti_catena](/dbzero/anagrafiche/funzioni/fn_prendi_lucchetti_catena) — prende più lucchetti in ordine
> * [anagrafiche.fn_lucchetti_catena_clienti_istanza](/dbzero/anagrafiche/funzioni/fn_lucchetti_catena_clienti_istanza) — le chiavi dei lucchetti dei clienti di un'istanza
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — sceglie il perimetro dall'istanza
> * [anagrafiche.fn_ricalcola_catena_istanze_pdp](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_pdp) — la catena di un PDP
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
> * [anagrafiche.fn_guard_istanza_pdp_con_cliente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_pdp_con_cliente) — un'istanza con cliente non cambia PDP
> * [anagrafiche.fn_guard_istanza_fittizia_una_utility](/dbzero/anagrafiche/funzioni/fn_guard_istanza_fittizia_una_utility) — un'istanza fittizia ha un solo servizio
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — l'istanza che riceve il primo PDP o cambia natura

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_istanze_utilities_ricalcola_catena` è il trigger, dopo la modifica di un'istanza che cambia
PDP o entra o esce dalle fittizie, che riallinea i clienti dell'istanza e le catene che il cambio tocca.

---

### Che cosa fa, in ordine

1. Prende **tutti** i lucchetti che userà, in ordine (`anagrafiche.fn_prendi_lucchetti_catena`): il PDP
   lasciato, il PDP nuovo e, se l'istanza era o è fittizia, le chiavi dei suoi clienti, lette da
   `anagrafiche.fn_lucchetti_catena_clienti_istanza`. Due istanze che si scambiano il PDP non si aspettano a
   vicenda.
2. Se il PDP cambia, lo copia sui clienti dell'istanza. Con un cliente, il guard dell'istanza lascia passare
   solo il primo PDP: la copia riallinea il cliente di un'istanza nata senza.
3. Se l'istanza esce dalle fittizie, ricalcola la chiave che lascia.
4. Se l'istanza lascia un PDP, ricalcola la catena di quel PDP.
5. Ricalcola la catena in cui l'istanza sta adesso (`anagrafiche.fn_ricalcola_catena_dell_istanza`).

La copia del passo 2 non fa scattare il trigger della catena dei clienti, che non guarda il PDP: i passi 4 e 5
coprono i due perimetri, il PDP lasciato e la catena nuova. È l'unico punto in cui il PDP di un cliente cambia.

---

### Coi privilegi del proprietario

Legge e scrive i clienti, che sono in RLS: un cliente di un'altra azienda sulla stessa istanza riceve il PDP
e conta nella chiave come uno visibile.

---

### Codici errore

Nessuno suo: quelli delle funzioni del ricalcolo.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (21, 22) — l'istanza vera senza PDP che riceve il PDP: la copia sul cliente segue, e l'istanza
  si aggancia al cliente precedente del PDP.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (27, 29-30) — l'istanza che esce dalle fittizie perde il precedente; quella che entra si
  aggancia alla chiave.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (33) — l'istanza che passa da un PDP a un altro tiene i lucchetti dei due PDP.
* `db/pgtap/anagrafiche/test-catena-lucchetti-prima-v1.sql` (2, 5) — il trigger del cliente non ricalcola più il PDP lasciato, perché lo fa questo;
  le chiavi dei clienti si leggono dalla funzione condivisa, prima di scrivere.

---

### Note di migrazione

* 2026-12-15 — le chiavi dei clienti per i lucchetti le legge `anagrafiche.fn_lucchetti_catena_clienti_istanza`, al
  posto della lettura nel corpo; la copia del PDP sui clienti non fa più scattare il loro trigger della catena.
* 2026-12-01 — la catena si ricalcola intera, da tutte le righe del perimetro, e prende il posto del
  calcolo del solo anello toccato (`trgfn_clienti_set_parent_istanza`, ritirata).

---

{% include-markdown "it/dbzero/anagrafiche/_catena-delle-istanze.md" %}

---

{% include-markdown "signature-core.md" %}
