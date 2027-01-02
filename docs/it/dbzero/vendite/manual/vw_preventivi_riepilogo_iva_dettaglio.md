## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_riepilogo_iva_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — il riepilogo da cui legge
> * [config.iva](/dbzero/config/tabelle/iva) — codice, descrizione e aliquota
> * [config.iva_natura](/dbzero/config/tabelle/iva_natura) — la natura
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ddt_riepilogo_iva_dettaglio) — la gemella della bolla, che invece calcola
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — chi scrive il riepilogo

---

### 🎯 Scopo Principale

Mostra il riepilogo IVA di un preventivo coi nomi leggibili: codice, descrizione e aliquota IVA, codice della natura, e il totale di ogni
riga (imponibile più imposta).

---

### ⭐ Legge un riepilogo già scritto, non lo calcola

Imponibile, imposta e arrotondamento arrivano dalla tabella così come sono. La gemella della bolla fa l'opposto: ricalcola tutto dalle righe a
ogni lettura.

⛔ **Le due viste non vanno unificate.** Il preventivo è un'offerta: una volta emesso deve continuare a dire ciò che diceva. La bolla, fino
alla fatturazione, può ancora muoversi.

Il riepilogo non resta indietro rispetto alle righe: a ogni loro modifica un trigger lo riscrive. Fuori bozza le righe sono ferme, e con loro
il riepilogo.

---

### Esigibilità, scissione e natura

Esigibilità e scissione dei pagamenti sono valori veri, calcolati col riepilogo. La natura è sempre vuota, perché la riga di preventivo non la
porta.

---

### Il perimetro

La vista applica le regole di accesso di chi la interroga, e la tabella del riepilogo ha la sua: un operatore vede i riepiloghi dei soli
preventivi delle sue aziende.

---

### ⚠️ L'ordine non è garantito a valle

La vista ordina per preventivo e per aliquota crescente, l'ordine in cui il riepilogo si legge. Un ordinamento dentro una vista però non
sopravvive a una lettura che ne chiede un altro: chi ne ha bisogno lo ripeta.

---

### ⚠️ Che cosa oggi non copre

* **L'aliquota mostrata è quella base del codice IVA.** L'imposta invece è calcolata con l'aliquota che vale per lo stato dell'azienda che
  emette. Se per quello stato il codice ha un'aliquota sua, la percentuale che si legge non è quella applicata.
* **Le righe con quantità negativa non ci sono**, perché il riepilogo non le conta (PR-1).

---

### Test

* `db/pgtap/rls/test-rls-preventivi-satelliti.sql` — il perimetro della tabella e della vista.
* `db/pgtap/vendite/test-riepilogo-iva-equivalenza-cross-doc.sql` — gli stessi valori di ordini e bolle a parità di righe.

---

{% include-markdown "signature-core.md" %}
