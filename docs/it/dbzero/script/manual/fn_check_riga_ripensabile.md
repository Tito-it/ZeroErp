## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_ripensabile`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga di cui si chiede se si ripensa
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — `is_registrata`, la distinta registrata
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — le bandiere da cui si riconoscono il movimento e lo scarto
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro, voce `RIPENSA_RIGA_CONTABILE`
>
> Approfondimento viste:
>
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il primo motivo, riga per riga
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — l'elenco tiene le righe che si ripensano
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il verbo che ne solleva il primo motivo
> * [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) — l'altra azione sulla riga registrata
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — il rubinetto con cui il verbo solleva
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Una riga registrata non si modifica: si ripensa»
> * [Linee guida SQL](/linee-guida-sql) — le azioni per riga (§12.5)

---

### 🎯 Scopo Principale

Dice se una riga contabile si può **ripensare**: `[]` se sì, altrimenti il motivo. È la regola
del ripensamento scritta in un posto solo: il verbo
[fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) ne solleva il primo motivo, la
superficie [vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni)
lo mostra sul pulsante spento, e l'elenco
[vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) tiene solo le righe
che si ripensano.

---

### Che cosa si ripensa

Una riga che alla registrazione ha avuto il suo esito, e lo può ancora cambiare: attiva, sotto
una distinta registrata, non uno storno, non ripensata, e in uno di questi stati:

* uno stato **con movimento** (`POSTATA`, `DA_ATTRIBUIRE`);
* lo **scarto aperto**: uno stato lavorato, senza movimento e senza stato alla registrazione
  (la `SCARTATA`), senza esito.

Gli stati si riconoscono dal catalogo, non dal nome.

---

### I motivi, nell'ordine in cui li nomina

L'ordine è il contratto: il verbo solleva il primo. Il codice è sempre
`E_RIGA_CONTABILE_NON_RIPENSABILE`; i `valori` sono l'id della riga e la frase del motivo.

| `reason` | Quando | Frase |
| --- | --- | --- |
| `DISTINTA_NON_REGISTRATA` | la distinta non è registrata | la distinta non è registrata, e la riga si lavora lì |
| `NON_ATTIVA` | la riga è stata eliminata | la riga è stata eliminata |
| `STORNO` | la riga è lo storno di un altro ripensamento | è lo storno di un altro ripensamento |
| `GIA_RIPENSATA` | una riga nuova la nomina in `ripensa_riga_id` | è già stata ripensata |
| `SCARTO_CHIUSO` | lo scarto ha già il suo esito | lo scarto è già stato chiuso |
| `STATO` | ogni altro stato | nel suo stato non ha un esito da ripensare |

Le `reason_key` sono `pagamenti.righe.ripensa_reason.<reason in minuscolo>`: un debito verso il
frontend, perché senza la voce nei locales il pulsante spento ha il tooltip vuoto.

I due motivi che parlano dell'**elenco** del verbo (`NON_DELLA_DISTINTA`, `RIPETUTA`) non stanno
qui: riguardano la chiamata, non la riga.

---

### ⚠️ Una riga che non si legge

Una riga inesistente o invisibile risponde `[]`: decide il chiamante. Il verbo ha già preso la
riga sotto lucchetto, e le due viste partono da righe che chi legge vede. La superficie mette la
distinta in `JOIN`, perché la policy della riga la apre anche dall'emittente della fattura: chi
vede la riga solo da lì non ha una riga nella superficie, invece di un `[]` che direbbe «si
propone».

---

### Il pattern `fn_check_*`

`STABLE`, `SECURITY INVOKER`, nessuna scrittura. Ritorna `[]` se l'azione è ammessa, altrimenti
un array con un motivo `{codice, reason, reason_key, dettaglio, valori}`. Il `dettaglio` porta
`contabile_riga_id` e `stato_riga` (e `esito_scarto` per `SCARTO_CHIUSO`). Una chiamata con l'id
nullo è `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — i rifiuti del verbo (riga di una distinta
  non registrata, già ripensata, storno, scartata chiusa) e la superficie che ne mostra il primo
  motivo, riga per riga, con la sua `reason_key`.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — la superficie dipende dalla check, il
  verbo la chiama.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b (D-G2b-1 (a)): la regola usciva dalla
  `CASE` scritta a mano nel verbo e dal filtro dell'elenco.

---

{% include-markdown "signature-core.md" %}
