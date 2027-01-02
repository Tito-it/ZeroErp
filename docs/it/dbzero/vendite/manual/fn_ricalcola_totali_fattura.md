## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_totali_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata che aggiorna
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — da cui vengono imponibile e imposta
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — i fondi applicati
> * [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il saldo degli arrotondamenti, per ambito
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — arrotondamento e soglie, per azienda e utility
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — i parametri che valgono davvero
> * [vendite.fn_get_totale_fondi_fattura](/dbzero/vendite/funzioni/fn_get_totale_fondi_fattura) — la somma dei fondi
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — riallinea i fondi prima di sommarli
> * [vendite.fn_contributo_arrotondamento](/dbzero/vendite/funzioni/fn_contributo_arrotondamento) — quanto una fattura pesa sul saldo dell'ambito
> * [vendite.fn_get_arrotondamento_scope](/dbzero/vendite/funzioni/fn_get_arrotondamento_scope) · [vendite.fn_set_arrotondamento_scope](/dbzero/vendite/funzioni/fn_set_arrotondamento_scope) — legge e scrive il saldo
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — il piano rate, da rifare dopo il ricalcolo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Il riporto dell'arrotondamento» e «La fattura minima»

---

### 🎯 Scopo Principale

Ricalcola i totali di testata di una fattura dai riepiloghi IVA e dai fondi applicati, arrotonda il totale a pagare e decide se la
fattura è «di minimo».

---

### Come si arriva al totale a pagare

```text
totale documento = imponibile + imposta dei riepiloghi IVA
totale a pagare  = totale documento + fondi applicati + arrotondamento precedente + arrotondamento attuale
```

L'arrotondamento **attuale** è ciò che serve a rendere tondo il totale; il **precedente** è il riporto delle altre fatture.

⭐ **I fondi si riallineano prima di sommarli**: un fondo la cui sorgente si è coperta cade qui, e il totale nasce già senza.

⚠️ **Non tocca il piano rate.** Chi ricalcola una fattura che ne ha già uno lo rigenera, altrimenti le rate non sommano più al totale e
la numerazione si ferma.

---

### ⭐ Il riporto compensa

L'arrotondamento precedente è il saldo dell'ambito **col segno girato**: ciò che le altre fatture hanno chiesto in meno si aggiunge, ciò
che hanno chiesto in più si toglie. Così lo scarto fra chiesto e dovuto non si accumula.

Le fatture di uno stesso **ambito** hanno uguali billing account, utility, tipo di documento, emittente, valuta, termine e modalità di
pagamento. Il saldo è la somma dei contributi (precedente più attuale) e si legge **al netto** di quello di questa fattura: ricalcolarla
due volte dà lo stesso risultato.

⚠️ Il riporto può portare **sotto zero** il totale a pagare di un documento piccolo. Il totale del documento non cambia, ed è lui a dire il
segno del documento.

⚠️ Ricalcolare una fattura quando ne esistono di successive può cambiare la coppia precedente/attuale: il precedente è ciò che hanno
lasciato **tutte** le altre, non solo quelle venute prima.

---

### ⛔ Il saldo si blocca prima di leggerlo

Il saldo si riscrive per intero: due fatture dello stesso ambito ricalcolate insieme si cancellerebbero il contributo. Per questo la riga
d'ambito nasce a zero se manca, e si blocca prima della lettura.

I lucchetti vanno sempre in quest'ordine: fattura, sorgenti dei fondi, ambito. È lo stesso della conferma e dell'annullo di un riporto;
invertito, le due strade si fermerebbero a vicenda.

---

### Da dove vengono decimali, metodo e soglie

Da `anagrafiche.fn_parametri_importo_utility`: la riga dell'azienda per quell'utility, se c'è; altrimenti i valori di sistema dell'utility,
e per il metodo la regola generale dell'azienda. Senza la riga dell'azienda la fattura **si chiude** lo stesso.

L'utility si legge dalla testata e non si indovina: senza, `E_CONFIG_MANCANTE`.

---

### ⭐ È qui che si decide la fattura di minimo

`minimo` è vero quando il totale a pagare sta fra le due soglie dell'azienda per l'utility. Da lì la fattura si riporta sulla successiva,
come fondo.

Le due soglie sono i capi di una **banda che può contenere lo zero** (per esempio −500 e +10): ci rientrano sia le fatture troppo piccole da
incassare, sia i **crediti** troppo piccoli da rimborsare. Un fondo quindi non è sempre a debito.

Le soglie ci sono **tutte e due o nessuna**: lo tiene un vincolo sulla configurazione. Serve, perché con il solo minimo ogni fattura sopra
quella cifra diventerebbe «di minimo». Senza soglie il meccanismo è spento.

---

### ⚠️ Che cosa oggi non copre

* **Il congelamento.** La funzione non guarda se la fattura è congelata: chiamata su una fattura numerata, ne riscrive i totali senza
  errore. Le due funzioni vicine, riepilogo IVA e piano rate, invece rifiutano. Chi passa dal ricalcolo completo o dal lotto è coperto
  dal riepilogo, che viene prima; chi passa dai fondi si ferma sul piano rate, ma solo se la fattura ha un termine di pagamento
  (FA-1).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id della fattura mancante o non positivo.
* `E_FATTURA_NON_TROVATA` — la fattura non c'è, o è fuori dal perimetro: lo dice il riallineamento dei fondi, il primo passo.
* `E_CONFIG_MANCANTE` — la fattura non ha un'utility, o l'utility non esiste. Anche quando manca la configurazione dei fondi.

---

### Test

* `db/pgtap/vendite/test-ricalcola-totali-fattura-arrotondamento.sql` — l'arrotondamento del totale.
* `db/pgtap/vendite/test-arrotondamento-riporto-v1.sql` — il riporto che compensa.
* `db/pgtap/vendite/test-arrotondamento-ambito-idempotenza-v1.sql` — l'ambito, e il ricalcolo ripetuto.
* `db/pgtap/vendite/test-parametri-importo-utility-v1.sql` — i parametri, con e senza la riga dell'azienda.

---

### Note di migrazione

* 2026-10-21 — i parametri vengono dai valori di sistema quando l'azienda non ha la sua riga: prima la fattura si fermava
  (brief-db-modelli-documento-standard). L'arrotondamento passa al building block unico.
* 2026-12-26 — il riporto compensa: l'arrotondamento precedente è il saldo col segno girato.

---

{% include-markdown "signature-core.md" %}
