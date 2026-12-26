## 📘 Documentazione Concettuale – Funzione `vendite.fn_tipo_eccezione_porta_prezzo`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — il tipo di eccezione sulla riga di contratto
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — lo stesso tipo sull'offerta
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_componenti_guard_riga_con_prezzo](/dbzero/vendite/funzioni/trgfn_componenti_guard_riga_con_prezzo) — rifiuta i componenti dove la risposta è no
> * [script.fn_check_offerta_kit_con_componenti](/dbzero/script/funzioni/fn_check_offerta_kit_con_componenti) — pretende i componenti dove la risposta è sì

---

### 🎯 Scopo Principale

Dice se una riga di contratto o di offerta, dato il suo tipo di eccezione, porta un prezzo scritto sulla riga.

---

### La risposta

| Tipo | Porta un prezzo proprio | Perché |
| --- | --- | --- |
| `OVERRIDE` | sì | il prezzo forzato è sulla riga |
| `AGGIUNTA` | sì | l'articolo non viene dal listino |
| `ADESIONE` | no | il prezzo è quello del listino |
| `ESCLUSIONE` | no | l'articolo non si vende |

Un tipo nuovo risponde no finché non lo si aggiunge qui. Con un tipo vuoto la risposta è vuota.

---

### ⭐ Perché decide anche i componenti

Il prezzo di un kit sul documento è la somma dei suoi componenti. Dove un prezzo proprio non c'è, i componenti non
hanno niente da comporre: per questo la stessa domanda serve al guard dei componenti, ai due init che li creano e al
controllo dell'emissione dell'offerta.

I vincoli `chk_contrighe_prezzo_per_tipo_eccezione` e `chk_offerte_eccezioni_prezzo_per_tipo_eccezione` tengono lo
stesso elenco come rete.

---

### Test

* `db/pgtap/vendite/test-righe-e-kit-articolo-e-legame-v1.sql` — la funzione e i due vincoli danno la stessa risposta,
  tipo per tipo.

---

{% include-markdown "signature-core.md" %}
