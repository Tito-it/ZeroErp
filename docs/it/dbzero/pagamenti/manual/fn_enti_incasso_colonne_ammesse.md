## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_enti_incasso_colonne_ammesse`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella delle colonne
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) — il gesto `crea`
> * [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il gesto `modifica`
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Elenca le colonne del canale che una persona compila, nel gesto `crea` o `modifica`. È la sede unica
dell'elenco: la leggono i due verbi per accettare i campi e il backend per costruire il form.

La modifica ha in più `attivo` e `obsoleto_dal`. L'azienda non c'è in nessuno dei due: viene dal conto.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il gesto non è `crea` né `modifica` (tecnico).

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — il caso 3, coi due verbi.

---

{% include-markdown "signature-core.md" %}
