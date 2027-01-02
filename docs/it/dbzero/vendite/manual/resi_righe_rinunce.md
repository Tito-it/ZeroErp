## 📘 Documentazione Concettuale – Tabella `vendite.resi_righe_rinunce`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — la gemella: la merce rispedita
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda da cui la riga esce
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — l'accredito, che diventa dovuto
>
> Approfondimento funzioni:
>
> * [vendite.fn_chiudi_riconsegna_reso](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) — la scrive
> * [vendite.fn_riapri_riconsegna_reso](/dbzero/vendite/funzioni/fn_riapri_riconsegna_reso) — la toglie
> * [vendite.trgfn_resi_rinunce_guard](/dbzero/vendite/funzioni/trgfn_resi_rinunce_guard) — non più di quanto reso
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — quanto resta
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — il residuo dell'ordine, al netto delle rinunce
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna

---

### 🎯 Scopo Principale

Le rinunce alla riconsegna: la quantità di una riga di reso che doveva tornare al cliente, e che si è dichiarato che non tornerà.

È la seconda uscita di una riga resa per riconsegna: o la merce si rispedisce, o si chiude qui. Senza, una riconsegna mai fatta lascerebbe l'ordine evaso in parte per sempre, la riga in coda e l'accredito facoltativo.

---

### ⚠️ È una dichiarazione, non un calcolo

Scrivere qui non crea documenti, non tocca il conto della merce e **non cambia l'importo** dell'accredito. Cambia la natura della quota, da «tornerà al cliente» a «definitiva». Il resto ne discende:

| Conseguenza | Dove avviene |
| --- | --- |
| l'ordine non aspetta più quella merce | il residuo dell'ordine toglie le rinunce |
| la riga esce dalla coda delle riconsegne | non resta niente da rispedire |
| l'accredito, se c'è, diventa `DOVUTA` | la coda degli accrediti, a importo invariato |

⛔ Le rinunce si tolgono dal residuo dell'ordine, **mai** dalla merce tornata (`vendite.vw_resi_righe_effettive`), che alimenta anche il conto. Se dopo una rinuncia l'importo dell'accredito cambiasse, sarebbe il segno di quell'errore.

---

### ⭐ Perché una tabella, e non una colonna

Un totale sulla riga di reso perderebbe chi, quando e perché di ogni rinuncia. Con una riga per evento tornare indietro vuol dire togliere un evento, non fare un conto all'inverso. Ciò che si toglie resta nello storico.

---

### ⭐ Perché nessun vincolo di unicità

Si può rinunciare a tre pezzi oggi e ad altri due la settimana prossima: è il caso d'uso, e un vincolo di unicità lo vieterebbe. La gemella ce l'ha perché ogni riconsegna punta a una riga di bolla; qui non c'è un secondo termine.

Ciò che conta, cioè che rispedito e rinunciato non superino la quantità resa (`E_RESO_RINUNCIA_SUPERA_RESO`), lo tiene il controllo della tabella. La riga di reso dev'essere per riconsegna (`E_RESO_RICONSEGNA_TIPO_NON_VALIDO`): a una merce a credito non c'è niente a cui rinunciare.

Proprio perché manca quel vincolo, la riga di reso ha un **indice** suo: il residuo somma le rinunce per ogni riga di ogni elenco.

---

### Chi la scrive

La scrive solo la chiusura della riconsegna, e la riapertura la toglie o la riduce. Dopo un accredito la rinuncia non si riapre più, finché l'accredito c'è.

---

### La merce resta in magazzino

La merce è rientrata con la conferma del reso. La rinuncia non scrive movimenti: quei pezzi restano nel magazzino del reso.

---

### Perimetro

La vede chi opera per l'azienda del reso.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-fondamenta-v1.sql` — la rinuncia ripetuta, il tetto comune con le riconsegne, l'indice.
* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — le tre conseguenze, e il ritorno.
* `db/pgtap/rls/test-rls-resi-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-26 — nasce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
