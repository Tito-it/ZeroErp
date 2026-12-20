## 📘 Documentazione Concettuale – Funzione `script.fn_get_ba_id_da_coppia`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la risposta: un conto per coppia (istanza, utility)
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — la tabella che porta la coppia invece del conto
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'emittente del billing account, il passo dopo nella policy
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — la domanda di permesso, che resta alla policy
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — lo stesso disegno, per l'emittente di una riga
> * [dbops.fn_storico_risolvi_scope](/dbzero/dbops/funzioni/fn_storico_risolvi_scope) — lo storico, che la usa per il modo della coppia
>
> Guide:
>
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls) — il perimetro calcolato una volta per istruzione

---

### 🎯 Scopo Principale

Dice quale billing account è la coppia (istanza, utility): lo restituisce, oppure niente se la coppia non porta a nessun conto.

Alcune righe non portano il billing account ma la coppia di colonne istanza e utility. La coppia individua al massimo un conto,
perché il conto è unico per istanza e utility.

---

### Una domanda di fatto, non di permesso

La funzione dice **quale** conto, non se chi chiede lo può vedere. Per questo legge coi permessi del proprietario:
`anagrafiche.billing_account` è sotto RLS, e letta dalla policy di un'altra tabella rieseguirebbe per ogni riga la policy del
conto, con dentro il perimetro dell'operatore. Il permesso lo decide chi la chiama.

⚠️ Funziona perché sul conto la RLS è **abilitata ma non forzata**: il proprietario delle tabelle, che è anche il proprietario
della funzione, la scavalca. Con la RLS forzata andrebbe rivista, come `script.fn_resolve_emittente_fiscale_id`.

---

### Chi la usa

* la policy degli operatori su `anagrafiche.istanze_dati_precontrattuali`: il perimetro dell'operatore si calcola una volta per
  istruzione, e per ogni riga si chiede l'emittente del billing account della coppia;
* il modo della coppia di `dbops.fn_storico_risolvi_scope`, che assegna l'ambito alle righe dello storico.

La stessa domanda prima era scritta due volte, nell'adattatore di scope che la policy chiamava per riga e nello storico: oggi la
risposta è una sola.

---

### Test

* `db/pgtap/rls/test-rls-istanze-dati-precontrattuali-v1.sql` — il perimetro esercitato, con la RLS del conto accesa.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma della policy, col perimetro calcolato una
  volta.

---

### Note di migrazione

* 2026-10-21 — nasce per togliere la stessa domanda da due posti: l'adattatore di scope della coppia, ritirato nello stesso
  giro, e il ramo della coppia dello storico, che da allora la chiama.

---

{% include-markdown "signature-core.md" %}
