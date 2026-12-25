## 📘 Documentazione Concettuale – Funzione `script.fn_credenziale_bloccata`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.credenziali](/dbzero/config/tabelle/credenziali) — dove sta il blocco
> * [script.fn_blocca_credenziale](/dbzero/script/funzioni/fn_blocca_credenziale) · [script.fn_sblocca_credenziale](/dbzero/script/funzioni/fn_sblocca_credenziale) — chi lo mette e chi lo toglie
> * [script.fn_check_blocco_login](/dbzero/script/funzioni/fn_check_blocco_login) — il controllo completo, prima della password

---

### 🎯 Scopo Principale

Dice se un **amministratore** ha bloccato una credenziale. Serve a chi apre o rinnova una sessione.

---

### ⛔ Freno e attesa non contano

Il freno sulla macchina e l'attesa crescente nascono dalle password sbagliate, anche di uno
sconosciuto. Se contassero al rinnovo, chi attacca chiuderebbe le sessioni del titolare. Prima della
password li giudica `fn_check_blocco_login`; qui vale solo una decisione con un autore.

---

### Quando si chiama

Dopo aver preso il lucchetto delle sessioni della credenziale. Letta prima, può rispondere «no» un
istante prima che il blocco sia confermato.

Una credenziale senza riga in `config.credenziali` non è bloccata.

---

### Codici errore

* `E_AUTH_CHIAMATA_NON_VALIDA` — credenziale assente o non positiva: non è un «no».

---

### Test

* `db/pgtap/config/test-credenziale-blocco-admin-v1.sql`, casi 17-21.

{% include-markdown "signature-core.md" %}
