## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_ddt_riga_richiede_prezzo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — dove decide se il controllo del prezzo zero scatta
> * [config.causali_trasporto](/dbzero/config/tabelle/causali_trasporto) — dove sta scritto se la bolla vende
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_componenti_init](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_init) — la stessa domanda, quando scrive i componenti
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — il controllo del prezzo zero, comune a più documenti

---

### 🎯 Scopo Principale

Dice se la riga di bolla appartiene a un documento che vende, cioè se la causale di trasporto della sua bolla è fatturabile.

Serve a decidere se pretendere un prezzo. Un componente obbligatorio a prezzo zero è un difetto su una vendita, e non significa niente su un conto visione: questa funzione distingue i due
casi, così chi se lo chiede non deve saperlo da sé.

---

### Le risposte, comprese le due non ovvie

| Situazione | Risposta | Perché |
| --- | --- | --- |
| causale fatturabile | sì | il documento vende: il prezzo serve |
| causale non fatturabile | no | il documento non vende: il prezzo non ha oggetto |
| causale assente, in bozza | no | l'operatore non ha ancora dichiarato l'intento, e non si inventa. Ci pensa l'emissione |
| riga che non si legge, o id non valido | **sì** | nel dubbio si resta severi |

---

### ⚠️ Nel dubbio, severa

La funzione gira sotto la policy di riga. Una riga che non trova può non esistere o può non essere visibile, e da dentro le due cose non si distinguono.

Dei due errori possibili, uno costa una richiesta di prezzo dove non serviva. L'altro lascia passare uno zero su un documento che vende, e quello arriva in fattura. Non sono equivalenti.

⛔ Per saperlo si guarda se la ricerca **ha trovato** una riga, non una variabile accesa prima di cercare: una ricerca senza risultati svuota le variabili, e la funzione risponderebbe «no», il contrario di
ciò che deve fare.

---

### Non solleva, e gira con i permessi di chi chiama

È una domanda: non scrive e non dà errori, nemmeno per un parametro sbagliato. ⛔ Non deve girare con i permessi del proprietario: la risposta severa rende inutile scavalcare la policy.

---

### ⭐ Perché è una funzione a sé

Il controllo del prezzo zero è condiviso dai componenti di più documenti. Insegnargli la causale di trasporto, che esiste solo per la bolla, metterebbe il fatto di un dominio dentro un oggetto comune, e un
errore lì toccherebbe anche preventivi, ordini e contratti.

Così il codice comune resta com'è, e cambia solo **quando** viene chiamato: sulla tabella dei componenti di bolla il controllo scatta se questa funzione risponde sì.

---

### Test

* `db/pgtap/vendite/test-ddt-componenti-senza-prezzo-v1.sql` — il divieto del prezzo zero segue la causale.

---

### Note di migrazione

* 2026-08-19 — nasce col kit che viaggia senza prezzo (brief-ddt-righe-senza-prezzo).

---

{% include-markdown "signature-core.md" %}
