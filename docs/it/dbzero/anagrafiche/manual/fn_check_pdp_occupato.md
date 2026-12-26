## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_pdp_occupato`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti e il loro periodo
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_cliente_del_pdp](/dbzero/anagrafiche/funzioni/fn_cliente_del_pdp) — quale cliente, coi diritti di chi chiede
> * [anagrafiche.trgfn_clienti_set_periodo](/dbzero/anagrafiche/funzioni/trgfn_clienti_set_periodo) — il periodo del cliente

---

### 🎯 Scopo Principale

`anagrafiche.fn_check_pdp_occupato` risponde se, in un giorno dato, un cliente occupa il PDP: se c'è un cliente
su quel PDP il cui periodo contiene il giorno.

---

### ⭐ La misura è il periodo

«Occupato» vuol dire la stessa cosa del vincolo per cui un PDP ha un solo cliente alla volta
(`ex_clienti_no_overlap_stesso_pdp`): il periodo del cliente, dall'attivazione alla chiusura compresa. Lo stato
del cliente non entra: un sospeso occupa, un chiuso smette di occupare dal giorno dopo la chiusura, un annullato
e un cliente senza attivazione non hanno periodo e non occupano. Se il PDP è occupato non lo dice il suo stato:
si chiede qui, il giorno che serve, e un'attivazione futura vale dal suo giorno senza che nessuno scriva niente.

---

### Conta i clienti di tutte le aziende

La funzione è `SECURITY DEFINER`. La tabella dei clienti è in RLS, e un operatore vede solo i clienti delle sue
aziende; ma sullo stesso PDP, nel tempo, possono stare clienti di aziende diverse, e il PDP è fisico. Letta
coi diritti di chi chiede, la domanda risponderebbe «libero» per un PDP occupato dal cliente di un'altra
azienda.

Risponde solo sì o no: non dice quale cliente, né di quale azienda. Quale cliente lo dice
`anagrafiche.fn_cliente_del_pdp`, coi diritti di chi chiede.

⚠️ Anche il solo sì è riservato, quando il cliente è di un'altra azienda
([Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5): la risposta serve a decidere, e chi la porta
in un motivo per l'operatore passa da `script.fn_motivo_fuori_perimetro`, come fa
[anagrafiche.fn_guard_pdp_libero_nel_periodo](/dbzero/anagrafiche/funzioni/fn_guard_pdp_libero_nel_periodo).

---

### Chi la chiama

Chi deve sapere se un PDP è libero in un giorno: nel database nessuna funzione, dopo che lo stato del PDP ha
smesso di copiare l'occupazione.

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (9, 10) — libero prima di un'attivazione
  futura, occupato dal suo giorno.
* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (2) — occupato il giorno di chiusura.
* `db/pgtap/script/test-fn-disdetta-cliente.sql` (T10) — occupato fino alla cessazione, libero il giorno dopo.

---

### Note di migrazione

* 2026-11-30 — il periodo comprende il giorno di chiusura; lo stato del PDP non la chiama più (`ATT` e `DISP`
  ritirati).
* 2026-10-14 — nasce con il riallineamento dello stato del PDP sul periodo dei clienti.

---

{% include-markdown "signature-core.md" %}
