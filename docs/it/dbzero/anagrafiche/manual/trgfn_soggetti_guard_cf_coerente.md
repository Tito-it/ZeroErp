## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_cf_coerente`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il codice fiscale e i dati della persona
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — la natura, il cui `formato_cf` dice se il codice è di persona
> * [config.stati](/dbzero/config/tabelle/stati) — lo stato del soggetto
>
> Approfondimento funzioni:
>
> * [script.fn_check_codice_fiscale_coerente](/dbzero/script/funzioni/fn_check_codice_fiscale_coerente) — i motivi per cui il codice non corrisponde ai dati
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi scrive il codice della tessera
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Il codice fiscale corrisponde alla persona»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_cf_coerente` è il guard di `anagrafiche.soggetti` che rifiuta un codice fiscale
italiano di persona che non corrisponde a cognome, nome, data e comune di nascita e sesso del soggetto.

---

### Quando giudica

Il guard giudica solo il codice fiscale **italiano di persona**: lo stato del soggetto è l'Italia (`IT`) e la
natura ha il formato di sedici caratteri (`ALFANUM_16`). Fuori dall'Italia, con un'altra natura, o senza codice
fiscale, tace.

È montato due volte, in fase `a11`, dopo i controlli di forma e di formato (fase `a10`): un codice malformato si
sente dire malformato, non incoerente.

* **Alla nascita**, quando il soggetto ha un codice fiscale.
* **In modifica**, quando il codice c'è e cambia lui o uno dei dati da cui si compone: cognome, nome, data o
  comune di nascita, sesso, stato, natura. Un soggetto scritto prima della regola con un codice incoerente si
  salva come prima, finché non si toccano quei dati; toccati, il codice deve tornare coerente.

---

### Il confronto non sta qui

Il confronto ha una sede sola, `script.fn_check_codice_fiscale_coerente`, che rende i motivi senza sollevare; il
guard solleva il primo, col campo del dato che non torna. Che cosa si confronta (solo il dato presente,
l'omocodia, il luogo per chi è nato all'estero, il comune che il catalogo non conosce) lo dice la scheda della
check.

---

### ⭐ Il codice vero e incoerente lo scrive il SUPER_ADMIN

L'Agenzia delle entrate ha assegnato codici che non seguono la regola, e il codice giusto è quello della tessera.
Il SUPER_ADMIN lo scrive anche incoerente: il guard lo riconosce dall'utente di sessione
(`script.fn_is_super_admin`). Senza utente di sessione il guard giudica: una scrittura senza nessuno non è il
SUPER_ADMIN. Chi si iscrive da sé con un codice così passa dall'operatore.

---

### Codici errore

Il primo motivo di `script.fn_check_codice_fiscale_coerente`, col suo campo: `E_CF_INCOERENTE_COGNOME`,
`E_CF_INCOERENTE_NOME`, `E_CF_INCOERENTE_DATA_NASCITA`, `E_CF_INCOERENTE_SESSO`,
`E_CF_INCOERENTE_LUOGO_NASCITA`.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-cf-coerente-v1.sql` (1, 16-22) — i due montaggi in `a11`; l'operatore che
  crea una persona col codice di un altro, che cambia il cognome o il sesso, è rifiutato col primo motivo; il
  codice malformato parla prima; il SUPER_ADMIN scrive il codice incoerente; un campo che non c'entra passa;
  toccato il nome, il codice deve tornare coerente.
* `db/pgtap/anagrafiche/test-iscrizione-percorsi-v1.sql` (1-3) — la domanda d'iscrizione col cognome che non è
  quello del codice è rifiutata dal guard (la sessione anonima non è SUPER_ADMIN) e non resta; il codice di un
  privato francese non si confronta.

---

### Note di migrazione

* 2026-12-05 — nasce con la check della coerenza del codice fiscale.

---

{% include-markdown "signature-core.md" %}
