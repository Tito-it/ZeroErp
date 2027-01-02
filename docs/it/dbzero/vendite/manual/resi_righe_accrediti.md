## 📘 Documentazione Concettuale – Tabella `vendite.resi_righe_accrediti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso accreditata
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga di fattura che si rettifica
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la rettifica che ne nasce
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — la sorella: la merce torna al cliente
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — la sorella: la merce non torna più
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda
>
> Approfondimento funzioni:
>
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — l'unica che scrive
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — l'unica che cancella
> * [vendite.trgfn_resi_accrediti_guard](/dbzero/vendite/funzioni/trgfn_resi_accrediti_guard) — il tetto della riga di fattura
> * [vendite.fn_resi_riga_accreditato_partita](/dbzero/vendite/funzioni/fn_resi_riga_accreditato_partita) — quanto è già accreditato
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e l'accredito

---

### 🎯 Scopo Principale

Gli accrediti di una riga di reso: quanti pezzi sono stati accreditati al cliente, contro quale riga di fattura, e quale rettifica di commessa ne è nata.

Una riga di reso ha tre uscite, e una tabella per ognuna: la merce torna al cliente (riconsegne), non ci torna più (rinunce), si accredita (questa).

---

### A che cosa serve

1. **Il fatto**: chi, quando, quanto, e **a fronte di che cosa**. La rettifica in commessa dice che cosa è stato fatto, non perché.
2. **Il presidio** contro il doppio accredito.
3. **Il numero in riga**: la coda mostra quanto è già accreditato, e l'interfaccia spegne il pulsante senza una chiamata per riga.

Da qui il generatore delle righe risale alla riga di fattura, da cui copia sconto e IVA. Una riga non nasce mai senza la sua rettifica.

---

### ⚠️ Due misure, e un gruppo

* `qta` è nell'unità della **riga di fattura**;
* `qta_partita` è la stessa quota in unità di **merce**. Su un articolo semplice sono uguali; su un kit la merce si conta in kit, e tre righe di accredito valgono **un** kit.

`gruppo` dice a quale unità fatturata appartiene la riga. Serve a sommare `qta_partita` **una volta per gruppo**: le righe di un kit portano tutte la stessa quota, e sommarle la moltiplicherebbe; le quote prese da fatture diverse vanno invece sommate. Il conto sta in un posto solo, `vendite.fn_resi_riga_accreditato_partita`.

---

### I due tetti, e chi li tiene

| Tetto | Chi lo tiene |
| --- | --- |
| i pezzi di merce accreditati **sono** quelli dovuti | il verbo |
| gli accrediti di una riga di fattura **non superano** i pezzi fatturati | il controllo della tabella |

Uno conta i pezzi tornati, l'altro i pezzi fatturati, e devono concordare. Quando divergono non c'è un numero di cui fidarsi: c'è un difetto da guardare.

⭐ Non stanno nello stesso posto per una ragione. Il tetto del documento è esatto riga per riga, e vale anche contro una scrittura diretta. Quello della merce lo può tenere solo chi conosce l'unità del kit e sa quando l'operazione è finita: un controllo di riga rifiuterebbe il secondo componente di un accredito giusto.

La stessa riga di reso non si accredita due volte contro la stessa riga di fattura: quel doppione esatto lo ferma un vincolo.

---

### ⛔ Chi scrive, e chi cancella

Scrive solo `vendite.fn_accredita_riga_reso`, cancella solo `vendite.fn_annulla_accredito_riga_reso`. Il verbo è una cosa sola: rettifica, accredito e traccia nascono insieme, e non può esistere un accredito senza rettifica.

⚠️ L'annullo **cancella**, e altri controlli contano su questo: finché c'è una riga qui il reso non si annulla e la sua riconsegna non si riapre. Non si passa a una riga «annullata» senza cambiare anche quelli.

---

### ⭐ L'accredito conta subito

Fra il verbo e la nota di credito la rettifica esiste ma non è ancora da fatturare, e il conto della merce non è cambiato. Senza questa tabella la riga sarebbe ancora in coda, e un secondo clic sembrerebbe giusto. Con l'accredito registrato al momento del verbo, la coda lo toglie subito.

---

### Il perimetro

Vale quello del reso: la vede e la scrive chi opera per la sua azienda. Il controllo legge invece la riga di fattura **sopra** la policy, perché sotto una riga fuori perimetro sembrerebbe non esserci.

---

### Test

* `db/pgtap/vendite/test-fn-accredita-riga-reso-v1.sql` — ciò che il verbo registra, e il tetto del documento.
* `db/pgtap/vendite/test-annulla-accredito-riga-reso-v1.sql` — la cancellazione, e la coda che risale.
* `db/pgtap/vendite/test-accredito-kit-meta-v1.sql` — una riga per componente.
* `db/pgtap/rls/test-rls-resi-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-08-18 — nasce con la nota di credito dei resi: prima la coda elencava righe che nessun verbo sapeva lavorare.

---

{% include-markdown "signature-core.md" %}
