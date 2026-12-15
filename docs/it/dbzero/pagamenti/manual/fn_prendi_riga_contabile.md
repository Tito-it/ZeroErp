## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_prendi_riga_contabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che rende
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, bloccata prima della riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — la chiama
> * [pagamenti.fn_abbina_riga_contabile](/dbzero/pagamenti/funzioni/fn_abbina_riga_contabile) — la chiama
> * [pagamenti.fn_cambia_stato_riga_contabile](/dbzero/pagamenti/funzioni/fn_cambia_stato_riga_contabile) — la chiama
> * [pagamenti.fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) — la chiama
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — prende i lucchetti nello stesso ordine
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — il perimetro
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga

---

### 🎯 Scopo Principale

Building block dei verbi che scrivono una riga contabile esistente. Rende la riga **bloccata** fino
alla fine della transazione, attiva e nel perimetro dell'utente indicato.

---

### ⚠️ Prima la distinta, poi la riga

È l'ordine della registrazione. Con l'ordine inverso un verbo e una registrazione contemporanei si
aspetterebbero a vicenda.

---

### Una risposta sola per tre casi

Riga inesistente, eliminata o di un'altra azienda: sempre `E_RIGA_CONTABILE_NON_TROVATA`. `p_chi`
è il nome del verbo che chiama, e serve al registro degli errori.

Se la riga si lavora non lo dice questa funzione: il verbo chiama dopo
[fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile).

---

### 🔐 Chi la esegue

Solo il proprietario: gira coi diritti del verbo che la chiama (`SECURITY INVOKER`), e
l'applicazione non la può eseguire.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il perimetro e la riga
  eliminata, attraverso i verbi.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — riservata al proprietario.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
