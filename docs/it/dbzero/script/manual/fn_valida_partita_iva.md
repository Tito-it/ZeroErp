## 📘 Documentazione Concettuale – Funzione `script.fn_valida_partita_iva`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la partita IVA del soggetto
>
> Approfondimento funzioni:
>
> * [script.fn_validate_cf_piva_it](/dbzero/script/funzioni/fn_validate_cf_piva_it) — la validazione dei codici di un soggetto italiano, l'unica che la chiama
> * [script.fn_valida_codice_fiscale](/dbzero/script/funzioni/fn_valida_codice_fiscale) — la gemella per il codice fiscale di persona
> * [dbops.fn_pgtap_piva_libera](/dbzero/dbops/funzioni/fn_pgtap_piva_libera) — la fixture dei pgTAP che costruisce una partita IVA valida
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — presenza e formato della partita IVA

---

### 🎯 Scopo Principale

Risponde a una domanda: la partita IVA italiana è formalmente valida? Rende vero o falso, mai un errore.

È la sede unica dell'algoritmo del carattere di controllo della partita IVA: nessun'altra funzione lo ricopia.

---

### La forma e il carattere di controllo

1. **La forma.** Undici cifre, niente altro. Un valore assente, più corto, più lungo o con un carattere che non è
   una cifra è falso.
2. **Il carattere di controllo.** Sulle prime dieci cifre le posizioni dispari valgono la cifra, quelle pari il
   doppio della cifra, diminuito di nove se supera nove. L'undicesima cifra deve essere quella che porta la somma
   al multiplo di dieci successivo.

Vale anche per il codice fiscale di una persona giuridica, che ha la stessa forma: lo decide
[`script.fn_validate_cf_piva_it`](/dbzero/script/funzioni/fn_validate_cf_piva_it) col formato `NUM_11` della
natura.

---

### Che cosa non fa

* Non dice se la partita IVA esiste o è attiva: è un controllo formale, non una consultazione dell'anagrafe
  tributaria.
* Non normalizza: la forma del valore (maiuscole, niente spazi) la dà prima il trigger di normalizzazione del
  soggetto.
* Non solleva: il rifiuto con il codice e il campo lo scrive chi la chiama.

---

### Test

Nessun pgTAP la prova direttamente, né prova il rifiuto `E_PIVA_NON_VALIDA` del validatore che la usa. La usa la
fixture `dbops.fn_pgtap_piva_libera`, quindi ogni pgTAP che crea una società con quella fixture la attraversa con
un valore valido.

---

{% include-markdown "signature-core.md" %}
