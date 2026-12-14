## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_emetti_invito_veste`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste dell'invito
> * [config.token_monouso](/dbzero/config/tabelle/token_monouso) — il link
> * [config.tipi_token_monouso](/dbzero/config/tabelle/tipi_token_monouso) — quali tipi sono un invito
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_togli_revoca_veste](/dbzero/anagrafiche/funzioni/fn_togli_revoca_veste) — il permesso, la porta e il segno della revoca
> * [script.fn_check_operatore_invitabile](/dbzero/script/funzioni/fn_check_operatore_invitabile) — quando un operatore si invita
> * [config.fn_spegni_token_pendenti](/dbzero/config/funzioni/fn_spegni_token_pendenti) — spegne gli inviti di prima
> * [anagrafiche.fn_accetta_invito_veste](/dbzero/anagrafiche/funzioni/fn_accetta_invito_veste) — il link aperto
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — l'invito, il reinvio e la revoca
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — l'emissione dell'invito ha il suo guard

---

### 🎯 Scopo Principale

`anagrafiche.fn_emetti_invito_veste` è il verbo con cui l'amministratore emette il link dell'invito di una veste,
di qualunque tipo: toglie il segno della revoca, spegne gli inviti pendenti di quella veste e registra il nuovo.
Rende l'id del token.

---

### Il primo invito, il reinvio e il nuovo invito

È lo stesso gesto in tre casi: il primo link di una veste appena nata, il reinvio quando la mail non è arrivata o
il link è scaduto, il nuovo invito dopo una revoca. In tutti la veste resta spenta, e la accende la persona aprendo
il link. Il reinvio non chiede il consenso al riuso della credenziale: la veste è già della credenziale.

Il permesso, la porta principale dell'azienda e il segno della revoca li tratta `anagrafiche.fn_togli_revoca_veste`,
che il verbo chiama sotto il lucchetto della veste. Per questo il rifiuto del permesso arriva prima di quello della
veste già accesa.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — veste, hash o tipo mancanti, scadenza assente o passata, o un tipo che
  `config.tipi_token_monouso` non dice invito: il reset e la domanda d'iscrizione hanno i loro verbi, e un tipo
  che l'elenco non ha non diventa il link di una veste.
* `E_VESTE_NON_TROVATA` — la veste non c'è.
* `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE`, `E_AZIENDA_SENZA_PORTA` — dalla funzione che toglie la revoca.
* `E_INVITO_OPERATORE` — l'operatore non si invita, col motivo della regola nel contesto.
* `E_INVITO_PORTALE` — la veste esterna è già accesa.

---

### Test

* `db/pgtap/config/test-token-verbi-v1.sql` (12-22, 25, 26) — il link della veste spenta, il secondo invito che
  spegne il primo, l'invito di una veste che non tocca l'altra né il reset, la veste accesa rifiutata, l'operatore
  spento che si invita, il permesso prima dello stato, gli argomenti, il nuovo invito dopo la revoca, l'ordine
  dei lucchetti.
* `db/pgtap/anagrafiche/test-invito-solo-tipi-d-invito-v1.sql` — un tipo che non è un invito si rifiuta.
* `db/pgtap/anagrafiche/test-veste-revocata-v1.sql` (19-21) — il nuovo invito toglie il segno, e il suo link accende.
* `db/pgtap/anagrafiche/test-veste-guard-per-azienda-v1.sql` — il nuovo invito per azienda e per quaterna.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` (20) — il nuovo invito su un'azienda senza porta
  principale.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
