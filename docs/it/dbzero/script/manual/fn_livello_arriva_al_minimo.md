## 📘 Documentazione Concettuale – Funzione `script.fn_livello_arriva_al_minimo`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — ogni azione dichiara il livello minimo che chiede alla sua area
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la catena delle azioni, che la usa per il tetto d'area
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il guard sull'oggetto, che la usa per il minimo chiesto dal verbo
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il guard sull'area, idem
>
> Guide:
>
> * [Architettura dei permessi — la regola di risoluzione](/guide/architettura-permessi-e-autorizzazioni#3-regola-di-risoluzione-permessi) — il tetto d'area sulle azioni

---

### 🎯 Scopo Principale

Dice se un livello d'accesso basta quando ne è chiesto uno minimo. È l'unico posto in cui il confronto fra due livelli è scritto: il tetto d'area sulle azioni di processo e i due guard dei verbi lo leggono da qui.

---

### La tabella dei casi

| Livello che si ha | Minimo TUTTO | Minimo LETTURA |
| --- | --- | --- |
| TUTTO | sì | sì |
| LETTURA | no | sì |
| BLOCCATO | no | no |

Un valore mancante, da una parte o dall'altra, vale «no».

---

### ⚠️ Il verso del confronto

Nel database i tre livelli sono ordinati TUTTO < LETTURA < BLOCCATO, il contrario di come si leggono: «arriva al minimo» vuol dire «livello minore o uguale al minimo». Un verso sbagliato concederebbe tutto a chi è bloccato. Per questo il confronto non si riscrive: chi ha due livelli da confrontare chiama questa funzione.

---

### Chi la usa

* `script.fn_get_permessi_effettivi_azioni` — il livello d'area dell'operatore arriva al minimo dell'azione?
* `script.fn_check_azione_processo` — nomina la regola nel suo commento, la decisione la legge dalla catena delle azioni.
* `script.fn_guard_livello` e `script.fn_guard_livello_area` — il livello dell'operatore arriva al minimo che il verbo chiede?
* `dbops.fn_pgtap_concedi_azione` — la fixture dei pgTAP che concede un'azione all'operatore di prova.

---

### Test

* `db/pgtap/script/test-permessi-tetto-area-v1.sql` — la tabella dei casi, valori mancanti compresi, e i due guard che la chiamano invece di riscrivere il confronto.

---

### Note di migrazione

* 2026-10-04 — nasce col tetto d'area sulle azioni di processo, col nome `fn_area_consente_azione`.
* 2026-12-23 — prende il nome di ciò che fa, perché la leggono anche i due guard, che prima riscrivevano il confronto nel corpo. Il vecchio nome è ritirato.

---

{% include-markdown "signature-core.md" %}
