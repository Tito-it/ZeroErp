## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_incoerenze`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — i totali di testata
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — gli imponibili delle righe
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — i riepiloghi IVA
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — le rate
>
> Approfondimento funzioni:
>
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — la chiede prima di dare il numero
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — la chiede prima di riportare avanti una fattura corretta
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — produce i totali che qui si verificano
> * [vendite.fn_get_totale_fondi_fattura](/dbzero/vendite/funzioni/fn_get_totale_fondi_fattura) — la somma dei fondi applicati
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Non si numera un documento incoerente»

---

### 🎯 Scopo Principale

Dice **che cosa non torna** in una fattura: l'elenco dei motivi, vuoto se il documento è coerente, e i valori letti per arrivarci.

È la sede unica di queste condizioni. Non scrive e non rifiuta: a fermarsi è chi la chiama, prima che la fattura prenda un numero o
torni definitiva.

---

### Le otto condizioni

Verificano una **catena continua**, senza anelli scoperti, fra ciò che il documento dichiara e ciò che lo compone.

```text
righe ──(8)──► riepiloghi IVA ──(5)──► totale documento ──(6)──► totale a pagare ──(3/4)──► rate
                                              │
                                             (7)──► natura del documento
```

1. **I totali sono calcolati**: il totale a pagare c'è.
2. **C'è il riepilogo IVA.**
3. **Con un totale a pagare diverso da zero ci sono le rate**, e la loro somma è il totale, **col segno**. Vale anche per la nota di
   credito, che ha una rata di credito.
4. **Con un totale a pagare uguale a zero non ci sono rate.**
5. **I riepiloghi IVA quadrano con la testata**: imponibile, imposta, e la loro somma come totale del documento.
6. **Il totale a pagare è la somma dei suoi addendi**: totale del documento, fondi applicati, arrotondamento precedente e attuale.
7. **Natura e segno vanno d'accordo**: una nota di credito non ha un totale del documento positivo, e ogni altro documento non lo ha
   negativo.
8. **Il riepilogo IVA dice ciò che dicono le righe**, codice IVA per codice IVA.

Si leggono tutte, e i motivi escono insieme: chi li riceve vede in una volta che cosa manca al documento, invece di scoprirlo un giro
alla volta.

---

### ⭐ Perché ogni condizione serve

* **La 5 controlla la catena intera e non il solo estremo**: due scostamenti che si compensano darebbero un totale giusto con dentro
  numeri sbagliati.
* **La 6 è l'anello di mezzo.** Senza, un fondo aggiunto dopo il ricalcolo passerebbe indisturbato: rate che quadrano con un totale
  che non tiene conto dell'acconto.
* **La 7 guarda il totale del documento, non quello a pagare**: un credito riportato più grande della fattura porta sotto zero ciò che
  il cliente deve, e il documento resta una fattura. Lo zero è ammesso da entrambe le parti.
* **La 8 trova la riga cambiata dopo il ricalcolo.** Le altre confrontano riepilogo, testata e rate fra loro, e resterebbero tutte
  d'accordo su un documento vecchio. Va per codice IVA, perché uno spostamento da un codice all'altro lascia il totale com'era.

I confronti sono esatti, senza tolleranze. Nella 8 l'imponibile del riepilogo si confronta insieme al suo arrotondamento: la somma dei
due è la somma delle righe.

Un motivo già detto non si ripete: senza totali la 6 tace, senza riepiloghi tace la 8.

---

### Che cosa non guarda

**Se le righe ci sono.** Lo chiede chi chiama, con un errore suo, prima di arrivare qui.

---

### ⚠️ Che cosa oggi non copre

* **Una fattura che non si trova risulta coerente.** Per un id che non esiste, o fuori dal perimetro di chi chiama, l'elenco dei
  motivi è vuoto invece di dire che la fattura non c'è. Chi la usa deve avere già la fattura in mano: la numerazione la legge e la
  blocca prima di chiedere (FA-4).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — id della fattura mancante o non positivo.

I motivi non sono errori di questa funzione: la numerazione li solleva insieme in `E_FATTURA_NON_NUMERABILE_INCOERENTE`.

---

### Test

* `db/pgtap/vendite/test-numerazione-guard-coerenza-v1.sql` — le condizioni attraverso la numerazione, con la controprova di un
  documento coerente. Nessun test chiama la funzione da sola, e quello non prova la condizione su natura e segno.

---

{% include-markdown "signature-core.md" %}
