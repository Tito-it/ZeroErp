## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_riga_qta_riconsegna`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — le righe rese
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — ciò che non tornerà al cliente
>
> Approfondimento viste:
>
> * [vendite.vw_resi_righe_effettive](/dbzero/vendite/views/vw_resi_righe_effettive) — i resi che contano
> * [vendite.vw_dash_fatturazione_ordini](/dbzero/vendite/views/vw_dash_fatturazione_ordini) — il valore ancora da spedire
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_ha_residuo_evasione](/dbzero/vendite/funzioni/fn_ordine_ha_residuo_evasione) — decide lo stato dell'ordine
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — decide quanto si può evadere
> * [vendite.fn_situazione_merce_ordine](/dbzero/vendite/funzioni/fn_situazione_merce_ordine) — mostra quanto resta da spedire
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — il conto che questa funzione non deve toccare

---

### 🎯 Scopo Principale

Dice quanta merce di una riga d'ordine è tornata indietro e va rispedita: la parte che un reso riapre nel residuo dell'ordine, in unità base.

Zero se non ci sono resi da rispedire.

---

### Che cosa conta

Le righe di reso che riguardano quella riga d'ordine, quando:

* la merce è rientrata davvero, cioè il reso è confermato e la riga è attiva;
* il tipo di reso **riapre il residuo**: il cliente aspetta che la merce torni. Un reso che si accredita e basta non riapre niente.

Da ciascuna si toglie la quota a cui si è rinunciato, e mai sotto zero.

---

### ⭐ La quota rinunciata non è più da evadere

Merce che **non tornerà al cliente** non deve tenere l'ordine aperto per sempre. Togliendola qui il residuo si chiude, e l'ordine passa a `EVASO`: è ciò che rende utile la chiusura di una riconsegna.

⚠️ **Si tolgono solo le rinunce, non le riconsegne.** Quelle sono già contate come evase, con il legame della nuova bolla: toglierle di nuovo le conterebbe due volte.

---

### ⛔ La sottrazione sta qui, e non nella vista dei resi

La vista dei resi effettivi potrebbe esporre la quota già netta, ma non la legge solo questa funzione: la legge anche la partita di merce, che somma i resi **di ogni tipo**.

```text
tenuti = consegnati − resi        differenza = tenuti − fatturati
da accreditare = differenza sotto zero
```

Togliendo le rinunce là, i resi scenderebbero, i tenuti salirebbero, e la riga uscirebbe dalla coda degli accrediti: **l'accredito dovuto al cliente sparirebbe in silenzio**. Sottraendo qui, l'ordine si chiude e l'accredito resta intatto.

---

### Una fonte sola per chi chiede il residuo

La usano la domanda «l'ordine è evaso?», il controllo «posso evadere ancora?», il pannello della merce e il valore da spedire nel cruscotto. Devono dire la stessa cosa.

Senza questo addendo nel controllo sui legami, per esempio, la rispedizione di un reso sarebbe rifiutata (`E_QTA_SUPERA_RESIDUO`): il residuo si è riaperto, ma il controllo non lo saprebbe. Chi cambia la regola del reso la cambia qui.

⚠️ Il residuo mostrato riga per riga sull'ordine, e quello che entra in una bolla generata dall'ordine, **non** la usano: lì conta solo ordinato meno evaso. La merce resa si rispedisce con il suo verbo, dal reso.

---

### Codici errore

* `E_VALIDAZIONE` — riga mancante o non positiva.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — la rinuncia chiude l'ordine e lascia l'accredito.
* `db/pgtap/vendite/test-resi-motore-v1.sql` — il residuo che si riapre e si richiude.
* `db/pgtap/vendite/test-vw-dash-fatturazione-ordini-residuo-v1.sql` — il valore da spedire.

---

### Note di migrazione

* 2026-07-13 — nasce come sede unica dell'addendo.
* 2026-07-26 — sottrae le rinunce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
