## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_identita_digitali_guard_revoca_dal_verbo`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — dove è montato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_revoca_veste](/dbzero/anagrafiche/funzioni/fn_revoca_veste) — il verbo che scrive il segno
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il verbo che lo toglie (il nuovo invito)
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — «chi scrive è un verbo»
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi#la-revoca) — il perché della revoca e il suo percorso

---

### 🎯 Scopo Principale

La **revoca** di una veste, cioè lo spegnimento deciso dall'amministratore, **si scrive solo dai verbi**
(`E_VESTE_REVOCA_SOLO_DAL_VERBO`). Le regole sono due:

1. **Il segno** (`revocata_at`, `revocata_da_user_id`) lo scrive e lo toglie solo il proprietario della tabella,
   cioè i verbi `anagrafiche.fn_revoca_veste` e `anagrafiche.fn_togli_revoca_veste`, la riattivazione di un
   utente tecnico e il migrate. Vale anche per la cancellazione di una veste revocata.
2. **Una veste revocata non si sposta**: non cambia credenziale, ruolo anagrafico, tipo o azienda, se non dal
   proprietario. La revoca vale sulla quaterna; una veste che cambiasse quaterna si porterebbe dietro il segno su
   un'altra.

Il proprietario lo riconosce con
[script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella): i verbi girano coi suoi
privilegi, l'applicazione no. Nessuna impostazione di sessione: non c'è niente che l'applicazione possa accendere
da sola. La funzione gira coi privilegi di chi chiama.

---

### ⭐ Chi parla prima

È montata col trigger `trg_identita_digitali_a05_guard_revoca_dal_verbo_ins_upd_dlt`, prima dell'inserimento,
dell'aggiornamento e della cancellazione. La fase a05 è quella delle regole di stato e di strada: parla prima
della chiave inesistente e dei guard di valore, fra cui `anagrafiche.trgfn_identita_digitali_guard_revoca`, che
dice che sulla quaterna di una veste revocata nessuna veste è accesa.

---

### Codici errore

* `E_VESTE_REVOCA_SOLO_DAL_VERBO` — il segno della revoca scritto o tolto fuori dai verbi, o una veste revocata
  cancellata o spostata.

---

### Test

* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` — il segno scritto e tolto fuori dai verbi, la veste revocata
  cancellata o spostata, i due verbi che passano.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `anagrafiche.trgfn_identita_digitali_guard_revoca`: la strada della
  revoca passa in fase a05, lì resta il valore (nessuna veste accesa sulla quaterna di una revocata).

---

{% include-markdown "signature-core.md" %}
