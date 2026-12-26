## 📘 Documentazione Concettuale – Funzione `script.fn_doc_riga_modificabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) — il lettore del montaggio, dove sta il quadro intero
> * [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) — la decisione del lock, la stessa del trigger
> * [script.fn_doc_colonna_ferma_dal_montaggio](/dbzero/script/funzioni/fn_doc_colonna_ferma_dal_montaggio) — la sorella, per una colonna sola
> * [script.fn_check_ddt_riga_correggi_qta_evasa](/dbzero/script/funzioni/fn_check_ddt_riga_correggi_qta_evasa) — la usa per il suo primo motivo
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — che cosa si scrive su una riga, e quando

---

### 🎯 Scopo Principale

Dice se, con il documento in un certo stato, una riga intera di una tabella si aggiunge, si modifica e si toglie,
oppure i lock «si tocca solo in bozza» la fermano. Non contiene nessuna regola sua: legge il montaggio del lock.

---

### La capability specchia il lock

La funzione legge i lock montati sulla tabella e chiede a ciascuno, con la stessa decisione che usa il trigger, se
ferma la riga intera, come farebbero un inserimento o una cancellazione. Risponde sì se nessuno la ferma. Una
tabella senza lock risponde sì, come farebbe il database.

Lo stato si passa col suo codice interno, senza dire di quale vocabolario: ogni documento ha il suo, e a
riconoscerlo è il montaggio del lock.

---

### Chi la legge

* Le capability dei documenti (`fn_available_actions_*` di preventivo, ordine, DDT, reso, offerta e contratto):
  `can_edit_righe`, `can_edit_indirizzi` e, su offerta e contratto, `can_edit_utility`. Gli indirizzi, la
  fornitura e le righe si scrivono solo dove il lock li lascia scrivere, e la capability lo legge da lì.
* [fn_check_ddt_riga_correggi_qta_evasa](/dbzero/script/funzioni/fn_check_ddt_riga_correggi_qta_evasa), per il
  motivo «bolla non in bozza».

Per una colonna sola, la domanda è di
[fn_doc_colonna_ferma_dal_montaggio](/dbzero/script/funzioni/fn_doc_colonna_ferma_dal_montaggio).

---

### Test

* `db/pgtap/vendite/test-testata-dopo-emissione-rdb-v1.sql` — le capability dei satelliti seguono il lock.

---

### Note di migrazione

* 2026-10-11 — nasce con le capability dei satelliti del documento (indirizzi e fornitura).
* 2026-11-14 — la leggono anche `can_edit_righe` dei documenti e la check della quantità evasa del DDT, al posto
  del codice della bozza.

---

{% include-markdown "signature-core.md" %}
