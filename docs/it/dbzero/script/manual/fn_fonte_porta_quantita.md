## 📘 Documentazione Concettuale – Funzione `script.fn_fonte_porta_quantita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga di contratto, con la sua fonte della quantità
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — la riga d'offerta, con la stessa regola
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_guard_quantita_per_fonte](/dbzero/script/funzioni/trgfn_righe_guard_quantita_per_fonte) — rifiuta la quantità operativa con una fonte a valle
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — con una fonte a valle porta la quantità a NULL
>
> Guide:
>
> * [Gestione delle offerte commerciali](/guide/gestione-offerte-commerciali) — la fonte della quantità, come nel contratto

---

### 🎯 Scopo Principale

Dice se una fonte della quantità attesa porta la quantità sulla riga: vero solo per `FISSA`. Con ogni altra fonte la
quantità arriva a valle, dalle letture, dalle ore o dall'inserimento a mano al momento di fatturare.

---

### Una fonte sola porta la quantità

| Fonte | La quantità |
| --- | --- |
| `FISSA` | sta sulla riga: è la quantità operativa, convertita in quantità |
| `MANUALE`, `LETTURE`, `TIMESHEET` | arriva a valle: sulla riga resta vuota |
| una fonte nuova | arriva a valle, finché non la si aggiunge qui |
| nessuna fonte (NULL) | la risposta è vuota: decide il chiamante |

I componenti di un composito non hanno una fonte propria: seguono la quantità del padre, mai il contrario.

---

### Chi la usa

* il guard delle righe rifiuta una quantità operativa scritta su una riga con una fonte a valle;
* il trigger che converte la quantità operativa, con una fonte a valle, porta la quantità a NULL.

⚠️ I vincoli `chk_contrighe_quantita_per_fonte` e `chk_offerte_eccezioni_quantita_per_fonte` sono la rete sotto i due
trigger e tengono lo stesso elenco scritto nel loro testo. Chi aggiunge una fonte che porta la quantità cambia la
funzione e i due vincoli nello stesso giro: un pgTAP confronta i tre elenchi e diventa rosso se divergono.

---

### Test

* `db/pgtap/vendite/test-righe-quantita-per-fonte-v1.sql` — fonte a valle con e senza quantità, e i due vincoli
  allineati alla funzione (caso 10).

---

### Note di migrazione

* 2026-10-08 — nasce, con le fonti `FISSA` e `DERIVATA_COMPONENTI` che portano la quantità.
* 2026-10-21 — `DERIVATA_COMPONENTI` è ritirata: i componenti seguono la quantità del padre, e la porta solo `FISSA`.

---

{% include-markdown "signature-core.md" %}
