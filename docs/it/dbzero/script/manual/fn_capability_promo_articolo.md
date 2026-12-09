## 📘 Documentazione Concettuale – Funzione `script.fn_capability_promo_articolo`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.promo_articoli](/dbzero/vendite/tabelle/promo_articoli) — la promo di cui dice le capability
>
> Approfondimento funzioni:
>
> * [vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali) — la regola del tempo, che legge
> * [vendite.trgfn_promo_articoli_guard_campi_fermi](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_campi_fermi) — il guard dei campi fermi, che legge la stessa regola
> * [vendite.trgfn_promo_articoli_guard_data_driven](/dbzero/vendite/funzioni/trgfn_promo_articoli_guard_data_driven) — il guard delle date nel passato, che legge la stessa regola
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — una capability con le azioni di stato, per confronto
>
> Linee guida:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.2, il predicato della capability è quello del guard

---

### 🎯 Scopo Principale

Dice al dettaglio di una promo articolo **che cosa il form può proporre**: lo stato temporale della promo, se si
modifica e perché no, quali colonne sono ferme e da quale data si possono scrivere inizio e fine. Il backend la
passa al form intatta.

La regola non sta qui: la dice
[vendite.fn_promo_vincoli_temporali](/dbzero/vendite/funzioni/fn_promo_vincoli_temporali), la stessa sede che
leggono i due guard della promo. Il form propone ciò che il guard accetta, e una regola cambiata cambia insieme il
form e il guard.

Una promo non ha uno stato scritto né azioni di cambio di stato: lo stato lo dicono le date. Per questo la
funzione si chiama `fn_capability_*` e non `fn_available_actions_*`, e la risposta non porta un elenco di azioni.

---

### Che cosa rende

Un oggetto con sei chiavi, stabili perché il form le legge:

| Chiave | Che cosa dice |
| --- | --- |
| `stato_temporale` | `FUTURA`, `INIZIATA` o `SCADUTA` |
| `can_update` | se la promo si modifica: no solo da scaduta |
| `can_update_reason` | il motivo quando non si modifica: `PROMO_SCADUTA_IMMUTABILE` |
| `non_editable_fields` | le colonne ferme, nell'ordine della regola |
| `min_valido_dal` | da quale giorno si può scrivere l'inizio; vuoto quando l'inizio è fermo |
| `min_valido_al` | da quale giorno si può scrivere la fine; vuoto quando la fine è ferma |

Gli stati, le colonne ferme di ciascuno e le date minime sono descritti nella pagina della regola. Se la promo non
esiste la risposta è vuota (`NULL`), e il backend risponde che non c'è.

Lo stato si calcola sulle date salvate della promo: sono le stesse da cui il guard lo calcolerà alla prossima
scrittura, quindi la capability e il guard rispondono allo stesso modo.

---

### Test

* `db/pgtap/vendite/test-promo-vincoli-temporali-v1.sql` — su una promo costruita in ogni stato la capability
  rende la risposta di sempre, chiave per chiave, e le colonne ferme della regola; una promo che non esiste rende
  `NULL`; la capability chiama la regola.

---

### Note di migrazione

* 2026-12-08 — lo stato, le colonne ferme e le date minime si leggono da `vendite.fn_promo_vincoli_temporali`;
  prima erano una copia, nel corpo, della regola dei due guard. Firma e risposta invariate.
* 2026-04-30 — nasce per il dettaglio della promo nel frontend delle vendite.

---

{% include-markdown "signature-core.md" %}
