## 📘 Documentazione Concettuale – Funzione `script.fn_porta_dell_indirizzo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte delle aziende
>
> Approfondimento funzioni:
>
> * [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — la forma dell'indirizzo con cui si confronta
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti che la porta apre al login
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — l'azienda di una domanda d'iscrizione
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

Dice da quale porta arriva una richiesta: porta l'indirizzo nella forma canonica e lo confronta con le porte
accese. Rende la porta, la sua azienda, la chiave dell'indirizzo, l'url pubblico e il percorso, oppure nessuna riga.

---

### La porta più precisa vince

Combacia una porta con la stessa chiave, oppure una porta il cui indirizzo è un prefisso che finisce a una barra:
la porta `portale.it/rossi` non apre `portale.it/rossini`. Fra più porte che combaciano vince la più lunga. Le porte
spente non si guardano.

Nessuna riga se nessuna porta accesa combacia, o se l'indirizzo non ha la forma di un indirizzo di porta.

---

### Il percorso ha la grafia della porta

Il percorso reso è quello dell'url pubblico della porta, con le maiuscole scritte dal super admin («/Rossi»; vuoto
per una porta solo host), anche quando la richiesta lo scrive in un'altra grafia. Il confronto non guarda le
maiuscole; la base della pagina e i link usano la grafia della porta.

---

### Sede unica della regola

La leggono `script.fn_vesti_della_porta` (le vesti offerte al login), `anagrafiche.fn_registra_iscrizione`
(l'azienda di una domanda d'iscrizione) e il backend: la base della pagina e i link che nascono da una richiesta si
scrivono con l'url della porta, mai con l'host grezzo. Si chiama anche senza utente in sessione.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` — l'indirizzo uguale e il prefisso fino a una barra; la porta
  più lunga vince; spenta la più lunga risponde la più corta; un indirizzo sconosciuto non rende righe.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — il percorso con la grafia della porta; la porta solo
  host col percorso vuoto; una porta spenta non si trova.

---

### Note di migrazione

* 2026-12-04 — prende il posto di `script.fn_azienda_della_porta`, ritirata: oltre all'azienda rende la porta, il
  suo url e il percorso.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
