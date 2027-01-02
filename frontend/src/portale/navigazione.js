// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le voci della barra dell'area clienti, nell'ordine in cui si vedono.
//        Il nome a video e' `nav_menu.portale.<key>`, e `key` e' il `menuKey`
//        della rotta (accende la voce).
// Note: ⭐ Chi vede una voce non sta scritto qui: lo dice la rotta (`meta.vesti`),
//       la stessa che legge il guard.
// ------------------------------------------------------------
import { NAV_ICONS } from '../core/navigation'

const VOCI = Object.freeze([
  { key: 'catalogo', icon: NAV_ICONS.NEGOZIO_CATALOGO, rotta: 'portale-home' },
  { key: 'ordini', icon: NAV_ICONS.NEGOZIO_ORDINI, rotta: 'portale-ordini' },
  { key: 'carrello', icon: NAV_ICONS.NEGOZIO_CARRELLO, rotta: 'portale-carrello' },
  { key: 'fatture', icon: NAV_ICONS.AREA_FATTURE, rotta: 'portale-fatture' },
  { key: 'profile', icon: NAV_ICONS.PROFILO, rotta: 'portale-profile' },
])

// Scopo: se questa veste puo' aprire la pagina, dal `meta` della rotta: senza
//        `vesti` la pagina e' di ogni veste dell'area. ⭐ La regola sta qui sola:
//        la leggono il guard del router, le voci e `TornaIndietro`.
export function vestePuoAprire(meta, ruoloApplicativo) {
  return !meta.vesti || meta.vesti.includes(ruoloApplicativo)
}

// Scopo: le voci che questa veste puo' aprire.
export function vociDellArea(router, ruoloApplicativo) {
  return VOCI.filter(({ rotta }) => vestePuoAprire(router.resolve({ name: rotta }).meta, ruoloApplicativo))
}
