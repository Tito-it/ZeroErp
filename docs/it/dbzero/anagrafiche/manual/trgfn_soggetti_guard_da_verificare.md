## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_da_verificare`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la tabella su cui è montato, e la colonna `da_verificare`
>
> Approfondimento funzioni:
>
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — chi esegue è il proprietario della tabella?
> * [anagrafiche.fn_applica_conferma_iscrizione](/dbzero/anagrafiche/funzioni/fn_applica_conferma_iscrizione) — la conferma dell'iscrizione che accende il segno
> * [anagrafiche.fn_verifica_soggetto](/dbzero/anagrafiche/funzioni/fn_verifica_soggetto) — il verbo che lo spegne
> * [dbops.fn_pgtap_segna_da_verificare](/dbzero/dbops/funzioni/fn_pgtap_segna_da_verificare) — la fixture dei test che lo accende
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il soggetto da verificare»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_da_verificare` è il guard di `anagrafiche.soggetti` che lascia scrivere il segno
`da_verificare` solo al proprietario della tabella, cioè ai verbi che lo accendono e lo spengono.

---

### Che cosa giudica

Il guard parla in due casi, quando chi scrive non è il proprietario della tabella:

* un soggetto che **nasce** col segno acceso;
* un segno che **cambia**, nei due versi.

Un soggetto che nasce col segno spento passa, e passa il salvataggio che riscrive il segno com'era: il form del
soggetto manda tutta la riga, e non deve inciampare in un campo che non ha toccato.

---

### ⭐ Il proprietario, non un ruolo applicativo

La domanda è «chi esegue è il proprietario della tabella», letta da `script.fn_is_proprietario_tabella` sul
catalogo. I verbi che scrivono il segno sono `SECURITY DEFINER` e girano da proprietario; nessun permesso
applicativo, nemmeno il SUPER_ADMIN, apre un'altra strada. Così il segno resta il risultato di un gesto preciso,
e lo storico dei soggetti dice chi l'ha fatto.

Il guard gira in fase `a05`, fra i primi della riga.

---

### Codici errore

* `E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO` — il segno nasce acceso o cambia da una strada che non è un verbo; il campo
  nel contesto è `da_verificare`, con l'operazione.

---

### Test

* `db/pgtap/anagrafiche/test-soggetto-da-verificare-v1.sql` (4, 5, 7, 19) — l'app che accende il segno è
  rifiutata, quella che lo riscrive com'era passa, quella che lo spegne da sé è rifiutata, e così un soggetto che
  nasce col segno acceso.

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-da-verificare.md" %}

---

{% include-markdown "signature-core.md" %}
