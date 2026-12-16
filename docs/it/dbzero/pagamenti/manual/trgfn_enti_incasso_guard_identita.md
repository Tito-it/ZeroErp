## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_enti_incasso_guard_identita`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella su cui è montata
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — le distinte che fissano il canale
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il verbo che lo fa scattare
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Se una distinta nomina il canale, in qualunque stato, **conto, centro, tipo e prestatore** non cambiano
più. Le distinte hanno preso da lui l'azienda e il centro. Prima della prima distinta si correggono.

Riscrivere lo stesso valore passa. L'errore nomina il primo campo cambiato.

⚠️ **È `SECURITY DEFINER`**: conta anche le distinte che chi scrive non vede.

---

### Codici errore

* `E_ENTE_INCASSO_IDENTITA_IMMUTABILE` (`CONFLITTO_STATO`) — il canale ha già delle distinte.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi da 13 a 18.

---

{% include-markdown "signature-core.md" %}
