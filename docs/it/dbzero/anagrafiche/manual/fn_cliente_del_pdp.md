## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_cliente_del_pdp`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti da cui si fanno gli anelli
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — se il PDP è occupato, da chiunque
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno, quando non lo si dice
>
> Guide:
>
> * [Generazione del cliente](/guide/generazione-cliente) — il PDP e i suoi clienti
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — chi occupa il PDP in un giorno

---

### 🎯 Scopo Principale

`anagrafiche.fn_cliente_del_pdp` risponde quale cliente ha il punto di prelievo in un giorno: quello il cui
periodo contiene il giorno. Senza giorno, vale la data operativa.

---

### Al più uno, dal periodo

Il periodo va dall'attivazione alla chiusura compresa, e un PDP ha un solo cliente alla volta
(`ex_clienti_no_overlap_stesso_pdp`): la risposta è un cliente o nessuno. Lo stato del cliente non entra:
un sospeso ha il PDP, un chiuso lo lascia dal giorno dopo la chiusura, un annullato e un cliente senza
attivazione non hanno periodo. Un'attivazione futura vale dal suo giorno, senza che nessuno scriva niente.

---

### ⭐ Coi diritti di chi chiede

La funzione non è privilegiata: risponde sotto la RLS di chi chiede, e una risposta vuota vuol dire
**nessun cliente visibile**, non PDP libero. Il PDP occupato dal cliente di un'altra azienda risponde vuoto
a chi non vede quell'azienda. Se il PDP è libero, o occupato da chiunque, lo dice
`anagrafiche.fn_check_pdp_occupato`, che conta tutte le aziende e non dice quale cliente.

---

### Chi la chiama

Nel database nessuna funzione: è la lettura offerta a chi deve mostrare il cliente di un PDP, al posto della
colonna e della vista che lo copiavano.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il PDP manca (vuoto o non positivo).

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (11) — il cliente del giorno, con un'attivazione futura.
* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (3, 4) — il giorno di chiusura il
  cliente è ancora il cedente, dal giorno dopo il subentrante.

---

### Note di migrazione

* 2026-11-30 — nasce quando escono `pdp.cliente_id` e la vista che leggeva il cliente del PDP coi diritti del proprietario.

---

{% include-markdown "signature-core.md" %}
