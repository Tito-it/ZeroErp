## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_psp_dettaglio`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp) — una riga della vista per PSP
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto del ruolo, col nome e gli identificativi fiscali
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali d'incasso, contati quando sono accesi
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — la lista configurabile `pagamenti.psp`, che legge da qui
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_psp](/dbzero/anagrafiche/funzioni/fn_crea_psp) — come nasce un PSP
> * [anagrafiche.trgfn_psp_guard_enti_incasso_attivi](/dbzero/anagrafiche/funzioni/trgfn_psp_guard_enti_incasso_attivi) — il PSP con canali accesi non si spegne
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il PSP e i suoi canali
> * [Configurazione delle liste](/guide/configurazione-liste) — la lista, le colonne, i preset

---

### 🎯 Scopo Principale

Una riga per PSP, col soggetto del suo ruolo: è la sorgente della lista dei PSP, nella schermata dei pagamenti accanto
ai canali d'incasso. Porta le stesse colonne della vista dei vettori e in più `canali_attivi`, quanti canali d'incasso
in uso, accesi e non ritirati, ha il PSP.

---

### I canali in uso: quelli che chi legge vede

I canali d'incasso hanno la row level security, e la vista è `security_invoker`: `canali_attivi` conta i canali che
**chi legge** vede. Il guard che impedisce di spegnere un PSP con canali in uso li conta invece **tutti**, di ogni
azienda. Un operatore con un perimetro stretto può quindi leggere 0 e ricevere comunque il rifiuto: la lista mostra ciò
che si vede, il guard decide su tutto.

Il conteggio si fa una volta, raggruppato per ruolo, e non riga per riga. L'applicazione ha solo `SELECT`.

---

### Test

* `db/pgtap/anagrafiche/test-crea-vettore-psp-v1.sql` — il PSP nato dalla madre ha zero canali accesi.

---

{% include-markdown "signature-core.md" %}
