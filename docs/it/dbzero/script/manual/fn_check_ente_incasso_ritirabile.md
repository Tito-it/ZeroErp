## 📘 Documentazione Concettuale – Funzione `script.fn_check_ente_incasso_ritirabile`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — `obsoleto_dal`, il ritiro
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — le distinte che lo fermano
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_enti_incasso_guard_ritiro](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_ritiro) — il guard che solleva il primo motivo
> * [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il verbo con cui si ritira
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

**Dice se un canale d'incasso si può ritirare da una certa data.** Risponde `[]` se sì, altrimenti
**tutti** i motivi per cui no. Non scrive e non solleva.

---

### I motivi, nell'ordine

| Motivo | Codice |
| --- | --- |
| la data è dopo oggi | `E_ENTE_INCASSO_RITIRO_DATA_FUTURA` |
| dopo quella data c'è ancora una distinta | `E_ENTE_INCASSO_RITIRO_PRIMA_DI_UNA_DISTINTA` |
| una distinta non è ancora chiusa | `E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE` |

Per la data non contano le distinte **annullate**, che non hanno mosso denaro, né quelle di un
**ripensamento**, che nascono anche su un canale ritirato. Fra le aperte contano tutte.

Ogni motivo porta i `valori` della frase e una chiave `pagamenti.canali.ritiro.blocco.*` per chi la
mostra.

---

### ⚠️ Conta le distinte che chi la chiama vede

La funzione gira come chi la chiama, e le distinte hanno la row security. Il guard la chiama da
proprietario, e le conta tutte.

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — manca il canale o la data (tecnico).

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — ogni motivo, e il loro ordine (casi da 23 a 29).

---

{% include-markdown "signature-core.md" %}
