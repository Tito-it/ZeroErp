## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_vettori_dettaglio`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori) — una riga della vista per vettore
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto del ruolo, col nome e gli identificativi fiscali
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — la lista configurabile `anagrafiche.vettori`, che legge da qui
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_vettore](/dbzero/anagrafiche/funzioni/fn_crea_vettore) — come nasce un vettore
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il vettore fra le specializzazioni
> * [Configurazione delle liste](/guide/configurazione-liste) — la lista, le colonne, i preset

---

### 🎯 Scopo Principale

Una riga per vettore, col soggetto del suo ruolo: è la sorgente della lista dei vettori, accanto ai fornitori. Porta
codice, descrizione, `attivo`, il ruolo, la ragione sociale e gli identificativi fiscali del soggetto
(`id_fiscale_univoco_cf_piva` è quello da mostrare; codice fiscale e partita IVA restano come campi grezzi), e le date
di audit.

È la stessa forma di `anagrafiche.vw_fornitori_dettaglio`. È `security_invoker` e l'applicazione ha solo `SELECT`.

---

### Test

* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — il vettore nato dalla madre compare col suo soggetto.

---

{% include-markdown "signature-core.md" %}
