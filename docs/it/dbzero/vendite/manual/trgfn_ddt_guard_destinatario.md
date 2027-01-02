## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_destinatario`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
>
> Approfondimento funzioni:
>
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — la regola di chi vede il ruolo
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — §7.1, cliente e destinatario

---

### 🎯 Scopo Principale

Una bolla **senza cliente** ha il destinatario libero: il deposito, il terzista. Questo guard impedisce che sia il
cliente di un'azienda che chi scrive non vede.

---

### Perché

L'indirizzo di consegna si cerca sul ruolo del destinatario e, se manca, sul suo soggetto. Di un cliente che non si vede
non si leggono nemmeno gli indirizzi: la bolla nascerebbe con quello sbagliato, o si fermerebbe più avanti con un errore
che non indica il campo.

---

### Quando giudica

* Alla nascita della bolla, quando il destinatario cambia e quando il cliente si toglie.
* Con un billing account **tace**: il destinatario ne è la copia, e l'azienda la controlla il guard dell'emittente.
* Una bolla di prima, che non cambia destinatario, non si rigiudica.

---

### Codici errore

* `E_PADRE_INESISTENTE`, campo `destinatario_soggetto_ruolo_id` — la stessa risposta di un id che non esiste: non rivela
  che il cliente c'è, presso un'altra azienda.

---

### Test

* `db/pgtap/rls/test-rls-figli-del-ruolo-v1.sql` — il cliente di un'altra azienda rifiutato, un altro ruolo ammesso.

---

{% include-markdown "signature-core.md" %}
