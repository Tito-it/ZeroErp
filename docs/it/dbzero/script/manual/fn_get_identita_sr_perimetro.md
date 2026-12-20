## 📘 Documentazione Concettuale – Funzione `script.fn_get_identita_sr_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste di chi guarda e il suo soggetto
>
> Approfondimento funzioni:
>
> * [script.fn_scope_sr_perimetro](/dbzero/script/funzioni/fn_scope_sr_perimetro) — il confronto per riga col perimetro che questa calcola
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «la veste è utilizzabile oggi»
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro della veste `CLIENTE`, sui conti
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro dell'operatore, con la convenzione opposta
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri
> * [Contratto GUC app](/guide/contratto-guc-app) — l'identità e la veste della sessione
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Il perimetro di chi guarda da fornitore: il soggetto della sua veste, se la veste è fra quelle ammesse dalla policy ed
è utilizzabile oggi; altrimenti nessuno.

La veste `FORNITORE_PORTALE` vede soltanto le righe del **proprio** soggetto: gli ordini d'acquisto in cui è il
fornitore, i DDT d'acquisto in cui è il mittente. Questa funzione dà quel soggetto; il confronto con la riga lo fa
`script.fn_scope_sr_perimetro`.

---

### Il perimetro si calcola una volta per istruzione

La risposta dipende da chi guarda, non dalla riga. Le policy del fornitore la chiamano in una sottoquery non
correlata, con l'identità della sessione (`app.current_identita_id`), e PostgreSQL la valuta una volta sola per
istruzione; per ogni riga resta il confronto, puro e incorporato nel piano.

⭐ La policy passa **la propria veste** fra quelle ammesse: l'identità deve essere di quella veste. Il middleware
imposta la veste e l'identità della sessione dalla stessa riga di `anagrafiche.identita_digitali`, quindi in un contesto
coerente le due coincidono; un contesto incoerente non vede niente.

---

### ⚠️ Qui `NULL` vuol dire nessuno

Al contrario del perimetro dell'operatore, dove `NULL` vuol dire «tutte le aziende» (il super admin), qui `NULL` vuol
dire **nessuno**: una controparte non ha mai «tutto». Danno `NULL` un'identità che non c'è, di un'altra veste o non
utilizzabile oggi, e il confronto per riga risponde «no».

---

### La veste `CLIENTE` ha il suo perimetro

Il cliente non passa di qui: la sua veste è per azienda, e il suo perimetro sono i conti del cliente con l'azienda della
veste, non il soggetto. Lo dà `script.fn_get_identita_ba_perimetro`, con la stessa forma e la stessa convenzione sul
`NULL`.

---

### ⚠️ Che cosa oggi non copre

La funzione gira con i diritti di chi la chiama, e legge `anagrafiche.identita_digitali`, che ha la RLS accesa: trova
la veste del fornitore solo perché oggi le policy della tabella lasciano vedere quella riga a chi guarda (la policy
permissiva sulle vesti diverse da `CLIENTE`, e quella sulle identità del proprio utente). Se quelle policy si
stringono, il perimetro del fornitore diventa `NULL` senza nessun errore, e il fornitore non vede più niente. La
gemella del cliente non ha questa dipendenza: legge la veste coi diritti del proprietario.

---

### Test

* `db/pgtap/script/test-fn-get-identita-sr-perimetro-v1.sql` — il soggetto nella veste giusta, `NULL` nelle altre e per
  un'identità che non c'è.
* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — una veste spenta o fuori date non dà perimetro.
* `db/pgtap/rls/test-rls-policies-structure.sql` — la forma delle policy del fornitore.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — il perimetro in una sottoquery,
  calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-10-21 — nasce col perimetro delle controparti calcolato una volta per istruzione.
* 2026-12-04 — la veste `CLIENTE` passa al perimetro sui conti; fino ad allora le vesti del cliente, oggi ritirate,
  passavano di qui, e il risolutore del soggetto delle righe del cliente è ritirato con loro.

---

{% include-markdown "signature-core.md" %}
