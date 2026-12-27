## 📘 Documentazione Concettuale – Funzione `script.fn_e_ruolo_cliente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo di cui si chiede il tipo
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il tipo, col suo codice interno
>
> Approfondimento funzioni:
>
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — la domanda completa: chi è in sessione vede questo ruolo?
> * [script.fn_scope_ruolo_perimetro](/dbzero/script/funzioni/fn_scope_ruolo_perimetro) — l'altra metà della regola nelle policy
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli

---

### 🎯 Scopo Principale

Dice se un soggetto-ruolo è di tipo cliente.

È la prima domanda di chi decide chi vede contatti, indirizzi e conti bancari di un ruolo. Solo il ruolo **cliente** è di
un'azienda, attraverso i suoi billing account; gli altri ruoli si vedono da ogni azienda, e per loro il perimetro non si
guarda.

---

### Chi la legge

Le policy dei figli del ruolo (contatti, indirizzi, conti bancari) e
[`script.fn_ruolo_in_perimetro`](/dbzero/script/funzioni/fn_ruolo_in_perimetro).

---

### Un ruolo che non c'è non è un cliente

Per un ruolo assente o inesistente la risposta è no. La policy allora lascia passare la riga, e a fermarla è il vincolo
giusto, l'obbligo della colonna o la chiave esterna: chi scrive legge che il ruolo manca, non che gli è vietato.

---

{% include-markdown "signature-core.md" %}
