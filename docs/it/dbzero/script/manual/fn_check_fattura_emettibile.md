## 📘 Documentazione Concettuale – Funzione `script.fn_check_fattura_emettibile`

> 👀 **Vedi anche**
>
> • [vendite.trgfn_fatture_guard_stato](/dbzero/vendite/manual/trgfn_fatture_guard_stato) — il guard che la legge entrando in EMESSA
>
> • [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/manual/fn_ricalcola_riepilogo_iva_fattura) — il riepilogo che la riga senza IVA non rompe più
>
> • [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — la gemella del preventivo
>
> • [anagrafiche.fn_soggetto_da_verificare_del_billing_account](/dbzero/anagrafiche/funzioni/fn_soggetto_da_verificare_del_billing_account) — la regola del primo motivo: la porta DEFINER; il cruscotto ne legge il nucleo INVOKER, `fn_soggetto_da_verificare_del_billing_account_visibile`
>
> • [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/manual/vw_dash_competenza_gruppi) — il cruscotto dell'emissione, che annuncia il primo motivo prima del giro
>
Guide: [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) · [Fatturazione](/guide/fatturazione) · [Soggetti e ruoli](/guide/soggetti-e-ruoli-anagrafici#il-soggetto-da-verificare)

### 🎯 Scopo Principale

Elenca i **motivi per cui una fattura non si può emettere**. Non solleva e non scrive: risponde
`[]` se la fattura è emettibile, altrimenti l'elenco ordinato dei motivi. Il guard della fattura,
entrando in EMESSA, solleva il **primo**.

| # | Codice | La regola |
| --- | --- | --- |
| 1 | `E_FATTURA_SOGGETTO_DA_VERIFICARE` | il cliente del conto della fattura non porta il segno «da verificare» |
| 2 | `E_FATTURA_RIGA_IVA_MANCANTE` | ogni riga della fattura ha l'aliquota IVA |

**Il soggetto da verificare, per primo.** Un cliente nato da un'iscrizione non riceve documenti
fiscali finché un operatore non lo verifica (`anagrafiche.fn_verifica_soggetto`). Il motivo dice se
la fattura può andare **a lui**, quindi viene prima delle righe. La regola sta in un building
block, `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, letto sul conto della fattura
(il padre del conto della riga, quando c'è). Il cancello entra dalla porta DEFINER, che vede ogni
conto; il cruscotto dell'emissione, `vendite.vw_dash_competenza_gruppi`, legge la stessa regola dal
suo nucleo INVOKER (`…_visibile`), col perimetro di chi guarda, per annunciarla sulla riga del gruppo
**prima** del giro. Il
messaggio dice la fattura e il nome del cliente; nel dettaglio ci sono il soggetto e il conto.

**L'aliquota su ogni riga.** Il riepilogo IVA della fattura le aggrega **tutte**, e la fattura
elettronica vuole l'aliquota su ogni linea. La regola ha lo stesso perimetro di chi la consuma.
Il caso tipico: un articolo senza IVA in anagrafica, su una fornitura che non indica un tipo
d'uso; il risolutore dell'IVA risponde «nessuno sa dirlo» (`origine = 'ASSENTE'`) e la riga nasce
senza codice. In bozza è legittimo; all'emissione no. Il messaggio dice la fattura (il numero, o
l'id se è ancora in bozza), il numero della riga e la sua descrizione; nel dettaglio ci sono anche
l'id della riga e l'articolo, per chi corregge. Questo motivo il cruscotto **non** lo annuncia: sta
sulle righe della fattura, che prima del giro non esistono.

---

### La storia

Il 29 agosto 2026 Tid ha deciso per DDT, ordini e preventivi: **la bozza resta libera, il
cancello sta all'emissione**, e la guardia nel riepilogo entra solo insieme al cancello. Sulla
fattura era stato rinviato, e il 22 ottobre 2026 (D-3) è stato completato con questa check.
Il 4 dicembre 2026 è arrivato, primo, il soggetto da verificare, con l'iscrizione da sé dei
clienti; dall'8 dicembre 2026 il cruscotto dell'emissione lo annuncia prima del giro.

---

### 🧪 Il presidio

`db/pgtap/vendite/test-fattura-cancello-iva-v1.sql` (la riga senza IVA),
`db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (il soggetto da verificare) e, per
l'annuncio del cruscotto, `db/pgtap/vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.sql`.

---
{% include-markdown "signature-core.md" %}
