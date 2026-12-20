## 📘 Documentazione Concettuale – Trigger function `script.trgfn_canale_origine_immutable`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — una delle tre tabelle su cui è montata
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — idem
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — idem
>
> Approfondimento funzioni:
>
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — il lucchetto di colonna generico dell'automazione, con la porta del migratore
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — §6.4, il canale di origine sui dati transazionali
> * [Linee guida trigger](/linee-guida-trigger) — le fasi, e perché l'immutabilità parla in `a03`

---

### 🎯 Scopo Principale

`script.trgfn_canale_origine_immutable` rifiuta la modifica di `canale_origine` dopo l'inserimento: il canale da cui una
riga è nata (amministrazione, portale, shop) resta quello per sempre.

È una funzione sola, montata su più tabelle: oggi il billing account, gli ordini di vendita e le fatture di vendita.

---

### Perché il canale non cambia

Il canale dice da dove è nato il dato, e su di esso si sono prese decisioni di visibilità: cambiarlo dopo riscriverebbe
la storia della riga, e un cliente dello shop potrebbe vedere all'improvviso un ordine nato dal portale. Se il canale è
sbagliato, la riga si annulla e se ne crea una nuova.

La regola sta nel database, e vale anche per script di manutenzione e accessi diretti. A differenza del lucchetto di
colonna generico (`script.trgfn_lock_columns`), non ha la porta del migratore: la colonna non cambia per nessuno.

---

### Come è montata

Ogni tabella ha il suo trigger `trg_<tabella>_a03_canale_origine_immutable_upd`, `BEFORE UPDATE OF canale_origine`, per
riga. La fase è `a03`, quella dell'immutabilità, che parla prima di chi legge i padri o giudica la riga.

* Un aggiornamento che non nomina la colonna non fa scattare il trigger.
* Un aggiornamento che la riscrive col valore che ha già passa: si rifiuta solo un cambio vero.
* L'inserimento non è toccato: il canale si sceglie lì.

---

### Codici errore

* `E_CANALE_ORIGINE_IMMUTABILE` — un aggiornamento cambia `canale_origine`. Il messaggio nomina lo schema e la tabella;
  il canale di prima e quello tentato stanno nel contesto del registro errori.

---

### Test

* `db/pgtap/shop/test-canale-origine-immutable.sql` — riscrivere lo stesso canale passa (2); cambiarlo su billing
  account, ordine e fattura è rifiutato (3-5).
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — la funzione è fra quelle dell'immutabilità, montate in
  fase `a03`.

---

### Note di migrazione

* 2026-04-20 — nasce con i tre trigger.
* 2026-08-18 — il messaggio riceve schema e tabella come due valori, uno per segnaposto: prima riceveva una frase già
  composta, e la composizione falliva con un errore tecnico al posto di quello di dominio.

---

{% include-markdown "signature-core.md" %}
