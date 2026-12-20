## 📘 Documentazione Concettuale – Funzione `script.fn_arrotonda_importo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.articolo_regole_fatturazione](/dbzero/vendite/tabelle/articolo_regole_fatturazione) — decimali e metodo per articolo
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — decimali e metodo dell'emittente per utility
> * [config.utilities](/dbzero/config/tabelle/utilities) — il valore di sistema dell'utility
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_fatture_righe_importo](/dbzero/vendite/funzioni/trgfn_fatture_righe_importo) — l'importo della riga di fattura
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il totale a pagare
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — la quota delle rate
> * [vendite.fn_parametri_importo_riga](/dbzero/vendite/funzioni/fn_parametri_importo_riga) — decimali e metodo della riga
> * [anagrafiche.fn_parametri_importo_utility](/dbzero/anagrafiche/funzioni/fn_parametri_importo_utility) — decimali e metodo del totale
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile pieno, che si arrotonda qui
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — l'importo di riga e il totale a pagare

---

### 🎯 Scopo Principale

Arrotonda un importo secondo i decimali e il metodo configurati, in un punto solo per tutto il
database. È il meccanismo: la politica, cioè quali decimali e quale metodo, è di chi la chiama.

La usano l'importo della riga di fattura, il totale a pagare della fattura e la quota delle rate
delle scadenze.

---

### Quattro metodi, un vocabolario

| Metodo | Comportamento | A due decimali |
| --- | --- | --- |
| `UP` | allontana da zero | 2,001 diventa 2,01; −2,001 diventa −2,01 |
| `DOWN` | avvicina a zero | 2,009 diventa 2,00; −2,009 diventa −2,00 |
| `HALF_UP` | sul mezzo allontana da zero | 2,005 diventa 2,01; −2,005 diventa −2,01 |
| `HALF_DOWN` | sul mezzo avvicina a zero | 2,005 diventa 2,00; −2,005 diventa −2,00 |

È lo stesso vocabolario che i vincoli ammettono su ogni colonna che configura un metodo
d'arrotondamento (regole dell'articolo, emittente, emittente per utility, utility, termini di
pagamento). Il metodo si legge senza badare a maiuscole e spazi.

---

### ⛔ Nessun default silenzioso

Un metodo non riconosciuto, o un numero di decimali negativo, si ferma con un errore: un helper
fiscale non indovina. Un ripiego muto su `HALF_UP` farebbe uscire con un refuso di configurazione un
importo «giusto» che nessuno nota.

Un valore nullo in ingresso dà un risultato nullo: guardare i parametri spetta ai chiamanti, che si
fermano da sé quando la configurazione manca.

La funzione non è immutabile perché l'errore passa dal canale di log; non serve che lo sia, nessun
indice né colonna generata la usa.

---

### ⚠️ Due arrotondamenti diversi, da non confondere

| Che cosa si arrotonda | Da dove vengono decimali e metodo |
| --- | --- |
| Importo di **riga** di fattura | le regole dell'articolo; senza, i parametri effettivi dell'emittente per l'utility della fattura |
| **Totale a pagare** | i parametri effettivi dell'emittente per l'utility (la riga dell'emittente se c'è, altrimenti il valore di sistema dell'utility), con il saldo riportato fra documenti |

La prima politica riguarda quanto vale una riga, la seconda quanto il cliente deve pagare:
unificarle sarebbe un errore.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — decimali negativi, o metodo fuori dal vocabolario.

---

### Test

* `db/pgtap/vendite/test-fatture-righe-importo-e-kit-v1.sql` — l'importo di riga e il metodo
  sconosciuto che si ferma.
* `db/pgtap/vendite/test-parametri-importo-utility-v1.sql` — il totale arrotondato coi parametri
  effettivi.

---

### Note di migrazione

* 2026-07-28 — nasce estraendo il calcolo che viveva dentro il ricalcolo dei totali della fattura.
  Il metodo era configurabile in quattro punti, ognuno con un insieme diverso di valori: il
  vocabolario si unifica sui quattro metodi di oggi. Spariscono `CEIL`/`FLOOR`, che sui valori non
  negativi coincidevano con `UP`/`DOWN`, e `HALF_EVEN`, ammesso da due vincoli ma mai implementato.
  Sui negativi il comportamento resta quello di prima.
* 2026-10-21 — anche il ricalcolo dei totali la usa al posto della sua copia, e l'importo di riga
  senza regole dell'articolo non prende più il letterale «due decimali, `HALF_UP`» ma i parametri
  effettivi dell'emittente.

---

{% include-markdown "signature-core.md" %}
