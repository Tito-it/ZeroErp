## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_ereditati_azioni`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.profili_accesso_azioni](/dbzero/config/tabelle/profili_accesso_azioni) — l'abilitazione che un profilo dà su un'azione
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — il catalogo delle azioni
>
> Approfondimento funzioni:
>
> * [script.fn_get_profili_accesso_applicabili](/dbzero/script/funzioni/fn_get_profili_accesso_applicabili) — i profili della veste OPERATORE, con la loro priorità
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la catena delle azioni, che la legge dopo l'override
> * [script.fn_get_permessi_ereditati_aree](/dbzero/script/funzioni/fn_get_permessi_ereditati_aree) — la gemella sulle aree
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — profili, priorità e catena delle azioni

---

### 🎯 Scopo Principale

Dice, per un operatore e per ogni azione di processo, se il solo profilo gliela concede, e quale profilo lo decide.

È la sede unica dell'«ereditato» delle azioni: la catena delle azioni (`fn_get_permessi_effettivi_azioni`, e attraverso lei il controllo puntuale e la mappa di `/me/`) e il pannello permessi del backend lo leggono da qui.

---

### ⭐ Per ogni azione vince il profilo più specifico

La regola è quella della gemella sulle aree: solo i profili della veste **OPERATORE**, e per ogni azione vince il profilo di priorità più bassa (personale, poi reparto, poi tipo di veste), con uno spareggio determinato. Un profilo può anche negare esplicitamente un'azione: la negazione del profilo più specifico vince sulla concessione di uno più generale.

Per ogni azione restituisce l'abilitazione e il profilo che la dà (id, tipo, descrizione).

---

### ⛔ Che cosa non fa

* Non guarda gli override individuali, il super admin né il tetto d'area: li applica la catena delle azioni.
* Non restituisce le azioni che nessun profilo copre: per quelle vale negata, e lo decide il chiamante.

---

### Test

`db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: la forma, la sola veste OPERATORE, lo spareggio per priorità e l'ereditato uguale alla parte «senza tetto» della catena delle azioni.

---

### Note di migrazione

* 2026-09-25 — nasce come sede unica dell'ereditato delle azioni, insieme alla gemella sulle aree.

---

{% include-markdown "signature-core.md" %}
