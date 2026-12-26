## 📘 Documentazione Concettuale – Funzione `script.fn_check_ddt_rendibile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla da cui il reso nasce
> * [config.stati_doc_ddt](/dbzero/config/tabelle/stati_doc_ddt) — gli stati della bolla
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_resi_guard_ddt_consegnato](/dbzero/vendite/funzioni/trgfn_resi_guard_ddt_consegnato) — il trigger del reso, che solleva il primo motivo
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — la capability della bolla, che ne fa `can_genera_reso`
> * [vendite.fn_ddt_causale_magazzino](/dbzero/vendite/funzioni/fn_ddt_causale_magazzino) — riconosce la bolla di trasferimento
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — come si solleva il primo motivo
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il ciclo di vita della bolla

---

### 🎯 Scopo Principale

Dice perché da una bolla non può nascere un reso; se può, risponde con un elenco vuoto.

Un reso nasce da una bolla consegnata, e mai da un trasferimento fra depositi. La regola sta solo qui, e la leggono in
due: il trigger del reso, che rifiuta, e la capability della bolla, che accende o spegne «Genera reso» col motivo.
Così il pulsante e il rifiuto non possono dire cose diverse, e il frontend non deve confrontare lo stato della bolla.

---

### I motivi, in ordine

Si esce al primo.

| Codice | Quando | Valori della frase |
| --- | --- | --- |
| `E_RESO_DA_DDT_TRASFERIMENTO` | la bolla è un trasferimento fra depositi | il numero della bolla |
| `E_RESO_DDT_NON_CONSEGNATO` | la bolla non è consegnata, o non c'è | nessuno: la frase non ha segnaposti |

L'id e lo stato della bolla stanno nel dettaglio del motivo, che l'helper porta nel contesto dell'errore.

---

### ⭐ Il trasferimento viene prima dello stato

Una bolla di trasferimento porta merce che è rimasta nostra, entrata nel magazzino di arrivo alla consegna: un reso la
farebbe rientrare una seconda volta, con un accredito verso chi non l'ha comprata. È la risposta vera anche su una
bolla consegnata. Si riconosce dalla causale di magazzino della sua causale di trasporto.

---

### Si rende ciò che è stato consegnato

`CONSEGNATO` è la destinazione del processo di consegna, e si nomina col codice, come lo nomina la matrice degli stati.
Una bolla che non c'è risponde come una bolla non consegnata, con lo stato vuoto nel dettaglio: il trigger del reso
scatta prima del guard della sorgente, e deve dare comunque una risposta.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — bolla assente o non positiva.
* `E_RESO_DA_DDT_TRASFERIMENTO`, `E_RESO_DDT_NON_CONSEGNATO` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-reso-stati-dal-vocabolario-v1.sql` — la capability e il trigger del reso rispondono uguale sulla bolla
  consegnata e su quella emessa; il trigger non riscrive la regola.
* `test-rubinetto-primo-motivo-v1.sql` — il trigger solleva il primo motivo.

---

### Note di migrazione

* 2026-11-14 — nasce quando gli stati del reso e della bolla passano al vocabolario: la regola, che prima stava nel
  trigger del reso, diventa una check che legge anche la capability.

---

{% include-markdown "signature-core.md" %}
