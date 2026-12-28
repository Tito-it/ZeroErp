## 📘 Documentazione Concettuale – Funzione `script.fn_guard_ruolo_in_perimetro`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — la domanda a cui dà voce
> * [script.fn_trova_indirizzo](/dbzero/script/funzioni/fn_trova_indirizzo) — cerca l'indirizzo, dal ruolo e poi dal soggetto
> * [script.fn_get_contatti](/dbzero/script/funzioni/fn_get_contatti) — cerca i contatti allo stesso modo
> * [script.fn_get_conto_bancario_predefinito](/dbzero/script/funzioni/fn_get_conto_bancario_predefinito) — cerca il conto bancario
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli

---

### 🎯 Scopo Principale

Rifiuta la richiesta su un soggetto-ruolo che chi è in sessione non vede, prima che si cerchi qualunque suo dato.

---

### ⭐ Perché serve, se la policy nasconde già le righe

Alcune ricerche ripiegano: se il ruolo non ha un indirizzo, un contatto o un conto, si usa quello del soggetto. Un ruolo
**nascosto** e un ruolo **senza dati** però si somigliano: in tutti e due i casi non si trova niente. Senza questo guard
il ripiego darebbe in silenzio il dato del soggetto al posto di quello del ruolo, e nessuno saprebbe che è quello sbagliato.

---

### La risposta non rivela niente

L'errore è lo stesso di un ruolo che non esiste. Che il ruolo ci sia, ma sia di un'altra azienda, lo dice solo il
diario degli errori.

---

### Quando tace

Dove la row security non filtra chi esegue, cioè per il proprietario e per le funzioni che girano coi suoi diritti, i
figli del ruolo si leggono tutti e non c'è niente da confondere. In quel caso il perimetro lo deve controllare la
funzione che ha chiamato.

---

### Codici errore

* `E_SOGGETTO_RUOLO_NON_TROVATO`: il ruolo è fuori dal perimetro di chi è in sessione.

---

### Test

* `db/pgtap/rls/test-rls-figli-del-ruolo-v1.sql` — le ricerche di indirizzo, contatti e conto
  bancario su un ruolo di un'altra azienda danno errore, non il dato del soggetto.

---

{% include-markdown "signature-core.md" %}
