## 📘 Documentazione Concettuale – Funzione `vendite.fn_prezzo_listino_a_periodicita(...)`

> **Ultimo aggiornamento**: 16 dicembre 2026

> 👀 **Vedi anche**
>
> [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/manual/fn_listino_periodicita_articolo) ·
> [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/manual/fn_resolve_prezzo_listino_v2_esito) ·
> [Guida dei contratti §4-bis.3](/guide/gestione-contratti#4-bis3-il-canone)

### 🎯 Scopo

**Il prezzo di una voce di listino, portato al periodo della riga che la prende.** Il prezzo a listino
vale per il periodo scritto sul listino. Il contratto (o l'offerta) può pagare la stessa voce con un
altro ritmo, e vale il suo: il prezzo si converte.

```text
prezzo × mesi della riga / mesi del listino
```

| Listino | Riga | Prezzo della riga |
| --- | --- | --- |
| 10 al mese | trimestrale | 30 a trimestre |
| 30 a trimestre | mensile | 10 al mese |
| 1200 all'anno | mensile | 100 al mese |

### Quando il prezzo resta com'è

* le due periodicità coincidono, o una manca (il listino può non dirla, fuori dalle quote fisse);
* la riga non è a canone;
* la quantità è a **durata**: i mesi o i giorni del periodo sono già nella quantità;
* l'unità dell'articolo sono le **ore**: il prezzo è all'ora, e la riga dice quante ore ci sono nel suo
  periodo (il pacchetto di ore).

### Chi la legge

| Chi | Per che cosa |
| --- | --- |
| [`vendite.fn_resolve_prezzo_listino_v2_esito`](/dbzero/vendite/manual/fn_resolve_prezzo_listino_v2_esito) | il prezzo dell'ADESIONE, quando il contratto è esplicito |
| [`vendite.fn_contratto_kit_componenti`](/dbzero/vendite/manual/fn_contratto_kit_componenti) | i componenti di un kit aderito: convertito ciascuno, è convertita la somma |
| [`vendite.fn_documento_righe_preview`](/dbzero/vendite/manual/fn_documento_righe_preview) | il prezzo mostrato e stampato su contratto e offerta |

### Regole

* Arrotonda a 10 decimali, la scala dei prezzi. L'importo della riga si arrotonda in fattura: 100
  all'anno pagati al mese fanno dodici righe da 8,33, cioè 99,96.
* OVERRIDE e AGGIUNTA non passano di qui: il loro prezzo è scritto per il periodo della riga.
* `STABLE`, `SECURITY INVOKER`.

### 🧪 Il presidio

`db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql`.

---

{% include-markdown "signature-core.md" %}
