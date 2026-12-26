## 📘 Documentazione Concettuale – Funzione `script.fn_veste_della_sessione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti, sotto row level security
>
> Approfondimento funzioni:
>
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola di una veste che vale oggi
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti offerte al login, con le stesse colonne
>
> Guide:
>
> * [Contratto GUC applicazione](/guide/contratto-guc-app) — le GUC che il backend scrive dopo aver letto la veste
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — una credenziale, più vesti

---

### 🎯 Scopo Principale

Rivalida la veste di una sessione aperta: rende la veste se è della credenziale ed è utilizzabile oggi, nessuna riga
altrimenti. Il backend la chiede a ogni richiesta autenticata, prima di scrivere le GUC della sessione.

---

### Una riga, o nessuna

Rende il tipo della veste, il ruolo anagrafico e l'azienda, le stesse colonne delle vesti offerte al login
(`script.fn_vesti_della_porta`). Non rende niente, senza errore, in tutti i casi in cui la sessione non deve
valere:

* la veste è di un'altra credenziale;
* la veste non è utilizzabile oggi (`script.fn_veste_utilizzabile`: spenta, fuori dalle sue date, col soggetto
  spento o, per l'operatore umano, col rapporto chiuso);
* la veste o la credenziale mancano.

Il backend la chiede a ogni richiesta autenticata e dove la sessione deve ancora valere: il refresh del token, il
secondo fattore, il cambio password. Una veste che smette di valere non si trova più alla richiesta successiva.

---

### ⭐ Perché gira come proprietario

Quando il backend la chiede, le GUC della sessione non sono ancora scritte: è proprio la veste che deve dire che
cosa scriverci. Senza GUC, la row level security delle vesti non mostrerebbe le vesti `CLIENTE`, e la sessione di
un cliente non si potrebbe rivalidare. Per questo è `SECURITY DEFINER`, col `search_path` fissato; il controllo
che la veste sia della credenziale lo fa lei.

---

### Test

* `db/pgtap/script/test-fn-veste-della-sessione-v1.sql` — la forma (proprietario, `search_path`, eseguibile
  dall'app e non da `PUBLIC`); dalla sessione vuota la tabella letta direttamente non mostra la veste del cliente,
  la funzione sì; la veste di un'altra credenziale e la veste spenta non rendono righe.
* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — risponde come la regola di utilizzabilità.

---

### Note di migrazione

* 2026-12-04 — nasce con l'area clienti, quando le vesti `CLIENTE` entrano dalle porte delle aziende.

---

{% include-markdown "signature-core.md" %}
