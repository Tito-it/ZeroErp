## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_guard_argomenti`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard che riceve questi argomenti
> * [script.fn_sorgente_guard_montaggi](/dbzero/script/funzioni/fn_sorgente_guard_montaggi) — chi monta il guard, e con quali argomenti
> * [dbops.fn_trigger_argomenti](/dbzero/dbops/funzioni/fn_trigger_argomenti) — gli argomenti di un trigger letti dal catalogo
>
> Guide:
>
> * [Sorgente polimorfa — da quale documento nasce una riga](/guide/sorgente-polimorfa) — la provenienza e il suo guard

---

### 🎯 Scopo Principale

Interpreta gli argomenti con cui una tabella monta il guard della provenienza: quanto dev'essere precisa la provenienza e che cosa succede se l'origine si cancella.

---

### I due argomenti

* **Il livello minimo**: `DOCUMENTO`, `RIGA` o `DETTAGLIO`. Senza argomento vale `DOCUMENTO`.
* **L'azione alla cancellazione**: `BLOCCA` impedisce di cancellare l'origine finché qualcuno la cita, `CANCELLA` porta via
  anche chi la cita. Senza argomento vale `BLOCCA`, la scelta prudente.

Maiuscole e spazi ai bordi non contano.

---

### ⭐ Una grammatica sola per due lettori

Gli argomenti li legge il trigger mentre lavora, e li legge dal catalogo chi vuole sapere come sono montati i guard. Se
ciascuno li interpretasse da sé, il censimento potrebbe descrivere una regola diversa da quella applicata.

La funzione non solleva: su un valore fuori elenco, o su più di due argomenti, dice che il montaggio non è valido. L'errore
lo dà il guard.

---

### Test

* `db/pgtap/script/test-guard-sorgente-v1.sql` — i valori sottintesi, le maiuscole, i valori fuori elenco e gli
  argomenti di troppo.

---

{% include-markdown "signature-core.md" %}
