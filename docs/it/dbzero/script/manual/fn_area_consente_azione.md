## 📘 Documentazione Concettuale – Funzione `script.fn_area_consente_azione`

> **Ultimo aggiornamento**: 20 dicembre 2026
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
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — scrive lo stesso confronto da sé
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — idem
>
> Guide:
>
> * [Architettura dei permessi — la regola di risoluzione](/guide/architettura-permessi-e-autorizzazioni#3-regola-di-risoluzione-permessi) — il tetto d'area sulle azioni

---

### 🎯 Scopo Principale

Dice se il livello d'area di un operatore basta per un'azione di processo che chiede un certo livello minimo alla sua area.

---

### La tabella dei casi

| Livello dell'area | Minimo TUTTO | Minimo LETTURA |
| --- | --- | --- |
| TUTTO | sì | sì |
| LETTURA | no | sì |
| BLOCCATO | no | no |

Un valore mancante, da una parte o dall'altra, vale «no».

---

### ⚠️ Il verso del confronto

Nel database i tre livelli sono ordinati TUTTO < LETTURA < BLOCCATO, il contrario di come si leggono: «arriva al minimo» vuol dire «livello minore o uguale al minimo». Un verso sbagliato concederebbe tutto a chi è bloccato.

La usano la catena delle azioni e la fixture dei pgTAP che concede un'azione all'operatore di prova.

---

### ⚠️ Che cosa oggi non copre

**Il confronto non è scritto solo qui.** `script.fn_guard_livello` e `script.fn_guard_livello_area` decidono se un livello arriva al minimo con un confronto loro, scritto nel corpo, con lo stesso trattamento dei valori mancanti. È la stessa regola in tre punti: una correzione del verso fatta qui non arriverebbe ai due guard.

---

### Test

`db/pgtap/script/test-permessi-tetto-area-v1.sql` — la tabella dei casi, valori mancanti compresi.

---

### Note di migrazione

* 2026-10-04 — nasce col tetto d'area sulle azioni di processo.

---

{% include-markdown "signature-core.md" %}
