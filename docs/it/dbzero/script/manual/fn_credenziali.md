## 📘 Documentazione Concettuale – Funzione `script.fn_credenziali`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la legge per la scheda «Altri accessi»
> * [anagrafiche.vw_accessi_sistema](/dbzero/anagrafiche/views/vw_accessi_sistema) — la legge per gli accessi di sistema
> * [vendite.vw_recuperi_numeri](/dbzero/vendite/views/vw_recuperi_numeri) — la legge per il nome di chi ha fatto un recupero di numeri
>
> Approfondimento funzioni:
>
> * [script.fn_get_auth_user_stato](/dbzero/script/funzioni/fn_get_auth_user_stato) — la gemella che risponde per una credenziale
> * [script.fn_categoria_accesso](/dbzero/script/funzioni/fn_categoria_accesso) — con cui le viste ripartiscono l'elenco

---

### 🎯 Scopo Principale

Elenca tutte le credenziali di Django, anche spente e senza alcuna veste, con nome utente, email, nome, cognome, stato e ultimo accesso.

Le stringhe vuote che Django usa al posto di un valore mancante arrivano come assenti. Non escono password né i flag di
Django che il database non governa. Nessun filtro: chi legge decide che cosa mostrare.

---

### ⭐ Perché una funzione e non una vista

Le credenziali senza veste non stanno in nessuna tabella del database: l'unica sorgente che le elenca è Django. Una
vista che nominasse le tabelle di Django dipenderebbe da loro già alla creazione, ma quelle tabelle le crea Django dopo
le migrazioni del database. Il corpo di una funzione risolve i nomi solo quando gira: le viste dell'area «Accessi»
passano da qui.

---

### Test

* `test-area-accessi-v1.sql` — le viste dell'area «Accessi».
* `test-accessi-altri-costo-sulla-pagina-v1.sql` — «Altri accessi» calcola solo per le righe mostrate.

---

### Note di migrazione

* 2026-10-02 — nasce con l'area «Accessi».

---

{% include-markdown "signature-core.md" %}
