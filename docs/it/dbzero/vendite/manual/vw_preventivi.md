## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella che avvolge
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — quale stato è un annullo
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_lista](/dbzero/vendite/views/vw_preventivi_lista) — la lista, che riusa questi flag
> * [vendite.vw_dash_fatturazione_preventivi](/dbzero/vendite/views/vw_dash_fatturazione_preventivi) — il cruscotto, sulle sole revisioni valide
>
> Approfondimento funzioni:
>
> * [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo) — la revisione nuova
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — le revisioni

---

### 🎯 Scopo Principale

È la testata del preventivo con in più quattro colonne calcolate, che dicono a che punto è la revisione rispetto alle altre dello stesso
numero.

Si usa ogni volta che serve sapere se una revisione è quella buona.

---

### Tre domande diverse

Una revisione può non essere quella buona per due ragioni che non c'entrano l'una con l'altra: qualcuno l'ha **rimpiazzata**, o è stata
**annullata**.

| Colonna | Che cosa chiede | Quando è vera |
| --- | --- | --- |
| `is_superata` | l'hanno rimpiazzata? | c'è una revisione più alta dello stesso numero, **non** annullata |
| `is_abortito` | è stata annullata? | il suo stato è un annullo |
| `has_next_revisione` | qualcuno ha provato a revisionarla? | c'è una revisione più alta, in **qualunque** stato |

`is_attiva` mette insieme le prime due: né annullata né superata.

---

### ⭐ Quale colonna usare

| Che cosa si vuole | Colonna |
| --- | --- |
| solo l'ultima revisione di ogni numero (le liste) | `is_superata` falsa |
| il documento vivo e corrente (cruscotti, conti) | `is_attiva` vera |
| sapere se c'è stata una revisione, anche fallita | `has_next_revisione` |

⚠️ **Non si usa `is_attiva` per dire «ultima revisione».** Nasconde anche gli annullati, che non sono revisioni vecchie: in una lista il filtro
«Annullato» non troverebbe mai niente. E una schermata che la legge come «superata» direbbe il falso su un annullato che nessuno ha
rimpiazzato.

---

### ⭐ Una revisione annullata non rimpiazza nessuno

È ciò che regge il caso «ho sbagliato a revisionare, annullo e torno al preventivo di prima»:

| Caso | `has_next_revisione` della 0 | `is_superata` della 0 | `is_attiva` della 0 |
| --- | --- | --- | --- |
| rev 0 emessa, rev 1 in bozza | sì | sì | no |
| rev 0 emessa, rev 1 annullata | sì | **no** | **sì** |

Solo l'annullo ha questo effetto. Una revisione rifiutata o scaduta chiude la trattativa del numero, non solo la revisione: continua a
superare la precedente.

---

### Al più una revisione attiva per numero

Lo garantisce il modo in cui si calcola: due revisioni vive dello stesso numero non possono essere tutte e due non superate. Il controllo
sul **proprio** stato serve quando quella annullata è in cima: senza, guarderebbe solo verso l'alto e si direbbe attiva.

Se tutte le revisioni di un numero sono annullate, nessuna è attiva.

---

### ⭐ Calcolata, non scritta

Un flag sulla tabella andrebbe riallineato a ogni cambio di stato, e prima o poi si scollerebbe: annullata la revisione nuova, la precedente
resterebbe marcata come non attiva e sparirebbe dalla lista. Calcolandola non c'è niente da riallineare.

Per la stessa ragione `is_attiva` è composta dalle altre due colonne, e non riscritta a parte.

---

### Per scrivere si usa la tabella

Inserimenti e modifiche vanno su `vendite.preventivi`. La vista applica il perimetro di chi la interroga.

---

### ⚠️ Che cosa oggi non copre

* **Nessun guard del database legge questi flag.** Dicono quale revisione è quella valida, ma non impediscono di agire sull'altra: una
  revisione superata si può ancora accettare, smistare e revisionare (PR-4).

---

### Test

* `db/pgtap/vendite/test-vw-preventivi-superata-vs-abortito-v1.sql` — i quattro flag nei casi limite, e gli stessi valori nella lista.
* `db/pgtap/vendite/test-vw-dash-preventivi-revisione-attiva.sql` — il cruscotto sulla sola revisione attiva.
* `db/pgtap/rls/test-rls-viste-security-invoker.sql` — il perimetro di chi legge.

---

### Note di migrazione

* 2026-05-15 — nasce al posto del flag persistito sulla tabella.
* 2026-08-28 — le due domande diventano due colonne: prima c'era solo `is_attiva`, che le univa.

---

{% include-markdown "signature-core.md" %}
