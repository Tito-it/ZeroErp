## 📘 Documentazione Concettuale – Funzione `vendite.fn_parametri_importo_riga()`

> **Ultimo aggiornamento**: 28 novembre 2026
>
> 👀 **Vedi anche**
>
> [vendite.articolo_regole_fatturazione](/dbzero/vendite/tabelle/articolo_regole_fatturazione)
> [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility)
> [vendite.trgfn_fatture_righe_importo](/dbzero/vendite/funzioni/trgfn_fatture_righe_importo)

### 🎯 Scopo

(21-10-2026 — brief `brief-db-modelli-documento-standard`, §10.7 R-3)

Dice con quanti decimali e con quale metodo si arrotonda l'**importo di una riga** di fattura. È il
punto unico: lo legge il trigger delle righe, e lo legge il backend quando raggruppa le attività
fatturabili.

### Da dove vengono i parametri

1. la **regola dell'articolo** (`articolo_regole_fatturazione`), se l'articolo ne ha una;
2. altrimenti i **parametri effettivi dell'azienda per l'utility della fattura**
   (`anagrafiche.fn_parametri_importo_utility`): la sua riga per l'utility, poi per il metodo la
   sua policy generale, poi il valore di sistema dell'utility.

I parametri dell'azienda si chiedono **solo quando servono**: con la regola dell'articolo l'azienda
non si guarda, e un'azienda sconosciuta non ferma la riga.

La riga e il totale della fattura seguono così la stessa catena.

### Righe

Sempre una. I due valori sono `NULL` quando l'articolo non ha regole **e** manca l'utility oppure
l'azienda: chi la legge decide. Il trigger delle righe solleva `E_CONFIG_MANCANTE`, come il
ricalcolo dei totali per una fattura senza utility; il backend dà lo stesso codice alla sola
attività.

| La regola dell'articolo | L'azienda | Risposta |
| --- | --- | --- |
| c'è | qualunque, anche `NULL` | i valori della regola |
| non c'è | un'azienda | i suoi parametri per l'utility |
| non c'è | `NULL` | `NULL`: «non lo so» |
| non c'è | un ruolo che non è un'azienda | `E_PARAMETRO_INVALIDO`, dalla funzione dell'azienda |

⭐ L'azienda `NULL` non è un errore del chiamante: è la risposta di
`vendite.fn_resolve_registro_documento` quando il billing account della riga non è visibile a chi
legge. Il gruppo delle attività fatturabili la passa così, e una riga sola non ferma la lettura di
tutto il gruppo. Un ruolo che non è un'azienda, invece, è un errore, e il rifiuto resta.

⚠️ La scelta «chiedo l'azienda solo se serve» sta in un `COALESCE`, non in un filtro su un join:
la funzione si espande dentro chi la chiama, e un filtro non impedirebbe la chiamata.

### Test

* `db/pgtap/vendite/test-parametri-importo-utility-v1.sql` — la riga senza regole prende i parametri
  dell'azienda (11) e senza utility si ferma (12); i quattro casi della tabella sopra (21-24).

### Note di migrazione

* 2026-11-28 — la riga chiede l'azienda solo quando serve: prima la chiamava sempre, e dal rifiuto
  dell'azienda `NULL` la lettura del gruppo delle attività fatturabili si fermava anche sugli
  articoli con la regola.

Prima il default era il letterale `2 / HALF_UP`, scritto nel trigger delle righe e di nuovo nel
backend (`_GROUP_ATTIVITA_SELECT` di `pipeline_repository`).
