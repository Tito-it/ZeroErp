## 📘 Documentazione Concettuale – Funzione `script.fn_regime_fiscale_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — il regime vivo dell'emittente
> * [config.regimi_fiscali](/dbzero/config/tabelle/regimi_fiscali) — il catalogo dei regimi
>
> Approfondimento funzioni:
>
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — l'esigibilità IVA del documento
> * [vendite.fn_regime_fiscale_fattura](/dbzero/vendite/funzioni/fn_regime_fiscale_fattura) — il regime della fattura, per le sue annotazioni
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove il regime entra nella riga

---

### 🎯 Scopo Principale

Dice quale regime fiscale vale per un documento: quello congelato che il chiamante passa, se c'è,
altrimenti quello vivo dell'emittente; nessuno se non c'è né l'uno né l'altro.

---

### Una risposta sola per l'esigibilità e per le annotazioni

L'esigibilità IVA delle righe e le annotazioni della fattura fanno la stessa domanda. Se le
annotazioni leggessero il solo snapshot, una fattura senza snapshot con righe differite (calcolate
col regime vivo) non stamperebbe l'annotazione. Per questo la regola sta qui, e la chiamano
[fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) e
[fn_regime_fiscale_fattura](/dbzero/vendite/funzioni/fn_regime_fiscale_fattura).

Sta nello schema `script` perché la domanda vale per ogni documento che congela un regime, non solo
per la fattura.

---

### Dice quale regime, non che cosa significa

* Un regime congelato vuoto o fatto di spazi non è un regime: vale quello vivo.
* Un regime congelato fuori catalogo esce com'è: lo snapshot è un testo. Chi legge il catalogo dei
  regimi lo tratta come «non noto».
* La funzione legge coi diritti di chi la chiama: un emittente che chi chiama non vede dà nessun
  regime.

---

### Test

* `db/pgtap/vendite/test-annotazioni-fattura-v1.sql` — congelato, vivo e assente.

---

### Note di migrazione

* 2026-10-02 — nasce estraendo la regola che stava dentro `fn_esigibilita_iva_documento`, quando le
  annotazioni della fattura ne diventano il secondo lettore; la copia si ritira nello stesso giro.

---

{% include-markdown "signature-core.md" %}
