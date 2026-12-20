## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_effettivi_azioni`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.azioni_processo](/dbzero/config/tabelle/azioni_processo) — il catalogo delle azioni, con l'area e il livello minimo che ciascuna chiede
> * [config.user_override_azioni](/dbzero/config/tabelle/user_override_azioni) — l'override individuale di un'azione, nel suo periodo di validità
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_ereditati_azioni](/dbzero/script/funzioni/fn_get_permessi_ereditati_azioni) — ciò che l'operatore avrebbe dal solo profilo
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — il livello dell'operatore sull'area dell'azione
> * [script.fn_area_consente_azione](/dbzero/script/funzioni/fn_area_consente_azione) — la regola del tetto: il livello d'area arriva al minimo?
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — il controllo puntuale, che legge da qui
> * [script.fn_get_user_actions_map](/dbzero/script/funzioni/fn_get_user_actions_map) — la mappa delle azioni di `/me/`, che legge da qui
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la gemella sugli oggetti
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena, il tetto d'area e la sede unica

---

### 🎯 Scopo Principale

Dice, per un operatore e per ogni azione di processo, se l'azione la può eseguire e, quando non può per colpa dell'area, che è l'area a fermarla.

È la sede unica della catena delle azioni: il controllo puntuale (`fn_check_azione_processo`), la mappa di `/me/` (`fn_get_user_actions_map`), il riepilogo per area e il pannello permessi del backend la leggono da qui, e non possono dare risposte diverse.

---

### La catena, nell'ordine

1. **Contesto**: se la sessione dichiara una veste che non è OPERATORE, tutto è negato.
2. **Identità**: senza una veste OPERATORE attiva, tutto è negato.
3. **Super admin**: tutto è abilitato, **prima** del tetto d'area.
4. **La concessione senza tetto** (`abilitata_specifica`): l'override individuale valido alla data operativa; altrimenti ciò che dà il profilo (`fn_get_permessi_ereditati_azioni`); altrimenti negata.
5. **Il tetto d'area**: l'azione vale solo se il livello dell'operatore sull'area dell'azione arriva al minimo che l'azione dichiara. Vale qualunque sia la fonte del punto 4, override o profilo.

---

### ⭐ Una concessione fermata dall'area resta dormiente

`limitata_da_area` è vera quando il punto 4 dice sì e il punto 5 dice no: l'override o il profilo c'è, ma l'area chiusa lo tiene fermo. Non si cancella: se l'area si riapre (scade un override d'area, cambia il profilo o il reparto), la concessione torna a valere. Il pannello lo mostra, perché chi configura capisca perché un'azione concessa non funziona.

---

### Tutto il catalogo o un'azione sola

Senza codename restituisce una riga per ogni azione del catalogo, attive e spente: la colonna `attivo` la passa al chiamante, e la mappa di `/me/` tiene solo le attive. Con un codename restituisce una riga sola, anche quando il codename non è nel catalogo.

---

### ⚠️ Che cosa oggi non copre

* **Un codename fuori catalogo, per il super admin, risulta abilitato.** Il ramo del super admin non guarda se l'azione esiste: per lui un codename sbagliato è concesso, per ogni altro operatore è negato. Così un chiamante che sbaglia il nome se ne accorge solo provando con un operatore normale. Un verbo che usa il guard dell'azione lo ferma comunque, perché il guard rifiuta l'azione che il catalogo non ha; il controllo puntuale del backend no.
* **Una veste di contesto con un valore che non è un ruolo applicativo** non è rifiutata come le altre vesti non OPERATORE: la lettura del contesto si interrompe con un errore grezzo di conversione invece di negare tutto.

---

### Test

* `db/pgtap/script/test-permessi-tetto-area-v1.sql`: la catena col tetto, la concessione dormiente, il super admin prima del tetto, e che i lettori leggano da questa sede.
* `db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: la parte che viene dal profilo.

---

### Note di migrazione

* 2026-10-04 — nasce come sede unica della catena delle azioni, quando entra il tetto d'area: il controllo puntuale e la mappa smettono di avere ciascuno la propria copia.

---

{% include-markdown "signature-core.md" %}
