## 📘 Documentazione Concettuale – Funzione `vendite.fn_prezzo_listino_a_periodicita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.periodicita](/dbzero/config/tabelle/periodicita) — quanti mesi vale ogni periodicità
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_periodicita_articolo](/dbzero/vendite/funzioni/fn_listino_periodicita_articolo) — la periodicità del listino, kit compreso
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il prezzo dell'adesione, quando il contratto è indicato
> * [vendite.fn_contratto_kit_componenti](/dbzero/vendite/funzioni/fn_contratto_kit_componenti) — i componenti di un kit aderito
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — il prezzo mostrato e stampato su contratto e offerta
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti#4-bis3-il-canone) — il canone

---

### 🎯 Scopo Principale

Porta il prezzo di una voce di listino al periodo della riga di contratto o di offerta che la prende.

Il prezzo a listino vale per il periodo scritto sul listino. Il contratto può pagare la stessa voce con un altro ritmo, e vale il suo: il prezzo si
converte.

---

### La proporzione è sui mesi

Il prezzo si moltiplica per i mesi della riga e si divide per i mesi del listino.

| Listino | Riga | Prezzo della riga |
| --- | --- | --- |
| 10 al mese | trimestrale | 30 a trimestre |
| 30 a trimestre | mensile | 10 al mese |
| 1200 all'anno | mensile | 100 al mese |

Il risultato ha dieci decimali, la scala dei prezzi di listino. L'importo si arrotonda solo in fattura: 100 all'anno pagati al mese fanno dodici
righe da 8,33, cioè 99,96.

---

### Quando il prezzo resta com'è

* Le due periodicità coincidono, o una manca: fuori dalle quote fisse il listino può non dirla.
* La riga non è a canone.
* La quantità è a **durata**: i mesi o i giorni del periodo sono già nella quantità, e convertire il prezzo li conterebbe due volte.
* L'unità dell'articolo è di tempo ma non si conta dal calendario, come le **ore**: il prezzo è all'ora, e la riga dice quante ore ci sono nel suo
  periodo (il pacchetto di ore).

---

### Chi non passa di qui

* **OVERRIDE e AGGIUNTA**: il loro prezzo è scritto già per il periodo della riga.
* Un **kit** si converte componente per componente: convertito ciascuno, è convertita la somma.

---

### Test

* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — la conversione nei due versi, la periodicità che manca, le ore, la durata, il kit. Non
  nomina la funzione: la prova dagli addebiti.

---

{% include-markdown "signature-core.md" %}
