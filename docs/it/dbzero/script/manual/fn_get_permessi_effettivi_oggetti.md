## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_effettivi_oggetti`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) — il catalogo degli oggetti su cui si può mettere un override
> * [config.user_override_oggetti](/dbzero/config/tabelle/user_override_oggetti) — l'override individuale su un oggetto, nel suo periodo di validità
>
> Approfondimento funzioni:
>
> * [script.fn_area_di_oggetto](/dbzero/script/funzioni/fn_area_di_oggetto) — l'area a cui appartiene l'oggetto
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — il livello dell'operatore su quell'area
> * [script.fn_livello_con_tetto_area](/dbzero/script/funzioni/fn_livello_con_tetto_area) — la regola del tetto: il più restrittivo fra override e area
> * [script.fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — il controllo puntuale, che legge da qui
> * [script.fn_get_user_object_permissions_map](/dbzero/script/funzioni/fn_get_user_object_permissions_map) — la mappa degli oggetti di `/me/`, che legge da qui
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la gemella sulle azioni
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena, il tetto d'area e la sede unica

---

### 🎯 Scopo Principale

Dice, per un operatore e per ogni oggetto (una tabella, un modello), che livello ha davvero su quell'oggetto, e se un override sull'oggetto è stato fermato dall'area.

È la sede unica della catena degli oggetti: il controllo puntuale (`fn_resolve_livello_oggetto`, e con lui il guard dei verbi di scrittura), la mappa di `/me/`, il riepilogo per area e il pannello permessi del backend la leggono da qui.

---

### ⭐ L'area è un tetto

Un override su un oggetto **può solo restringere** il livello della sua area, mai allargarlo: il livello effettivo è il più restrittivo fra i due. Senza override vale l'area.

| Area | Override sull'oggetto | Effettivo | Fermato dall'area |
| --- | --- | --- | --- |
| BLOCCATO | TUTTO | BLOCCATO | sì |
| LETTURA | TUTTO | LETTURA | sì |
| TUTTO | BLOCCATO | BLOCCATO | no |
| TUTTO | nessuno | TUTTO | no |

L'area è quella **dell'oggetto**, ricavata da `fn_area_di_oggetto`, non quella che dice il chiamante: un'area sbagliata sarebbe un tetto sbagliato.

Prima del tetto vengono i casi che lo scavalcano: una veste di contesto che non è OPERATORE e l'assenza di una veste OPERATORE attiva danno BLOCCATO; un oggetto la cui area **non è a catalogo** (`config.aree_funzionali` non la ha) o è **spenta** (`attivo` falso) è BLOCCATO per tutti, super admin compreso: un nome sbagliato nel chiamante si vede con qualunque utente; poi il super admin ha TUTTO.

---

### Una restrizione fermata dall'area resta dormiente

`limitato_da_area` è vero quando l'override chiedeva più dell'area e il tetto lo ha fermato. L'override resta scritto: se l'area si riapre, torna a valere. Le colonne `livello_override`, `livello_area` e `livello_specifico` (la catena senza tetto) servono al pannello per mostrare da dove viene il livello.

---

### Tutto il catalogo o un oggetto solo

Senza oggetto restituisce una riga per ogni oggetto del catalogo degli override: un override esiste solo per un oggetto a catalogo. Con un oggetto restituisce una riga sola, che l'oggetto sia a catalogo o no; fuori dal catalogo degli override vale il livello della sua area, se l'area è a catalogo e accesa.

---

### La premessa: l'operatore nel contesto

I primi due passi (il contesto e l'identità) e la domanda sul super admin sono una chiamata sola, a [fn_operatore_nel_contesto](/dbzero/script/funzioni/fn_operatore_nel_contesto), la stessa per le tre catene. **Una veste di contesto con un valore che non è un ruolo applicativo** non è una veste «non OPERATORE»: è un difetto di chi ha scritto la sessione, e la chiamata si ferma con `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Test

`db/pgtap/script/test-permessi-tetto-area-v1.sql`: il tetto sugli oggetti, l'area ricavata dall'oggetto, l'override dormiente, l'oggetto di un'area spenta o fuori catalogo chiuso a tutti, e che i lettori leggano da questa sede.

---

### Note di migrazione

* 2026-10-04 — nasce come sede unica della catena degli oggetti, quando entra il tetto d'area: fino ad allora l'override sull'oggetto prevaleva sull'area anche allargandola.
* 2026-12-21 — l'oggetto di un'area spenta è BLOCCATO anche per il super admin.
* 2026-12-22 — anche l'oggetto la cui area non è a catalogo: prima il super admin vi aveva TUTTO.
* 2026-12-24 — la premessa passa a `script.fn_operatore_nel_contesto`; la veste di contesto fuori dall'elenco delle vesti dà il codice di dominio al posto dell'errore grezzo di conversione (`20261224-27`).

---

{% include-markdown "signature-core.md" %}
