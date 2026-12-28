## 📘 Documentazione Concettuale – Funzione `script.fn_get_identita_soggetti_perimetro`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste di chi guarda: il suo cliente e la sua azienda
> * [anagrafiche.soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini) — l'immagine del soggetto, che si legge con questo perimetro
>
> Approfondimento funzioni:
>
> * [script.fn_scope_soggetto_perimetro](/dbzero/script/funzioni/fn_scope_soggetto_perimetro) — il confronto per riga col perimetro che questa calcola
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro della stessa veste sui conti
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «la veste è utilizzabile oggi»
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

I soggetti che la veste `CLIENTE` vede: il proprio, e quello dell'azienda da cui entra. Serve alle righe che portano un
**soggetto** e non un conto, come l'immagine.

Per i documenti il perimetro del cliente sono i conti, e lo dà `script.fn_get_identita_ba_perimetro`.

---

### ⚠️ Qui `NULL` vuol dire nessuno

Come per i conti, e al contrario del perimetro dell'operatore. Danno `NULL` un'identità che non c'è, che non è in veste
`CLIENTE` o che non è utilizzabile oggi.

---

### Una volta per istruzione, senza la RLS di chi la chiama

La policy la chiama in una sottoquery non correlata, con l'identità della sessione, e controlla da sé che la sessione sia
in veste `CLIENTE`. È `SECURITY DEFINER`: la risposta non dipende da quali vesti chi guarda possa leggere.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (24, 27) — il cliente vede la propria immagine e il logo della sua
  azienda; una veste spenta non vede niente.

---

{% include-markdown "signature-core.md" %}
