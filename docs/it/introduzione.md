
# Zero ERP - Open Source ERP Framework
**Licenza: AGPL v3** (doppia licenza: open source o commerciale)

> **Ultimo aggiornamento**: 29 dicembre 2026

---

## Concetti Generali e Motivazioni

- **Nome del Progetto**: "Zero" rappresenta una ripartenza personale e professionale.
- **Finalita'**: ERP multiservizi, modulare e flessibile, orientato alla precisione, all'evoluzione e alla centralizzazione dei dati.

---

## Cos'e' Zero ERP

**Zero ERP** e' un sistema ERP modulare, scalabile e open source, pensato per:

- Multi-servizi
- Fatturazione, contratti e anagrafiche, Magazzino, Ordini
- Piccole, medie e grandi imprese
- Più tipi di business nello stesso programma, dal commercio alle forniture di gas, energia, acqua e telefonia: ogni tipo è una [utility](guide/tipo-di-business-utility.md)

### Obiettivi principali

- Creare una **base ERP solida e configurabile**
- Fornire un **framework moderno** per progetti verticali
- Supportare sia esigenze **standard** che **settoriali (ARERA ecc.)**
- Gestione **multi-servizio** e **storicizzazione completa** dei dati

---

## Tecnologie utilizzate

- **Python** (Django)
- **PostgreSQL** (con supporto JSONB, GIS)
- **Vue.js** (SPA, build con Vite)
- **Docker** + CI/CD
- Autenticazione **JWT** e crittografia avanzata

---

## Funzionalita' previste

- Anagrafiche generali centralizzate
- Gestione multi-indirizzo con classificazione
- Integrazione multi-servizio (Base, Gas, Energia, Acqua, ecc.)
- Moduli: Fatturazione, Contratti, Forniture, Magazzino, Ordini
- Sistema permessi e menu dinamico per ruolo
- Configurazione multilivello: Globale, Cliente, Utente

---

## Come contribuire

### Requisiti

- Conoscenza base di **Python/Django**
- Familiarita' con **PostgreSQL**
- Esperienza (o curiosita') su **Vue.js**

### Modalita'

1. Lavora su un tuo **branch personale**
2. Crea una **pull request**
3. Discussione e revisione da parte del team

Per dubbi o suggerimenti, apri una **Issue**.

---

## Documentazione

- Documentazione tecnica: pubblicata da questo stesso sito (build statico Zensical/MkDocs da `docs/`)
- Punto di partenza: [README](readme.md) e [Mappa Concentrica](mappa-concentrica.md) (stato dello sviluppo)
- Roadmap e changelog disponibili nel repository

---

## Codice di Condotta

Tutti i contributori sono tenuti a rispettare principi di **collaborazione**, **rispetto** e **condivisione open-source**.

---

## Contatti

- Referente tecnico: \[Michele Carlo Titini\]
- Email: \[mc.titini@gmail.com\]
- Community in fase di attivazione

---


---
{% include-markdown "signature-core.md" %}
