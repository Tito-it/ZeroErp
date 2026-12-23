## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_livello_area`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — le aree, riconosciute dal loro schema
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — l'override individuale su un'area, nel suo periodo di validità
>
> Approfondimento funzioni:
>
> * [script.fn_get_permessi_effettivi_aree](/dbzero/script/funzioni/fn_get_permessi_effettivi_aree) — la sede della catena d'area, da cui legge
> * [script.fn_has_identita_attiva](/dbzero/script/funzioni/fn_has_identita_attiva) — l'operatore ha una veste OPERATORE attiva?
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — il super admin scavalca la catena
> * [script.fn_get_permessi_ereditati_aree](/dbzero/script/funzioni/fn_get_permessi_ereditati_aree) — ciò che l'operatore avrebbe dal solo profilo
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il guard d'area dei verbi di scrittura, che la legge
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la catena degli oggetti, che ne fa il tetto
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la catena delle azioni, che ne fa il tetto
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena d'area e il tetto

---

### 🎯 Scopo Principale

Dice il livello d'accesso di un operatore su un'area funzionale: tutto, lettura o bloccato.

Lo leggono il guard d'area dei verbi, le catene degli oggetti e delle azioni (per cui l'area è il tetto) e il controllo del backend.

Non calcola niente da sé: chiede l'area alla sede della catena, `fn_get_permessi_effettivi_aree`, e ne rende il livello. Un'area non indicata dà BLOCCATO.

---

### La catena, nell'ordine

È quella della sede, riportata qui per chi arriva da un guard:

1. **Contesto**: se la sessione dichiara una veste che non è OPERATORE, BLOCCATO.
2. **Identità**: senza una veste OPERATORE attiva, BLOCCATO.
3. **Il catalogo**: un'area che `config.aree_funzionali` non ha, o che è spenta (`attivo` falso), è BLOCCATO per tutti, super admin compreso.
4. **Super admin**: TUTTO su ogni altra area.
5. **Override individuale**: se l'operatore ha un override sull'area valido alla data operativa, vale quello.
6. **Ereditato dal profilo**: il livello che dà il profilo più specifico della sola veste OPERATORE (personale, poi reparto, poi tipo di veste), da `fn_get_permessi_ereditati_aree`.
7. **Default**: BLOCCATO.

Il catalogo viene prima del super admin apposta: un nome d'area sbagliato nel chiamante si vede con qualunque utente, e un'area spenta è spenta per tutti. Riaccesa l'area, i livelli tornano quelli di prima.

La data che decide se un override vale è la data operativa, non la data di sistema: un test o un ricalcolo che sposta la data operativa vede gli override di quel giorno.

---

### ⛔ Il livello non filtra le righe

Il livello d'area decide che cosa l'operatore può fare, non quali righe vede: non entra nelle policy di riga. Chi deve chiedere il permesso prima di scrivere usa i guard (`fn_guard_livello_area`, o `fn_guard_livello` quando c'è un oggetto).

---

### ⚠️ Che cosa oggi non copre

* **Una veste di contesto con un valore che non è un ruolo applicativo** non dà BLOCCATO come le altre vesti non OPERATORE: la lettura del contesto si interrompe con un errore grezzo di conversione.

---

### Test

* `db/pgtap/script/test-permessi-effettivi-aree-v1.sql`: il livello è quello della sede, per ogni operatore e area; area non indicata.
* `db/pgtap/script/test-permessi-funzioni-risoluzione.sql`: la catena passo per passo.
* `db/pgtap/script/test-permessi-tetto-area-v1.sql`: il super admin è BLOCCATO su un'area fuori catalogo e ha TUTTO su una che c'è; l'area spenta è BLOCCATO per tutti, e riaccesa torna.
* `db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql`: l'ereditato della sola veste OPERATORE, uguale a ciò che la catena legge.
* `db/pgtap/script/test-fn-resolve-regression-operatore.sql`: il livello di operatori noti.

---

### Note di migrazione

* 2026-04-21 — entra il controllo della veste di contesto: una sessione in un'altra veste non riceve i permessi da operatore.
* 2026-05-04 — i profili si leggono dal modello generale dei profili d'accesso, al posto dei profili di reparto separati.
* 2026-09-25 — l'ereditato si legge dalla sua sede, e conta solo la veste OPERATORE: prima contavano i profili di tutte le vesti dell'utente.
* 2026-12-21 — il super admin ha TUTTO solo sulle aree a catalogo, e un'area spenta è chiusa a tutti.
* 2026-12-23 — la catena si legge dalla sua sede, `fn_get_permessi_effettivi_aree`: prima era scritta qui e, in copia, nella mappa d'area di `/me/`.

---

{% include-markdown "signature-core.md" %}
