## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_ereditati_aree`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso_aree](/dbzero/config/tabelle/profili_accesso_aree) — il livello che un profilo dà su un'area
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — il catalogo delle aree
>
> Approfondimento funzioni:
>
> * [script.fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) — i profili della veste OPERATORE, con la loro priorità
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — la catena d'area, che la legge dopo l'override
> * [script.fn_get_permessi_ereditati_azioni](/dbzero/script/funzioni/fn_get_permessi_ereditati_azioni) — la gemella sulle azioni
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — profili, priorità e catena d'area

---

### 🎯 Scopo Principale

Dice, per un operatore e per ogni area, il livello che avrebbe dal solo profilo, e quale profilo glielo dà.

È la sede unica dell'«ereditato» d'area: la catena d'area (`fn_resolve_livello_area`), la mappa d'area di `/me/` e la colonna «ereditato» del pannello permessi del backend lo leggono da qui, e non riscrivono lo spareggio fra profili.

---

### ⭐ Per ogni area vince il profilo più specifico

Si guardano solo i profili della veste **OPERATORE** dell'utente, anche quando ha altre vesti: un operatore che è anche cliente di un portale non eredita nei permessi da operatore il profilo del portale. Fra i profili che coprono l'area vince quello di priorità più bassa: il personale (AD_HOC) sul reparto, il reparto sul profilo del tipo di veste (PORTALE). Sotto una veste sola ogni priorità ha al più un profilo, quindi lo spareggio è determinato.

Per ogni area restituisce il livello e il profilo che lo dà (id, tipo, descrizione), così il pannello può mostrare da dove viene.

---

### ⛔ Che cosa non fa

* Non guarda gli override individuali né il super admin: è ciò che l'operatore avrebbe dal solo profilo, non il suo livello effettivo.
* Non restituisce le aree che nessun profilo copre: per quelle vale BLOCCATO, e lo decide il chiamante.
* Non applica il gate di contesto: lo fa la catena che la legge.

---

### Test

`db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: la forma, la sola veste OPERATORE, lo spareggio per priorità, l'ereditato uguale a ciò che resolver e mappe leggono, e che nessun resolver chiami più direttamente i profili.

---

### Note di migrazione

* 2026-09-25 — nasce come sede unica dell'ereditato d'area: fino ad allora ogni resolver chiamava i profili da sé, senza filtrare la veste.

---

{% include-markdown "signature-core.md" %}
