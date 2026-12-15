## 📘 Documentazione Concettuale – Tabella `anagrafiche.emittenti_fiscali_porte`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda della porta
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — le domande d'iscrizione, che portano la porta da cui sono arrivate
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) — apre una porta
> * [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — la corregge, la accende o la spegne, ne decide la principale
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — la porta di un indirizzo
> * [script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale) — il link dell'azienda
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti che la porta apre al login
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il login per porta
> * [Storicizzazione tabelle](/guide/storicizzazione-tabelle) — la classe dello storico delle porte

---

### 🎯 Scopo Principale

`anagrafiche.emittenti_fiscali_porte` tiene le porte delle aziende: gli indirizzi, un host o un host più un
percorso, da cui entrano i clienti di un'azienda, ciascuno con l'indirizzo pubblico, la chiave del confronto, lo
stato e il titolo di principale.

---

### La chiave con l'azienda

Oltre alla chiave sua, la porta è unica sulla coppia porta e azienda: è la chiave a cui punta la domanda
d'iscrizione, che così porta l'azienda della sua porta e non un'altra.

---

### Codici errore

Nessuno suo: i vincoli rispondono col loro nome, l'azienda che non cambia con `E_PORTA_AZIENDA_IMMUTABILE`. I codici
del dominio li sollevano i verbi.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` — la forma canonica, l'indirizzo unico, nessuna RLS, l'app
  che legge e basta; il risolutore (il prefisso fino a una barra, la porta più lunga, la porta spenta); le vesti
  della porta.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — url e principale obbligatori, i `CHECK` della forma e
  della principale accesa, una principale per azienda; il link dell'azienda e l'invito senza porta principale.
* `db/pgtap/anagrafiche/test-iscrizioni-tabella-v1.sql` (5) — la domanda non porta la porta di un'azienda con
  un'altra azienda.

---

### Note di migrazione

* 2026-12-04 — arrivano l'url pubblico e la principale; la porta di un indirizzo la trova
  `script.fn_porta_dell_indirizzo`, che prende il posto di `script.fn_azienda_della_porta`.
* 2026-12-03 — nasce, in sola lettura per l'applicazione.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
