## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_invita_veste`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste che nasce, o che c'è già
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — il permesso, sul tipo e sull'azienda
> * [anagrafiche.fn_applica_credenziale_dell_email](/dbzero/anagrafiche/funzioni/fn_applica_credenziale_dell_email) — trova o crea la credenziale dell'email
> * [anagrafiche.fn_guard_credenziale_stessa_persona](/dbzero/anagrafiche/funzioni/fn_guard_credenziale_stessa_persona) — mai la credenziale di un'altra persona
> * [anagrafiche.fn_guard_riuso_credenziale_confermato](/dbzero/anagrafiche/funzioni/fn_guard_riuso_credenziale_confermato) — il consenso al riuso
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — la madre che scrive la veste
> * [anagrafiche.fn_emetti_invito_veste](/dbzero/anagrafiche/funzioni/fn_emetti_invito_veste) — il link che la accenderà
> * [script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale) — la porta da cui parte il link
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — l'invito da admin
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la revoca e il permesso sulla veste
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il permesso nel verbo

---

### 🎯 Scopo Principale

`anagrafiche.fn_invita_veste` è il verbo con cui l'amministratore invita un'email su un ruolo d'impresa: trova o
crea la credenziale dell'email e fa nascere spenta la veste `CLIENTE`, sull'azienda indicata, o
`FORNITORE_PORTALE`, senza azienda. Se la veste c'è già, la rende.

---

### L'ordine dei controlli

1. Il **permesso**, dall'utente della sessione, sul tipo e sull'azienda della veste che nascerà: prima di
   scrivere qualsiasi cosa.
2. Per una veste con l'azienda, la **porta principale** dell'azienda, da cui partirà il link.
3. La **credenziale** dell'email, sotto il lucchetto sull'email.
4. Se la credenziale c'era: che non sia di **un'altra persona** rispetto al soggetto del ruolo invitato.
5. Il **consenso** al riuso: la credenziale dichiarata deve essere quella trovata, o nessuna per un'email nuova.
6. La **veste** della quaterna (credenziale, ruolo, tipo, azienda), se c'è già: la rende così com'è, spenta,
   accesa o revocata, e non ne crea un'altra. L'invito di un referente già invitato è un reinvio; il link lo
   emette l'emissione, che rifiuta la veste accesa e toglie il segno della revoca. La ricerca viene dopo il
   lucchetto sull'email: due inviti insieme si mettono in fila, e il secondo trova la veste del primo.
7. Altrimenti la **veste** nasce spenta, dalla madre.

Un rifiuto in qualunque punto annulla tutto: anche una credenziale appena creata. Il verbo rende la veste, la
credenziale e se la credenziale c'era già; il link lo emette poi `anagrafiche.fn_emetti_invito_veste`.

---

### Codici errore

* `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE` — dal guard del permesso; `E_SCRIPT_CHIAMATA_NON_VALIDA` per una veste
  `CLIENTE` senza azienda.
* `E_AZIENDA_SENZA_PORTA` — l'azienda della veste non ha una porta principale.
* `E_ADMIN_VALIDAZIONE` — l'email è vuota.
* `E_CREDENZIALE_ALTRA_PERSONA`, `E_CREDENZIALE_DA_CONFERMARE` — le regole della credenziale.
* Più quelli della madre e dei guard della tabella, fra cui `E_VESTE_AZIENDA_SENZA_CONTO` al COMMIT.

---

### Test

* `db/pgtap/anagrafiche/test-fn-crea-veste-e-invito-v1.sql` — una firma sola, `SECURITY DEFINER`, dell'applicazione;
  la veste spenta sull'azienda data; i rifiuti per l'azienda fuori dal perimetro, il livello mancante, l'utente
  mancante, il cliente senza conto con l'azienda.
* `db/pgtap/anagrafiche/test-credenziale-dell-email-v1.sql` — la credenziale nuova con username e password di
  default, il riuso col consenso e senza, l'altra persona sul soggetto e senza codice fiscale, il lucchetto
  sull'email.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` (18, 19, 21, 22) — senza porta principale la veste
  `CLIENTE` non nasce, il fornitore sì; chi non ha il permesso riceve il rifiuto del permesso.
* `db/pgtap/script/test-fn-get-credenziale-per-email-v1.sql` (9) — il verbo chiama il guard del consenso.
* `db/pgtap/anagrafiche/test-invito-stessa-quaterna-v1.sql` — il secondo invito sulla stessa quaterna rende la
  stessa veste, e la quaterna ne ha una sola.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_credenziale-dell-email.md" %}

---

{% include-markdown "signature-core.md" %}
