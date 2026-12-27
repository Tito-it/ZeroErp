## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_luogo`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.comuni](/dbzero/config/tabelle/comuni) — il codice catastale del comune
> * [config.stati](/dbzero/config/tabelle/stati) — il codice dello stato, per chi è nato all'estero
>
> Approfondimento funzioni:
>
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice intero, dai dati
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — il confronto con un codice scritto
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Dà i quattro caratteri del luogo di nascita nel codice fiscale italiano, dal dodicesimo al quindicesimo del codice.

---

### Il comune in Italia, lo stato all'estero

Chi è nato in Italia porta il codice catastale del **comune**: Roma è `H501`. Chi è nato all'estero porta il codice dello
**stato**, che comincia per `Z`: la Francia è `Z110`, qualunque sia la città.

La funzione riceve sempre un comune, e risale a provincia, regione e stato per sapere in quale dei due casi si trova.
Per questo anche i comuni esteri stanno nello stesso catalogo.

---

### Il codice che manca

Un comune assente o inesistente, o un codice che il catalogo non ha, rendono un valore assente. Il calcolo del codice lo
rifiuta, dicendo il nome del comune; il controllo di coerenza non giudica il luogo.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` — il luogo italiano e quello estero.
* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — la persona nata in Francia e il comune senza codice.

---

{% include-markdown "signature-core.md" %}
