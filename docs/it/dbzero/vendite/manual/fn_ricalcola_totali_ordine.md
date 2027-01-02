## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_totali_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la testata, dove scrive i totali
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ordini_riepilogo_iva_dettaglio) — il riepilogo IVA che somma
> * [vendite.vw_ordini_righe_iva_base](/dbzero/vendite/views/vw_ordini_righe_iva_base) — il lordo delle righe, per lo sconto
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ordini_righe_ricalcola_totali](/dbzero/vendite/funzioni/trgfn_ordini_righe_ricalcola_totali) — il trigger che la chiama

---

### 🎯 Scopo Principale

Ricalcola i quattro totali scritti sulla testata di un ordine (imponibile, sconto, IVA, totale) e li restituisce.

---

### I totali vengono dal riepilogo IVA, non dalle righe

Imponibile, imposta e totale sono la somma delle righe del riepilogo IVA dell'ordine. Così la testata, la lista, il dettaglio e la stampa dicono lo stesso numero: la regola
di calcolo sta in un posto solo.

Lo **sconto** è la differenza fra il lordo delle righe, sommato e arrotondato a due decimali, e l'imponibile del riepilogo.

I componenti di un kit non si sommano: il loro prezzo è già dentro quello della riga.

---

### ⭐ Si arrotonda una volta sola

L'IVA non si calcola e non si arrotonda riga per riga:

```text
righe a precisione piena
  → somma per aliquota
  → arrotondamento dell'imponibile sommato
  → imposta sull'imponibile arrotondato
  → somma dei totali in testata
```

È lo stesso principio dei preventivi. Evita differenze di centesimi fra il riepilogo, la testata e i documenti a valle.

---

### Quando gira

Dopo ogni inserimento, modifica o cancellazione di righe d'ordine, una volta per ordine toccato. Un ordine rimasto senza righe ha i totali a zero.

⭐ Il cambio di emittente non la richiama, e non serve: l'emittente di un ordine non cambia. In bozza è quello del billing account, fuori bozza è fermo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — ordine mancante o non positivo.

---

### Test

* `db/pgtap/vendite/test-ordini-riepilogo-iva-totali.sql` — l'ordine senza righe, la somma per aliquota, i centesimi, i trigger sulle righe.

---

{% include-markdown "signature-core.md" %}
