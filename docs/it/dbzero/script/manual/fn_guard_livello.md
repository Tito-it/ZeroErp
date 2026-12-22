## 📘 Documentazione Concettuale – Funzione `script.fn_guard_livello`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_livello_oggetto](/dbzero/script/funzioni/fn_resolve_livello_oggetto) — la regola che applica, la stessa del backend
> * [script.fn_area_di_oggetto](/dbzero/script/funzioni/fn_area_di_oggetto) — l'area a cui appartiene l'oggetto
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — la gemella, sull'area senza un oggetto
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il guard dell'azione di processo
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il guard delle porte riservate al super admin
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — quale guard per quale verbo

---

### 🎯 Scopo Principale

Il guard con cui un verbo di scrittura chiede che chi agisce abbia almeno un certo livello su un oggetto: si chiama nella prima riga del verbo, e se il livello non basta il verbo si ferma prima di toccare qualunque cosa.

---

### Quando si usa

È la forma per le scritture semplici su un oggetto (crea, modifica, elimina): le anagrafiche e i documenti interni di magazzino, il verbo generico del pannello di configurazione, le iscrizioni e la verifica dei soggetti, la gestione delle vesti, le righe dei documenti di vendita, i legami di distinta del catalogo. Le operazioni di processo (emetti, registra, cambia stato) chiedono invece un'azione, con `script.fn_guard_azione`; i verbi dietro un endpoint che decide sull'area, senza un oggetto, usano `script.fn_guard_livello_area`.

Il verbo dichiara l'**oggetto**, non l'area: l'area la ricava `script.fn_area_di_oggetto`, e finisce nel contesto del rifiuto.

---

### ⭐ La regola è quella del backend, tetto d'area compreso

Il livello lo decide `script.fn_resolve_livello_oggetto`, la stessa funzione che usa il backend: contesto della veste, identità OPERATORE attiva, l'area dell'oggetto a catalogo e accesa, super admin, poi il più restrittivo fra l'eccezione dell'utente sull'oggetto e il livello della sua area. L'area conta **sempre**: un'eccezione sull'oggetto può solo restringere, mai allargare oltre l'area.

---

### Che cosa risponde

| Situazione | Esito |
| --- | --- |
| il livello di chi agisce arriva al minimo | niente: il verbo prosegue |
| il livello è sotto il minimo | `E_PERMESSO_NEGATO`, lo stesso codice del backend |
| chi agisce è in una veste che non è OPERATORE | `E_PERMESSO_NEGATO` |
| l'area dell'oggetto non è a catalogo o è spenta | `E_PERMESSO_NEGATO`, anche al super admin |
| nessun utente in sessione, oggetto o minimo mancanti | `E_PERMESSO_NEGATO`: nel dubbio, no |

⚠️ **I livelli sono ordinati al contrario di come si leggono**: nel database `TUTTO` viene prima di `LETTURA`, che viene prima di `BLOCCATO`. «Arrivare al minimo» vuol dire avere un livello uguale o precedente. Il pgTAP controlla tutti e due i versi, perché un confronto scritto al contrario concederebbe tutto a chi è bloccato.

L'utente arriva come parametro: il verbo lo legge con `script.fn_utente_di_sessione`.

---

### ⚠️ Che cosa oggi non copre

**Il confronto col minimo è scritto nel corpo.** La regola «il livello arriva al minimo» ha la sua funzione, `script.fn_area_consente_azione`, ma il guard la riscrive da sé, uguale anche nel trattamento dei valori mancanti, e così fa la gemella sull'area: una correzione fatta in un punto non arriva agli altri.

---

### Codici errore

* `E_PERMESSO_NEGATO` — livello sotto il minimo, veste che non è OPERATORE, area dell'oggetto fuori catalogo o spenta, oppure utente, oggetto o minimo mancanti.

---

### Test

* `db/pgtap/script/test-fn-guard-livello-v1.sql` — l'area dell'oggetto, i due versi dell'ordine dei livelli, l'utente e il minimo mancanti, la veste diversa da OPERATORE.
* `db/pgtap/script/test-permessi-tetto-area-v1.sql` — il guard che eredita il tetto d'area.
* `db/pgtap/magazzino/test-verbi-anagrafiche-magazzino-v1.sql`, `db/pgtap/magazzino/test-verbi-documenti-interni-v1.sql` — i verbi di magazzino che lo chiamano.

---

### Note di migrazione

* 2026-09-25 — nasce col verbo generico del pannello di configurazione.
* 2026-10-04 — la regola che applica riceve il tetto d'area: l'eccezione sull'oggetto non allarga più il livello dell'area.
* 2026-12-22 — il super admin è rifiutato, come ogni operatore, su un oggetto la cui area non è a catalogo: prima passava.

---

{% include-markdown "signature-core.md" %}
