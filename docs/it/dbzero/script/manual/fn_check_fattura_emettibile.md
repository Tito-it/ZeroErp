## 📘 Documentazione Concettuale – Funzione `script.fn_check_fattura_emettibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe su cui si guarda l'aliquota (motivo 2)
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — il cruscotto dell'emissione, che annuncia il motivo 1 prima del giro
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_guard_stato](/dbzero/vendite/funzioni/trgfn_fatture_guard_stato) — il guard che la chiama entrando in `EMESSA` e solleva il primo motivo
> * [anagrafiche.fn_soggetto_da_verificare_del_billing_account](/dbzero/anagrafiche/funzioni/fn_soggetto_da_verificare_del_billing_account) — la regola del motivo 1
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — il riepilogo IVA, che aggrega tutte le righe
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — la gemella del preventivo
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — perché una riga può nascere senza aliquota
> * [Fatturazione](/guide/fatturazione) — l'emissione nel giro dei lotti
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-soggetto-da-verificare) — il soggetto da verificare

---

### 🎯 Scopo Principale

Elenca i motivi per cui una fattura non si può emettere; se la fattura è emettibile, risponde con un elenco vuoto.

La chiama il guard di stato della fattura entrando in `EMESSA`, che solleva il primo motivo. La funzione non scrive e
non solleva errori di dominio; di una fattura che non esiste risponde con l'elenco vuoto e lascia decidere al chiamante.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `SOGGETTO_DA_VERIFICARE` | `E_FATTURA_SOGGETTO_DA_VERIFICARE` | il cliente del conto della fattura porta ancora il segno «da verificare» |
| 2 | `RIGA_SENZA_ALIQUOTA` | `E_FATTURA_RIGA_IVA_MANCANTE` | almeno una riga della fattura non ha l'aliquota IVA |

Ogni motivo porta i `valori` della frase: il numero della fattura (o il suo id, se non è ancora numerata) e il nome del
cliente nel primo; il numero della fattura, il numero della riga e la sua descrizione nel secondo. Il dettaglio porta
gli id per chi corregge: soggetto e conto nel primo; riga, numero di riga, articolo e descrizione nel secondo.

I motivi non portano una `reason_key`: oggi li legge solo il guard, che solleva il codice, e nessun pulsante ne mostra
il testo.

---

### Il soggetto da verificare, per primo

Un cliente nato da un'iscrizione non riceve documenti fiscali finché un operatore non lo verifica. Il motivo dice se la
fattura può andare **a lui**, quindi viene prima delle righe.

La regola sta in un building block, `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, letto sul conto della
fattura. La check entra dalla sua porta DEFINER, che vede ogni conto. Il cruscotto dell'emissione legge la stessa regola
dal suo nucleo INVOKER, `anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`, col perimetro di chi
guarda, per annunciarla sulla riga del gruppo prima del giro.

---

### L'aliquota su ogni riga

Il riepilogo IVA della fattura aggrega tutte le righe, senza filtri, e la fattura elettronica vuole l'aliquota su ogni
linea: la regola ha lo stesso perimetro di chi la consuma.

Il caso tipico è un articolo senza IVA in anagrafica, su una fornitura che non indica un tipo d'uso: il risolutore
dell'IVA risponde che nessuno sa dirlo, e la riga nasce senza aliquota. In bozza è legittimo; all'emissione no. Il
motivo nomina sempre la stessa riga, la prima per numero.

Questo motivo il cruscotto non lo annuncia: sta sulle righe della fattura, che prima del giro non esistono.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — fattura assente o non positiva.
* `E_FATTURA_SOGGETTO_DA_VERIFICARE`, `E_FATTURA_RIGA_IVA_MANCANTE` — non li solleva: sono i codici che porta nei
  motivi.

---

### Test

* `test-fattura-cancello-iva-v1.sql` — la riga senza aliquota.
* `test-soggetto-da-verificare-v1.sql` — il soggetto da verificare.
* `test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.sql` — l'annuncio del cruscotto.
* `test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo.

---

### Note di migrazione

* 2026-08-29 — per DDT, ordini e preventivi si decide che la bozza resta libera e il cancello sta all'emissione; sulla
  fattura il cancello è rinviato.
* 2026-10-22 — nasce con il motivo della riga senza aliquota.
* 2026-12-04 — entra, primo, il motivo del soggetto da verificare, con l'iscrizione dei clienti.
* 2026-12-08 — il cruscotto dell'emissione annuncia il soggetto da verificare prima del giro.

---

{% include-markdown "signature-core.md" %}
