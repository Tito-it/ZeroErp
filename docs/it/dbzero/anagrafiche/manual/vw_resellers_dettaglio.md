## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_resellers_dettaglio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — una riga della vista per reseller, cioè per soggetto e azienda
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto del ruolo, col nome e gli identificativi fiscali
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda della riga
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — la lista configurabile `anagrafiche.resellers`, che legge da qui
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller) — come nasce un reseller
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il reseller è di un'azienda
> * [Configurazione delle liste](/guide/configurazione-liste) — la lista, le colonne, i preset, il bollino «multi-emittente»

---

### 🎯 Scopo Principale

Una riga per reseller, col soggetto del suo ruolo: è la sorgente della lista dei reseller e del loro dettaglio. Ha la
forma di `anagrafiche.vw_vettori_dettaglio` (codice, descrizione, `attivo`, il ruolo, la ragione sociale e gli
identificativi fiscali del soggetto, le date di audit), con in più il ritiro (`obsoleto_dal`) e l'azienda della riga
(`emittente_soggetto_ruolo_id` e la sua ragione sociale, `emittente_ragione_sociale`).

---

### ⭐ Una riga per azienda

Lo stesso soggetto, reseller per due aziende, ha due righe: due codici, due descrizioni, due ritiri. La colonna
dell'azienda è quella che le distingue a video.

La vista è `security_invoker`: vale la policy di `anagrafiche.resellers`, e l'operatore vede i reseller delle aziende
del suo perimetro. Le altre vesti non ne vedono. Soggetto e azienda si leggono con JOIN interne: le due colonne sono
obbligatorie e le loro tabelle non hanno row security, quindi non tolgono righe.

La lista `anagrafiche.resellers` ha il perimetro dell'azienda e nasce senza il bollino «multi-emittente»: chi vede
più aziende sceglie quella su cui lavorare. Il bollino si accende quando la colonna dell'azienda è collaudata a
video (guida delle liste, §11.6).

L'applicazione ha solo `SELECT`.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` — l'operatore di A vede la riga di A, col soggetto e
  l'azienda, e non quella di B dello stesso soggetto.

---

{% include-markdown "signature-core.md" %}
