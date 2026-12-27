## 📘 Documentazione Concettuale – Funzione trigger `pratiche.trgfn_flussi_guard_profilo_richiesto`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — lo step, con esito e risposta
> * [pratiche.template_flussi](/dbzero/pratiche/tabelle/template_flussi) — dove lo step dichiara il profilo
>
> Approfondimento funzioni:
>
> * [pratiche.fn_prendi_in_carico_flusso](/dbzero/pratiche/funzioni/fn_prendi_in_carico_flusso) — la presa in carico
> * [pratiche.fn_check_profilo_richiesto](/dbzero/pratiche/funzioni/fn_check_profilo_richiesto) — chi ha il profilo
> * [pratiche.fn_coda_lavoro_operatore](/dbzero/pratiche/funzioni/fn_coda_lavoro_operatore) — la coda, che legge la stessa regola
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — la richiesta all'amministratore nel motore delle pratiche

---

### 🎯 Scopo Principale

Uno step può chiedere un profilo (`pratiche.template_flussi.profilo_richiesto`; l'unico ammesso è `SUPER_ADMIN`). Il guard
rifiuta di assegnarne il flusso a chi non ce l'ha.

⭐ **La regola sta sull'assegnatario, non sul verbo**: vale per la presa in carico, per l'assegnazione fatta da un altro e per
un flusso che nasce già assegnato o che passa a un altro step. Si guarda il profilo di chi riceve lo step, non di chi lo assegna. Un flusso senza
assegnatario passa.

Si giudica l'assegnazione, non le scritture dopo: se chi ha in carico lo step perde il profilo, il flusso si può ancora
completare.

---

### Codici errore

* `E_FLUSSI_PROFILO_RICHIESTO` — la risorsa umana non ha il profilo.

---

### Test

* `pratiche/test-richiesta-amministratore-verbi-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
