## 📘 Documentazione Concettuale – Tabella `shop.ricevute`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto a cui la ricevuta è legata, e da cui si vede
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il cliente della ricevuta
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine da cui nasce, facoltativo
> * [storico.ricevute](/dbzero/storico/tabelle/ricevute) — le versioni precedenti
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la riga `RICEVUTA`, che la registra fra i documenti
>
> Approfondimento funzioni:
>
> * [shop.trgfn_ricevute_guard_ba_canale](/dbzero/shop/funzioni/trgfn_ricevute_guard_ba_canale) — il conto deve essere del canale `SHOP`
> * [shop.trgfn_ricevute_guard_soggetto_da_verificare](/dbzero/shop/funzioni/trgfn_ricevute_guard_soggetto_da_verificare) — il cliente da verificare non riceve ricevute
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il perimetro dei conti, su cui filtra la policy
> * [anagrafiche.fn_soggetto_documenti_fiscali_emittenti](/dbzero/anagrafiche/funzioni/fn_soggetto_documenti_fiscali_emittenti) — conta la ricevuta fra i documenti fiscali del soggetto
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — §6, chi vede che cosa, e il canale di origine
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — la classe `C`

---

### 🎯 Scopo Principale

`shop.ricevute` è la testata delle **ricevute**, il documento fiscale del cliente privato che non chiede la fattura. Una riga è una ricevuta già emessa: nasce col suo numero, i suoi totali e l'esito del pagamento, e non ha una bozza né uno stato.

La ricevuta non sta in `vendite.fatture` perché non passa dallo SDI e non ha un file XML. È l'unica tabella dello schema `shop`.

---

### ⚠️ La tabella è predisposta: nessuno la scrive

Il modello c'è, il comportamento no. Nessuna funzione del database e nessun endpoint crea una ricevuta, e
l'applicazione non può inserirla da sé: la row level security non ha una policy di scrittura.

Di conseguenza alcune regole che i dati fanno pensare **non esistono ancora**:

* **il numero** lo deve portare chi scrive la riga: non c'è un registro né un generatore. Il vincolo di unicità vale
  su tutta la tabella, non per azienda;
* **l'immutabilità** di importi e intestazione dopo l'emissione non la presidia nessun trigger;
* **il rimborso** è solo un valore di `pagamento_esito`: non c'è un documento di storno.

---

### Il conto decide l'azienda e chi la vede

`billing_account_id` è la colonna che conta. Dal conto si ricavano l'azienda che emette (la ricevuta non ha una colonna
emittente), il soggetto da controllare alla nascita e chi può leggere la riga.

`soggetto_ruolo_id` nomina il cliente, ed è la controparte del documento per la grammatica delle sorgenti. Non
decide la visibilità.

⚠️ Niente obbliga il cliente a essere quello del conto. Ordini, DDT e resi hanno una chiave esterna composta che
lega le due cose; la ricevuta ha due chiavi separate, e ammette il cliente di un conto col conto di un altro.

---

### Il conto deve essere del canale `SHOP`

`canale_origine` vale sempre `SHOP` (lo impone un `CHECK`), e il guard `shop.trgfn_ricevute_guard_ba_canale` pretende
che anche il conto lo sia.

⚠️ Il conto di chi si iscrive da sé nasce del canale `PORTALE`: finché il guard resta così, quel cliente non può
ricevere una ricevuta sul suo conto. A che cosa si lega la ricevuta è una decisione ancora aperta.

L'ordine di `ordine_shop_id` è facoltativo, e il database non ne controlla né il canale né il cliente.

---

### Chi la vede

La row level security è accesa, con una sola policy, `rls_shop_ricevute_self_ownership`, in sola lettura:

| Veste | Che cosa vede |
| --- | --- |
| `CLIENTE` | le ricevute dei suoi conti con l'azienda della veste |
| `OPERATORE` | ⚠️ niente: manca una policy per l'operatore, e la risposta è un elenco vuoto, non un errore |

Le **versioni** in `storico.ricevute` hanno invece la policy dell'operatore, sul perimetro delle sue aziende.

Le funzioni `SECURITY DEFINER` girano come il proprietario e la leggono intera: è così che la correzione
dell'identificativo fiscale si accorge che un soggetto ha già una ricevuta.

---

### Totali e pagamento

* `totale_lordo` comprende l'IVA; `totale_iva` ne è la parte d'imposta, e non può superarlo. Nessuno dei due è negativo.
  Non c'è un dettaglio per aliquota: la ricevuta non ha righe.
* `pagamento_esito` è uno fra `PENDING`, `OK`, `KO`, `RIMBORSATO`. `pagamento_metodo` è testo libero.
* `meta` raccoglie ciò che non ha una colonna, come il riferimento del fornitore di pagamento.

---

### Un documento come gli altri

La ricevuta segue la grammatica dei documenti: la chiave `id`, l'identificativo stabile `uid` e la riga `RICEVUTA` in
`config.sorgenti`. Per questo può essere la sorgente di un'altra riga, e quando si cancella il
trigger generico «sorgente in uscita» controlla chi la nomina.

Lo storico è in classe `C`, continuo: la ricevuta nasce emessa, quindi non c'è una bozza da lasciare fuori. Ogni
versione porta l'azienda ricavata dal conto.

---

### Codici errore

* `E_SHOP_RICEVUTA_BA_CANALE_INVALIDO` — il conto non è del canale `SHOP`.
* `E_RICEVUTA_SOGGETTO_DA_VERIFICARE` — il soggetto del conto è ancora da verificare.
* `E_PADRE_INESISTENTE` — cliente, conto o ordine che non esistono.

---

### Test

* `db/pgtap/shop/test-ricevute-nella-grammatica-documenti-v1.sql` — le chiavi, la sorgente `RICEVUTA`, la forma dello
  storico, il trigger «in uscita».
* `db/pgtap/shop/test-ricevute-guard-conto-canale-v1.sql` — il conto deve essere del canale `SHOP`.
* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (2, 10, 10-bis, 16-bis) — il freno sul cliente da
  verificare, con una ricevuta vera; dopo la verifica i guard la lasciano passare.
* `db/pgtap/rls/test-rls-policies-20260420-structure.sql` (1-4) — la policy, la veste e il perimetro.

---

### Note di migrazione

* 2026-04-20 — nasce col negozio come canale separato dal portale, con conti suoi: da qui il vincolo sul canale.
* 2026-11-14 — la chiave passa da `uuid` a `bigint`; il vecchio `id` diventa `uid`.
* 2026-11-25 — il negozio diventa una funzione dell'area clienti, e il documento si sceglie all'ordine: la ricevuta resta
  come documento del privato.
* 2026-12-04 — la veste `SHOP_CUSTOMER` confluisce in `CLIENTE`, e la visibilità passa dal soggetto al conto.

---

{% include-markdown "signature-core.md" %}
