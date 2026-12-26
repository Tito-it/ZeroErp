## 📘 Documentazione Concettuale – Funzione `vendite.fn_fatture_da_conservare`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — quali fatture ha liberato un recupero
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) · [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) · [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — i tre verbi del reset
> * [script.fn_check_lotto_fatture_demolibili](/dbzero/script/funzioni/fn_check_lotto_fatture_demolibili) · [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — le check, che per queste fatture non si fermano
> * [vendite.fn_fatture_legami](/dbzero/vendite/funzioni/fn_fatture_legami) — i legami che questa funzione legge
> * [documenti.fn_documento_generato_superato](/dbzero/documenti/funzioni/fn_documento_generato_superato) — dice se un PDF è superato
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il recupero dei numeri e le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

Fra le fatture che si stanno per disfare, dice quali vanno **svuotate e conservate** invece che cancellate. Risponde con
gli id, o con un elenco vuoto.

Sono le fatture passate da un recupero dei numeri e già stampate: il PDF è la traccia di un documento che può essere già
uscito, e finché c'è la fattura non si cancella.

La leggono sia le check sia i verbi del reset. Così il pulsante e ciò che il verbo fa davvero non possono dire due cose
diverse.

---

### Quando una fattura si conserva

Tutte queste condizioni insieme:

* un recupero dei numeri l'ha liberata;
* la pulizia si fermerebbe su almeno un suo PDF, **e su nient'altro**;
* ogni suo PDF è superato.

Basta un incasso, un consumo di plafond, una stampa nuova non superata, o il numero, e la fattura non è nell'elenco: la
porta resta chiusa col suo motivo.

Una fattura recuperata ma mai stampata non è nell'elenco nemmeno lei: niente la ferma, e si cancella come le altre.

---

### ⚠️ Il gruppo è quello che si disfa insieme

Una nota di credito nello stesso gruppo della sua fattura non la ferma, perché le due si disfano insieme; fuori dal
gruppo la ferma. Per questo l'annullo e il ritorno in bozza passano tutte le fatture del lotto, e «togli la fattura»
passa quella sola. Un gruppo più largo del vero nasconderebbe un fermo.

---

### Che cosa succede dopo

| Verbo | La fattura conservata |
| --- | --- |
| annulla il lotto | si svuota ed **esce** dal lotto: un lotto annullato è vuoto |
| riporta in lavorazione | si svuota e **resta** nel lotto: la rigenerazione la riempie |
| togli la fattura | si svuota ed **esce** dal lotto |

---

### Test

* `vendite/test-annulla-lotto-dopo-recupero-v1.sql` — le tre porte, con una stampa valida, un consumo di plafond e una
  nota di credito.

---

{% include-markdown "signature-core.md" %}
