## 📘 Documentazione Concettuale – Funzione `script.fn_get_permessi_effettivi_aree`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — il catalogo delle aree, riconosciute dal loro schema
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — l'override individuale su un'area, nel suo periodo di validità
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_livello_area](/dbzero/script/funzioni/fn_resolve_livello_area) — il livello su un'area sola, che legge da qui
> * [script.fn_get_user_permissions_map](/dbzero/script/funzioni/fn_get_user_permissions_map) — la mappa d'area di `/me/`, che legge da qui
> * [script.fn_get_permessi_riepilogo_aree](/dbzero/script/funzioni/fn_get_permessi_riepilogo_aree) — il riepilogo della lista operatori, che legge da qui
> * [script.fn_get_permessi_ereditati_aree](/dbzero/script/funzioni/fn_get_permessi_ereditati_aree) — ciò che l'operatore avrebbe dal solo profilo
> * [script.fn_get_permessi_effettivi_oggetti](/dbzero/script/funzioni/fn_get_permessi_effettivi_oggetti) — la sede gemella per gli oggetti
> * [script.fn_get_permessi_effettivi_azioni](/dbzero/script/funzioni/fn_get_permessi_effettivi_azioni) — la sede gemella per le azioni
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — la catena d'area e il tetto

---

### 🎯 Scopo Principale

È l'unico posto in cui è scritta la catena che decide il livello d'accesso di un operatore su un'area funzionale. Chi vuole il livello su un'area, la mappa di tutte le aree o il riepilogo di più operatori legge da qui, e per questo dicono sempre la stessa cosa.

Per ogni area restituisce il livello che vale e i pezzi da cui nasce: l'override scritto, il livello ereditato dal profilo e da quale profilo arriva.

---

### La catena, nell'ordine

1. **Contesto**: se la sessione dichiara una veste che non è OPERATORE, BLOCCATO.
2. **Identità**: senza una veste OPERATORE utilizzabile, BLOCCATO.
3. **Il catalogo**: un'area che `config.aree_funzionali` non ha, o che è spenta, è BLOCCATO per tutti, super admin compreso.
4. **Super admin**: TUTTO su ogni altra area.
5. **Override individuale**: se l'operatore ha un override sull'area valido alla data operativa, vale quello.
6. **Ereditato dal profilo**: il livello che dà il profilo più specifico della sola veste OPERATORE.
7. **Default**: BLOCCATO.

Il catalogo viene prima del super admin apposta: un nome d'area sbagliato nel chiamante si vede con qualunque utente, e un'area spenta è spenta per tutti.

---

### Che cosa dice, area per area

| Colonna | Che cosa dice |
| --- | --- |
| `area_id`, `area_schema_db` | L'area. Se è stata chiesta per nome e il catalogo non l'ha, l'id è vuoto. |
| `accesa` | L'area è a catalogo ed è attiva. |
| `livello_override` | L'override valido oggi, così com'è scritto: si legge anche quando non decide (super admin, veste spenta, area spenta). |
| `livello_ereditato`, `profilo_*` | Ciò che darebbe il solo profilo, e quale profilo lo dà. |
| `livello` | Il livello che vale, dopo tutta la catena. Non è mai vuoto. |
| `scelto` | Vero se sull'area c'è una scelta di qualcuno (un override valido o un profilo che la copre), falso se il livello è solo il default. |

`scelto` distingue «BLOCCATO perché nessuno ha deciso» da «BLOCCATO perché qualcuno l'ha deciso»: il livello da solo non lo dice.

---

### Tutte le aree o una sola

* **Senza area**: una riga per ogni area del catalogo, accese e spente. Chi vuole solo le accese filtra su `accesa`.
* **Con un'area**: sempre una riga, anche se il catalogo non ha quell'area. Così chi chiede un nome sbagliato riceve BLOCCATO e non un insieme vuoto da interpretare.

---

### ⛔ Il livello non filtra le righe

Il livello d'area decide che cosa l'operatore può fare, non quali righe vede: non entra nelle policy di riga.

---

### La premessa: l'operatore nel contesto

I primi due passi (il contesto e l'identità) e la domanda sul super admin sono una chiamata sola, a [fn_operatore_nel_contesto](/dbzero/script/funzioni/fn_operatore_nel_contesto), la stessa per le tre catene. **Una veste di contesto con un valore che non è un ruolo applicativo** non è una veste «non OPERATORE»: è un difetto di chi ha scritto la sessione, e la chiamata si ferma con `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Test

* `db/pgtap/script/test-permessi-effettivi-aree-v1.sql` — la catena passo per passo su aree costruite, l'area spenta, l'area fuori catalogo, il contesto, e l'uguaglianza dei tre lettori con questa sede.
* `db/pgtap/script/test-permessi-tetto-area-v1.sql` — resolver e mappa leggono da qui e non toccano gli override.
* `db/pgtap/script/test-fn-get-permessi-ereditati-v1.sql` — l'ereditato della sola veste OPERATORE.

---

### Note di migrazione

* 2026-12-23 — nasce come sede unica della catena d'area: prima la catena era scritta sia nel livello su un'area sola sia nella mappa di `/me/`, e una correzione fatta in una non arrivava all'altra.
* 2026-12-24 — la premessa passa a `script.fn_operatore_nel_contesto`; la veste di contesto fuori dall'elenco delle vesti dà il codice di dominio al posto dell'errore grezzo di conversione (`20261224-27`).

---

{% include-markdown "signature-core.md" %}
