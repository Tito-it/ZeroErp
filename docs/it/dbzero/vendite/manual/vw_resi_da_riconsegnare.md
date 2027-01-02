## 📘 Documentazione Concettuale – Vista `vendite.vw_resi_da_riconsegnare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — ciò che è già stato rispedito
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — ciò a cui si è rinunciato
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — quali resi aspettano una riconsegna
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — l'altra coda dei resi
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — le righe di un reso, anche quelle chiuse
> * [script.vw_stati_doc_reso_merce_rientrata](/dbzero/script/views/vw_stati_doc_reso_merce_rientrata) — in quali stati la merce è rientrata
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — rispedisce
> * [vendite.fn_chiudi_riconsegna_reso](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) — dichiara che non si rispedisce
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — quanto resta
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna

---

### 🎯 Scopo Principale

La coda delle righe di reso da rispedire al cliente: merce rientrata per essere riconsegnata, di cui resta ancora una parte da lavorare.

Una riga della vista è una riga di reso.

---

### Chi è in coda

Una riga attiva, quando:

* la merce è rientrata, cioè il reso è confermato e non annullato;
* il tipo di reso è per riconsegna (`riapre_residuo`): decide il vocabolario, non un codice scritto qui;
* resta qualcosa: la quantità resa, meno quella rispedita, meno quella a cui si è rinunciato, è maggiore di zero.

⭐ **Si svuota da sé.** Una riga rispedita per intero o chiusa con una rinuncia ha residuo zero ed esce. Non c'è uno stato da mantenere.

La coda parte dalla riga di bolla, quindi c'è anche la merce resa da una bolla senza ordine.

---

### Lo stato della riconsegna

Si calcola, non si memorizza:

* `DA_RICONSEGNARE` — non è stato ancora fatto niente;
* `PARZIALE` — una parte è stata rispedita o chiusa, e ne resta.

⚠️ La colonna prevede anche `RINUNCIATA` e `COMPLETATA`, ma **qui non escono mai**: valgono a residuo zero, e quelle righe la vista le esclude, anche a chi la interroga per riga di reso. Si leggono in `vendite.vw_resi_righe_dettaglio`. (RE-9)

Accanto stanno la quantità rispedita e quella rinunciata: il consuntivo delle due uscite.

---

### Ordinare per numero

La stringa del numero non dà l'ordine giusto quando le cifre del registro aumentano. Per questo la vista porta, per il reso e per la bolla, l'anno e il progressivo (per la bolla anche la serie). Il progressivo è il numero nudo del contatore: è vuoto senza numero, o se il numero non viene dal registro.

---

### Perimetro

Vale la policy di chi legge, su tutte le tabelle che incontra. L'azienda è esposta anche come colonna, per il filtro dell'applicazione. ⚠️ Chi ricrea la vista deve ridichiarare `security_invoker`: altrimenti si perde in silenzio.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — la riga entra alla conferma, diventa parziale, esce a copertura completa.
* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — esce con la chiusura, torna con la riapertura.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-07-26 — il residuo è al netto delle rinunce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
