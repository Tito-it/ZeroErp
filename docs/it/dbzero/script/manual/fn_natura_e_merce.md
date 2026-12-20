## 📘 Documentazione Concettuale – Funzione `script.fn_natura_e_merce`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.nature_vendita](/dbzero/config/tabelle/nature_vendita) — le nature e la loro destinazione
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_ordine](/dbzero/vendite/views/vw_preventivi_righe_smistabili_ordine) — le righe di preventivo che vanno all'ordine
>
> Approfondimento funzioni:
>
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — l'ammissione su ordine e bolla
> * [catalogo.trgfn_articoli_guard_onere_natura](/dbzero/catalogo/funzioni/trgfn_articoli_guard_onere_natura) — un articolo-onere non è merce
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — la natura congelata della riga
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — merce e oneri nell'ordine

---

### 🎯 Scopo Principale

Dice se una natura di vendita è merce, cioè una natura che va all'ordine. Vero o falso; vuoto se la
natura è vuota o non esiste, e allora decide il chiamante.

---

### ⭐ Si chiede sulla natura della riga, non sull'articolo

La domanda si fa sulla natura **congelata** della riga, quella con cui la riga è stata venduta, e
non sulla natura viva dell'articolo: un cambio in anagrafica non cambia ciò che una riga già
scritta è.

---

### Su ordine e bolla «non merce» vuol dire onere

Ordine e bolla ammettono la merce e l'articolo-onere: un'altra natura, in quei documenti, non
entra. Così chi filtra le righe d'ordine o di bolla con questa domanda separa la merce dagli oneri.
Se un giorno l'ammissione lasciasse entrare in ordine
un servizio che non è un onere, i lettori che si fidano di questa equivalenza andrebbero rivisti.

---

### Una sede per il predicato

È l'unico posto in cui «merce» si traduce in una destinazione: la usano l'ammissione degli
articoli su ordine e bolla, il guard che impedisce a un articolo-onere di essere merce, lo
smistamento delle righe di preventivo verso l'ordine e i lettori delle quantità di ordine e bolla
(evasione, residuo, spedizione, resi). Una funzione SQL in `BEGIN ATOMIC`: il database ne registra le
dipendenze, e non la lascia togliere sotto i suoi lettori.

---

### Test

* `db/pgtap/script/test-fn-natura-e-merce-v1.sql` — vero, falso e vuoto.
* `db/pgtap/script/test-ammissione-articoli-onere-righe-v1.sql` — merce e oneri su ordine e
  bolla.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — l'onere nell'evasione dell'ordine.
* `db/pgtap/vendite/test-bolla-onere-partita-reso-v1.sql` — l'onere nella bolla e nel reso.

---

### Note di migrazione

* 2026-11-03 — nasce con l'addebito del trasporto sull'ordine, per dare una sede sola al
  predicato «è merce».

---

{% include-markdown "signature-core.md" %}
