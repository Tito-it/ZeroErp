## 📘 Documentazione Concettuale – Funzione `script.fn_get_profili_accesso_applicabili`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso](/dbzero/config/tabelle/profili_accesso) — i profili, col loro tipo
> * [config.profili_accesso_bindings](/dbzero/config/tabelle/profili_accesso_bindings) — i legami di un profilo a una veste, a un reparto o a un tipo di veste
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti dell'utente
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il reparto dell'operatore umano
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste conta
> * [script.fn_get_permessi_ereditati_aree](/dbzero/script/funzioni/fn_get_permessi_ereditati_aree) — l'ereditato d'area, che la chiama per la veste OPERATORE
> * [script.fn_get_permessi_ereditati_azioni](/dbzero/script/funzioni/fn_get_permessi_ereditati_azioni) — l'ereditato delle azioni, idem
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — profili, priorità e catena
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti di un utente e il profilo di ciascuna

---

### 🎯 Scopo Principale

Elenca i profili d'accesso che valgono per un utente, ciascuno con la sua priorità: il profilo personale, quello del reparto e quello del tipo di veste.

È la sede unica della domanda «quali profili ha questo utente»: chi deve sapere che cosa un profilo concede parte da qui e sceglie, per ogni voce, il profilo di priorità più bassa.

---

### ⭐ Il più specifico vince: tre priorità

| Priorità | Tipo di profilo | Legato a | Per chi |
| --- | --- | --- | --- |
| 1 | AD_HOC | la veste stessa dell'utente | il profilo personale, solo su una veste OPERATORE |
| 2 | REPARTO | l'unità organizzativa | l'operatore, attraverso il reparto della sua risorsa umana |
| 3 | PORTALE | il tipo di veste | tutte le vesti di quel tipo (i portali, e volendo un profilo base per tutti gli operatori) |

Il reparto è più specifico del tipo di veste: per questo il PORTALE viene dopo il REPARTO. Sotto una veste sola ogni priorità ha al più un profilo (lo garantiscono gli indici unici dei legami, delle risorse umane e delle vesti), e chi ordina per priorità ha uno spareggio determinato.

---

### Che cosa conta

In tutti e tre i rami la veste conta solo se è **utilizzabile oggi** (`fn_veste_utilizzabile`: attiva e nelle sue date, e per l'operatore umano anche col rapporto attivo e nelle sue date). Il legame e il profilo devono essere attivi. Una veste spenta si riconosce solo da `attivo`: il tipo resta.

---

### Una veste o tutte

* **Con la veste indicata** restituisce solo i profili di quella veste. È il modo dei permessi da operatore: l'ereditato d'area e quello delle azioni la chiamano sempre con OPERATORE, così un operatore che è anche cliente di un portale non riceve nei suoi permessi il profilo del portale. La configurazione delle colonne di lista la chiama con la veste della sessione.
* **Senza veste** restituisce i profili di tutte le vesti dell'utente. Lo usa chi deve sapere se un profilo qualunque dell'utente chiede qualcosa, come l'obbligo del secondo fattore. In questo modo lo spareggio non è determinato: due vesti di portale danno due PORTALE.

---

### ⛔ Che cosa non fa

Non dice che cosa i profili concedono: lo dicono gli ereditati, che sono la sede dello spareggio per area e per azione. Non guarda override individuali né il super admin. Non è letta da nessuna policy di riga: il livello d'accesso non filtra le righe.

---

### Test

* `db/pgtap/script/test-fn-get-profili-accesso-applicabili.sql` e `test-fn-get-profili-accesso-applicabili-overload.sql`: i tre rami, le priorità, il filtro per veste.
* `db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: lo spareggio determinato sotto la veste OPERATORE.

---

### Note di migrazione

* 2026-05-04 — sostituisce il calcolo sui profili di reparto separati, ritirato insieme alle loro tabelle.
* 2026-09-25 — il PORTALE passa da priorità 2 a 3: a pari merito col REPARTO, sotto la veste OPERATORE lo spareggio sceglieva a caso. I resolver da operatore smettono di chiamarla senza veste.
* 2026-10-07 — la veste conta se è utilizzabile, in tutti e tre i rami; nel ramo REPARTO il rapporto si giudica con le sue date.

---

{% include-markdown "signature-core.md" %}
