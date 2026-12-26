## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_articolo_ammesso`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — una delle sette tabelle su cui è montato
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe di contratto, eccezioni al listino
>
> Approfondimento funzioni:
>
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — la check che chiama, sede della regola
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — solleva il primo motivo
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — scrive la natura che questo guard giudica
> * [catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) — il guard gemello della distinta
> * [catalogo.fn_articoli_ammessi](/dbzero/catalogo/funzioni/fn_articoli_ammessi) — il picker, che mostra lo stesso motivo prima della scelta
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — il verbo che apre la porta della riconsegna
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — chi scrive è il verbo
>
> Guide:
>
> * [Uso di obsoleto](/guide/uso-di-obsoleto) — l'articolo ritirato nelle scelte nuove

---

### 🎯 Scopo Principale

Rifiuta una riga di documento il cui articolo il documento non ammette, sollevando il primo motivo
di `script.fn_check_articolo_riga`.

Il predicato sta nella check: qui si solleva soltanto. Un guard per tabella, così il motivo che
l'operatore legge è il primo dell'elenco, lo stesso che il picker mostra prima della scelta.

---

### Dove è montato

| Tabella | Documento | Colonna del padre | Colonna che dice «riga derivata» |
| --- | --- | --- | --- |
| `vendite.preventivi_righe` | `PREVENTIVO` | `preventivo_id` | `sorgente_tipo_id` |
| `vendite.ordini_righe` | `ORDINE_VENDITA` | `ordine_id` | `sorgente_tipo_id` |
| `vendite.ddt_righe` | `DDT_VENDITA` | `ddt_id` | `sorgente_tipo_id` |
| `vendite.contratti_righe` | `CONTRATTO` | `contratto_id` | `sorgente_tipo_id` |
| `vendite.offerte_commerciali_eccezioni` | `OFFERTA_COMMERCIALE` | `offerta_id` | — |
| `vendite.listini_righe` | `LISTINO_VERSIONE` | `listino_versione_id` | — |
| `vendite.promo_articoli` | `PROMO_ARTICOLO` | `id`: la promo non ha un padre, il «documento» è la promo stessa | — |

Gli argomenti del trigger sono il documento, la colonna del padre e, se c'è, la colonna che,
valorizzata alla nascita, dice che la riga è stata copiata da un altro documento. Una colonna che
la riga non ha solleva `E_TRIGGER_ARGOMENTI_INVALIDI`.

Scatta all'INSERT e all'UPDATE dell'articolo; sulla versione di listino anche quando la riga cambia
versione. La distinta ha un guard suo,
[catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente):
lì l'articolo è il componente e il padre è un articolo.

⛔ **Le righe di reso (`vendite.resi_righe`) non lo montano, ed è voluto** (confermato da Tid il
2026-12-26). La merce uscita con una bolla deve poter rientrare, anche se oggi l'articolo non è più
ammesso o è stato ritirato: l'articolo di un reso non si sceglie, viene dalla riga di bolla.

---

### ⭐ L'articolo ritirato conta solo in una scelta nuova

Una riga è una **scelta nuova** quando nasce senza provenienza (la colonna della riga derivata è
vuota, o la tabella non ne ha una), oppure quando un UPDATE cambia l'articolo o il documento.
Riscrivere lo stesso valore non è una scelta. Solo nella scelta nuova l'articolo ritirato è un
motivo: una riga copiata da un documento precedente porta l'articolo che quel documento ha già
venduto.

---

### La natura e il tipo d'eccezione si leggono dalla riga

La natura (preventivo, ordine, bolla) e il tipo d'eccezione (offerta, contratto) stanno ognuno solo
sulle sue tabelle: il guard li legge dalla riga come dati, così la stessa funzione vale per tutte.

L'ordine dei nomi è portante sulle righe che portano la natura: prima il lock di colonna (la natura
non si scrive a mano), poi il trigger che scrive la natura, poi questo guard, che giudica con la
natura appena scritta. Su offerta e contratto il guard parla prima degli altri guard di riga:
prima i motivi dell'articolo, poi quelli dell'erogazione. Sulla promo parla prima del guard delle
date.

---

### La riconsegna è esente

Chi riconsegna restituisce ciò che è uscito, anche se l'articolo nel frattempo è cambiato. La
natura è già esente per costruzione: la riga riconsegnata porta quella della riga resa. Il solo
componente invece è un flag vivo dell'articolo.

Al momento dell'INSERT la riga di riconsegna non ha ancora il legame col reso, e la testata di una
riconsegna legata a un ordine è uguale a quella di una bolla da ordine. Quindi l'esenzione passa da
una **porta del verbo**: `vendite.fn_genera_ddt_riconsegna` accende `zeroerp.ddt_riconsegna` con
l'id del reso mentre scrive le righe, e la spegne subito dopo.

⭐ La porta chiede tre cose insieme: la GUC vale l'id di un reso, l'articolo della riga sta fra le
righe di **quel** reso, e chi scrive è il proprietario della tabella. Le tre si hanno solo dentro
il verbo, che è `SECURITY DEFINER`: l'applicazione può accendere la GUC da sé, ma una riga scritta
diretta resta giudicata come le altre. Per questo il guard resta `SECURITY INVOKER`: è ciò che fa
vedere al controllo chi scrive davvero.

---

### Codici errore

* Il codice del primo motivo di `script.fn_check_articolo_riga`, col `campo` che il motivo indica.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — il montaggio nomina una colonna che la riga non ha.

---

### Test

* `db/pgtap/vendite/test-righe-articolo-ammesso-v1.sql` — preventivo, ordine e bolla, e la
  riconsegna.
* `db/pgtap/vendite/test-righe-eccezioni-articolo-ammesso-v1.sql` — offerta e contratto.
* `db/pgtap/vendite/test-porta-ddt-riconsegna-v1.sql` — la porta, provata come applicazione.
* `db/pgtap/script/test-ammissione-articoli-onere-righe-v1.sql` — l'articolo-onere.
* `db/pgtap/vendite/test-guard-esclusione-figlio-bundle-v1.sql` — l'esclusione del componente.

---

### Note di migrazione

* 2026-10-13 — prende il posto dei guard della ricorrenza sul preventivo, dell'aggiunta fuori
  listino e dell'esclusione del componente su offerta e contratto, e dei due guard di tipologia e
  di composito sulla versione di listino.
* 2026-10-14 — montato sulla promo.
* 2026-11-05 — la colonna della riga derivata, per l'articolo ritirato.

---

{% include-markdown "signature-core.md" %}
