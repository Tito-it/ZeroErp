## 📘 Documentazione Concettuale – Funzione `script.fn_motivo_fuori_perimetro`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_cambio_natura_soggetto](/dbzero/anagrafiche/funzioni/fn_check_cambio_natura_soggetto) — la prima check che la usa
> * [anagrafiche.fn_check_correzione_id_fiscale](/dbzero/anagrafiche/funzioni/fn_check_correzione_id_fiscale) — l'identificativo fiscale
> * [anagrafiche.trgfn_soggetti_guard_ruoli_accesi](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_ruoli_accesi) — lo spegnimento del soggetto
> * [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi) — lo spegnimento del PSP
> * [anagrafiche.fn_guard_istanza_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_ba_emittente), [anagrafiche.fn_guard_istanza_pdp_con_cliente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_pdp_con_cliente), [anagrafiche.fn_guard_istanza_fittizia_una_utility](/dbzero/anagrafiche/funzioni/fn_guard_istanza_fittizia_una_utility), [anagrafiche.fn_guard_istanza_conto_gia_presente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_conto_gia_presente) — l'istanza
> * [anagrafiche.fn_guard_pdp_libero_nel_periodo](/dbzero/anagrafiche/funzioni/fn_guard_pdp_libero_nel_periodo) — il punto di prelievo di un altro cliente
> * [script.fn_check_legame_distinta_chiudibile](/dbzero/script/funzioni/fn_check_legame_distinta_chiudibile) — la distinta
> * [catalogo.trgfn_uom_guard_listini_attivi](/dbzero/catalogo/funzioni/trgfn_uom_guard_listini_attivi) — le conversioni
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — chi solleva il primo motivo di una check
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — chi legge il motivo completo
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Decide **chi legge per intero** il motivo di un rifiuto, quando il motivo nasce da un dato che chi agisce non vede. È la
sede unica di questa scelta: ogni check che incontra il caso le passa il motivo completo, e mette nell'elenco ciò che
riceve.

---

### Che cosa rende

| Chi agisce | Il motivo |
| --- | --- |
| il `SUPER_ADMIN`, anche quando ha scelto un'azienda di lavoro | completo, com'è stato passato |
| nessuna veste in sessione (un processo) | completo |
| ogni altro | generico |

Il motivo **generico** ha il codice `E_MODIFICA_RISERVATA_AMMINISTRATORE`, la chiave di traduzione
`common.azione_reason.riservata_amministratore`, nessun valore, e del dettaglio il solo `campo` da accendere nel form. Il
codice è uno per tutti i rifiuti di questo tipo, perché arriva al client: un codice che nominasse l'altra azienda, o il
tipo di dato, direbbe ciò che la frase tace.

---

### Come si usa

* La check decide **se** il dato è fuori dal perimetro; la funzione decide solo **come** dirlo. Passarle il motivo di un
  dato visibile lo nasconderebbe a chi lo può correggere.
* I motivi generici vanno **in coda**: se c'è anche un motivo che chi agisce può togliere, deve parlare quello.
* Due motivi generici sullo stesso campo sono identici: la check ne tiene uno. Due righe uguali direbbero che i dati
  nascosti sono più d'uno.

---

### ⚠️ Che cosa oggi non copre

* **Il motivo vero non resta nel log dell'errore.** Nel contesto del rifiuto c'è il motivo generico. Chi deve sapere che
  cosa ferma la modifica rifà la domanda da SUPER_ADMIN.

---

### Codici errore

Nessuno: `E_MODIFICA_RISERVATA_AMMINISTRATORE` lo restituisce, non lo solleva.

---

### Test

* `db/pgtap/rls/test-rls-cambio-natura-altra-azienda-v1.sql` — il motivo generico per intero (caso 7), uno solo (8), il
  SUPER_ADMIN con e senza azienda di lavoro (12-13), l'ordine (14), nessuna veste e `NULL` (15).
* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` — gli altri rifiuti; in testa dice dove stanno i casi provati altrove.

---

{% include-markdown "signature-core.md" %}
