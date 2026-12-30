## 📘 Documentazione Concettuale – Funzione `script.fn_motivo_stampa_non_spedibile`

> **Ultimo aggiornamento**: 30 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [documenti.fn_documento_generato_superato](/dbzero/documenti/funzioni/fn_documento_generato_superato) — la stampa superata
> * [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — la fattura inviata allo SDI
> * [script.fn_check_invia_email_documento](/dbzero/script/funzioni/fn_check_invia_email_documento) — la chiama per il gesto «Invia per email»
> * [config.fn_check_email_allegato_documento](/dbzero/config/funzioni/fn_check_email_allegato_documento) — la chiama per l'allegato e per la conferma
> * [shop.fn_ordine_pdf](/dbzero/shop/funzioni/fn_ordine_pdf), [shop.fn_fattura_pdf](/dbzero/shop/funzioni/fn_fattura_pdf) — il PDF che il cliente scarica dall'area clienti esce con la stessa regola
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — quando un documento non si può spedire
> * [Documenti e stampe](/guide/documenti-e-stampe)

---

### 🎯 Scopo Principale

Dice perché una stampa non si spedisce per email **per ciò che la stampa è**. È la sede unica di questi due motivi:
le due check della mail di un documento li chiedono qui.

La stessa regola decide quale stampa il cliente **scarica** dall'area clienti (`shop.fn_stampa_scaricabile`): una
stampa che non si spedisce non si scarica nemmeno.

---

### I motivi, nell'ordine

1. **Superata** (`E_EMAIL_DOCUMENTO_SUPERATO`): la stampa porta un dato che il documento non ha più. Non si spedirà
   mai: il documento si stampa di nuovo.
2. **Fattura non ancora inviata allo SDI** (`E_EMAIL_FATTURA_NON_INVIATA_SDI`): la stampa è di una fattura che lo SDI
   non ha ancora ricevuto. Finché il suo numero si può liberare, il PDF che lo porta non esce dall'azienda. Vale solo
   per le stampe delle fatture.

Il superato viene prima: su una stampa superata «aspetta l'invio allo SDI» sarebbe il consiglio sbagliato.

Il valore della frase è il titolo del documento.

---

### ⭐ Tre strade, una regola

Una stampa entra in una mail da tre strade: il gesto «Invia per email» sulla sua riga, l'allegato aggiunto a una
bozza, e la conferma di una bozza aperta prima. Le prime due hanno una check ciascuna, la terza passa dalla seconda.
I motivi di chi guarda e della mail (l'azienda, la controparte, il file che manca) restano delle due check; ciò che
riguarda la stampa sta qui, una volta sola.

---

### Che cosa restituisce

Niente, se la stampa si può spedire, se non esiste o se chi chiama non la vede. Altrimenti un motivo solo.

Legge coi diritti di chi la chiama: dal gesto vede ciò che vede l'operatore; dal guard degli allegati, che decide
coi diritti del proprietario, vede tutto.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — manca il documento.
* `E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI` non li solleva: sono i codici dei motivi che
  compone.

---

### Test

* `db/pgtap/documenti/test-stampa-non-spedibile-v1.sql` — i due motivi, l'ordine, le tre strade.

---

### Note di migrazione

* 2026-12-24 — nasce.

---

{% include-markdown "signature-core.md" %}
