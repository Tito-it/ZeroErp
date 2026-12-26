## 📘 Documentazione Concettuale – Funzione `script.fn_esigibilita_iva`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.regimi_fiscali](/dbzero/config/tabelle/regimi_fiscali) — il regime per cassa, come attributo
> * [config.iva](/dbzero/config/tabelle/iva) — il codice IVA: natura e aliquota dicono se c'è imposta
>
> Approfondimento funzioni:
>
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — le parti di un documento, e poi questa regola
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — le parti della fattura
> * [vendite.fn_resolve_iva_riga_it](/dbzero/vendite/funzioni/fn_resolve_iva_riga_it) — il risolutore IVA, che la chiede per parte
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove l'esigibilità entra nella riga

---

### 🎯 Scopo Principale

La regola unica dell'esigibilità IVA di una riga: immediata (`I`), differita (`D`) o scissione dei
pagamenti (`S`), insieme al flag della scissione. Decide dal regime dell'emittente, dal cliente e dal
codice IVA della riga.

Con l'IVA per cassa dell'emittente la risposta dipende da tre cose: due copie della regola
divergerebbero, per questo sta qui una volta.

---

### L'ordine delle domande

| Caso | Esigibilità | Scissione |
| --- | --- | --- |
| cliente non noto | nessuna | nessuna |
| cliente in scissione dei pagamenti | `S` | sì |
| regime dell'emittente non noto | nessuna | no |
| regime non per cassa | `I` | no |
| per cassa, cliente senza partita IVA (vuota o fatta di spazi) | `I` | no |
| per cassa, codice IVA assente o inesistente | nessuna | no |
| per cassa, codice con una natura o con aliquota zero | `I` | no |
| per cassa, riga con imposta | `D` | no |

La prima risposta che si applica vince. Con il cliente non noto la funzione dice «non lo so»:
«immediata, non scissa» sarebbe un'affermazione. La scissione prevale su tutto.

---

### ⭐ Differita solo dove c'è imposta

C'è imposta solo su un codice senza natura e con aliquota maggiore di zero. Ogni natura, dalla N1
alla N7, inversione contabile compresa, va a immediata: non c'è imposta da differire. Il regime
dell'emittente si legge come attributo (per cassa o no), mai dal suo codice.

---

### La regola deriva, non conserva

Chi la usa riscrive sempre il valore: non c'è un ramo «lascia quello che c'era». Una differita scelta
a mano, se mai servirà, avrà una colonna sua.

---

### Chi la chiama

La chiamano [fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento),
che risolve le parti di preventivi, ordini, DDT e fattura (quest'ultima attraverso
[fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura), che usano il
trigger di riga e il ricalcolo del riepilogo), e il risolutore IVA, che la chiede per ciascuna parte
della riga.

---

### ⚠️ Che cosa oggi non copre

I regimi speciali che la legge esclude dall'IVA per cassa non sono nel modello: un emittente per
cassa è trattato come tale su ogni riga.

---

### Test

* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — la matrice dei casi.

---

### Note di migrazione

* 2026-10-01 — nasce come regola unica: prima stava in due copie (il trigger di riga della fattura e
  il risolutore IVA), che coincidevano solo perché guardavano il solo cliente. Nello stesso giro la
  differita si restringe alle righe con imposta: prima andava a immediata la sola inversione
  contabile.

---

{% include-markdown "signature-core.md" %}
