## 📘 Documentazione Concettuale – Funzione `script.fn_porta_indirizzo_canonico`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — la chiave `indirizzo`, che deriva dall'url con questa funzione
>
> Approfondimento funzioni:
>
> * [script.fn_porta_url_canonico](/dbzero/script/funzioni/fn_porta_url_canonico) — la forma dell'url pubblico, che si verifica con questa
> * [script.fn_porta_dell_indirizzo](/dbzero/script/funzioni/fn_porta_dell_indirizzo) — il confronto di una richiesta con le porte
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) — l'apertura di una porta
> * [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — la modifica di una porta
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

Porta l'indirizzo di una porta (un host, o un host più un percorso) nella forma canonica, quella su cui si
confrontano le porte. Rende niente se l'indirizzo non ha la forma di un indirizzo di porta.

---

### Che cosa non conta nel confronto

La forma canonica è minuscola, e toglie:

* lo schema, la query e il frammento;
* dall'host: la porta di rete, il punto finale del nome e il «www.» in testa (`www.x.it` è `x.it`);
* dal percorso: le barre doppie e la barra finale.

---

### Quando un indirizzo non è un indirizzo di porta

Rende niente per un indirizzo vuoto o di soli spazi, con le credenziali nell'host, con caratteri fuori dalle
etichette di un nome (lettere, cifre, trattini non in testa né in coda), con un percorso che ha caratteri non
ammessi o segmenti «.» e «..», o più lungo di 255 caratteri.

---

### Sede unica della chiave

La usano il controllo della tabella delle porte, per cui la chiave `indirizzo` deriva dall'url pubblico, i due
verbi che scrivono le porte, `script.fn_porta_url_canonico` (un url è un indirizzo di porta se ha una forma
canonica) e `script.fn_porta_dell_indirizzo`. Non legge tabelle, ed è `IMMUTABLE`.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` — le forme buone (schema, «www.», porta di rete, maiuscole,
  query, frammento), le forme senza porta, l'idempotenza.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — la chiave è la forma canonica dell'url.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
