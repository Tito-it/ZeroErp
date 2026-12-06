## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — il titolo su cui è montata, e la colonna del plafond usato
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro di cui il plafond usato è la somma
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_accumulatore) — l'unico che scrive la colonna, e che passa
> * [anagrafiche.fn_annulla_movimento_titolo_iva](/dbzero/anagrafiche/funzioni/fn_annulla_movimento_titolo_iva) — l'annullo di una forzatura sbagliata

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato` tiene il plafond usato di un titolo IVA
(`imponibile_utilizzato`) uguale alla somma del registro dei movimenti: un valore scritto che cambia e non è quella
somma si rifiuta. Alla nascita del titolo la somma è zero.

---

### ⭐ La regola è il significato della colonna, non chi la scrive

Il plafond usato è memorizzato perché è la somma del registro, e l'accumulatore lo riallinea dopo ogni movimento.
Ma un aggiornamento diretto del titolo poteva scriverci un altro numero, che restava fino al movimento successivo;
e quel numero lo leggono il consumo, per la capienza, e la lista dei titoli sfondati.

Il guard non chiede chi scrive: chiede se il valore è la somma. L'accumulatore scrive proprio la somma, quindi passa;
ogni altro valore si ferma. Un divieto di scrivere la colonna fermerebbe anche l'accumulatore.

---

### Quando scatta

* **Alla nascita del titolo**: la colonna c'è sempre, e deve valere zero.
* **Quando un aggiornamento nomina la colonna**. Se il valore non cambia passa subito, senza leggere il registro:
  un salvataggio che riscrive tutta la riga col valore che c'era deve passare.

Gira coi privilegi del proprietario, perché la somma si legge dal registro, che ha la RLS: coi permessi di chi
scrive potrebbe vedere meno movimenti di quelli che ci sono. Non scrive niente e risponde solo con un rifiuto.

---

### Il rimedio è una forzatura

Il plafond usato si corregge registrando una forzatura nel registro, col suo motivo: il totale si aggiorna da solo,
e resta scritto perché è cambiato. Una forzatura sbagliata si annulla con il suo contro-movimento.

---

### Codici errore

* `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE` — il plafond usato scritto con un valore diverso dalla somma del
  registro, o diverso da zero alla nascita. Indica il campo `imponibile_utilizzato`, e nel messaggio il tipo di
  titolo e la somma del registro.

---

### Test

* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — il plafond usato scritto a mano rifiutato,
  col campo acceso; lo stesso valore riscritto che passa; il titolo che nasce con un plafond usato diverso da zero
  rifiutato.

---

### Note di migrazione

* 2026-12-02 — nasce. Fino a quel giorno nessun controllo impediva un aggiornamento diretto del plafond usato.

---

{% include-markdown "signature-core.md" %}
