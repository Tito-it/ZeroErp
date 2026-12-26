## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_componenti_guard_riga_con_prezzo`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti dei kit di contratto
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti dei kit di offerta
>
> Approfondimento funzioni:
>
> * [vendite.fn_tipo_eccezione_porta_prezzo](/dbzero/vendite/funzioni/fn_tipo_eccezione_porta_prezzo) — quali tipi portano un prezzo proprio
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il prezzo del kit dalla somma dei componenti
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il controllo che viene dopo, sulla distinta
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — come la distinta arriva nei documenti

---

### 🎯 Scopo Principale

Rifiuta un componente di kit sotto una riga che non porta un prezzo proprio: un'adesione o un'esclusione.

---

### ⭐ Perché una regola di tabella

Ogni componente scritto fa ricalcolare il prezzo della riga del kit. Su un'adesione o un'esclusione quel prezzo è
vietato dai vincoli della riga, quindi l'operazione fallirebbe comunque, ma con un errore che parla d'altro. Il
guard lo dice prima e con il suo codice, qualunque strada scriva il componente. Gli init dei componenti, davanti a
queste righe, non creano niente e non danno errore.

---

### Quando giudica

In inserimento, e in modifica solo se si scrive la colonna che punta la riga del kit. Il tipo di eccezione della riga
è immutabile, quindi una riga ammessa resta ammessa.

Se chi scrive non vede la riga del kit, il guard non dice niente: rifiuta la policy del componente, che passa dalla
stessa riga.

| Tabella | Riga del kit | Trigger |
| --- | --- | --- |
| `vendite.contratti_righe_componenti` | `contratti_righe` | `trg_contratti_righe_componenti_a10_ammessi_ins_upd` |
| `vendite.offerte_commerciali_eccezioni_componenti` | `offerte_commerciali_eccezioni` | `trg_offerte_commerciali_eccezioni_componenti_a10_ammessi_iu` |

Preventivi, ordini e DDT non hanno il tipo di eccezione, e non hanno questo guard.

---

### Codici errore

* `E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` — la riga del kit è un'adesione o un'esclusione. Per negoziare i componenti
  si toglie la riga e se ne inserisce una di forzatura o di aggiunta.

---

### Test

* `db/pgtap/vendite/test-righe-e-kit-articolo-e-legame-v1.sql` — il componente rifiutato sotto adesione ed esclusione, su
  contratto e offerta, anche spostandolo; gli init che non creano niente.

---

{% include-markdown "signature-core.md" %}
