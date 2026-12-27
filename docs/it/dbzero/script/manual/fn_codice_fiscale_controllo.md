## 📘 Documentazione Concettuale – Funzione `script.fn_codice_fiscale_controllo`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_valida_codice_fiscale](/dbzero/script/funzioni/fn_valida_codice_fiscale) — la forma di un codice scritto, che confronta il sedicesimo carattere
> * [script.fn_codice_fiscale_calcolato](/dbzero/script/funzioni/fn_codice_fiscale_calcolato) — il codice intero, che lo aggiunge in fondo
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici#il-codice-fiscale-corrisponde-alla-persona) — il codice fiscale e i dati della persona

---

### 🎯 Scopo Principale

Calcola il carattere di controllo del codice fiscale italiano, il sedicesimo, dai primi quindici.

È la **sede unica** dell'algoritmo: la usano chi valida un codice scritto, chi ne propone uno e la fixture dei test. Con
due copie, un codice proposto potrebbe essere rifiutato dalla validazione.

---

### La regola

Ogni carattere vale un numero, e il valore dipende dalla posizione. Nelle posizioni pari la cifra vale se stessa e la
lettera il suo posto nell'alfabeto, con la `A` che vale zero. Nelle posizioni dispari vale una tabella fissata dalla norma.
La somma, divisa per ventisei, dà come resto la lettera.

Serve a scoprire gli errori di battitura: un carattere cambiato, o due vicini scambiati, di solito cambiano il risultato.

---

### Che cosa accetta

* Le minuscole valgono come le maiuscole.
* Un codice **omocodico**, con lettere al posto delle cifre, si calcola con la stessa regola.
* Tutto ciò che non è di quindici lettere o cifre rende un valore assente, non un errore.

Non guarda se le lettere e le cifre stanno al posto giusto: dice solo quale carattere chiude quei quindici.

---

### Test

* `db/pgtap/script/test-codice-fiscale-calcolato-v1.sql` — il carattere di controllo, anche su un corpo omocodico.

---

{% include-markdown "signature-core.md" %}
