/* ===========================================================================
 * Bring the current section into view inside the section rail.
 *
 * Below 1040px the rail is a horizontal strip of twelve pills that scrolls
 * sideways (_sass/_rail.scss), and it always opened scrolled to the start.
 * On section 5 or later the pill for the page being read was off-screen, so
 * the one thing the strip exists to show, where you are, was hidden
 * (critique F4, 2026-12-14). On the wide layout the rail is a sticky column
 * that scrolls vertically when the window is short, with the same problem
 * further down the list.
 *
 * This sets the scroll position of the rail's OWN scroller once, on load. It
 * does not call scrollIntoView, which may also scroll the page, and it does
 * not animate: the reader should find the strip already in place, not watch
 * it move.
 *
 * Progressive enhancement, like scrollable.js: without this file the strip
 * is complete and works as it did before, starting at section 1.
 * =========================================================================== */
(function () {
  'use strict';

  var current = document.querySelector('.ex-rail__item.is-current');
  if (!current) return;

  var list = current.parentElement;        // the strip scrolls here
  var rail = list.closest('.ex-rail');     // the column scrolls here

  // In the strip, start at the pill BEFORE the current one when both fit,
  // otherwise at the current pill. Either way the position is one of the
  // strip's snap points: `scroll-snap-type: x proximity` pulled every other
  // position (a centred pill, a hand-made 32px offset) back to one. The
  // strip's `scroll-padding-left` sets those points in from the edge, which
  // is what keeps a sliver of the pill before in view.
  if (list.scrollWidth > list.clientWidth) {
    var l = list.getBoundingClientRect();
    var c = current.getBoundingClientRect();
    var pad = parseFloat(getComputedStyle(list).scrollPaddingLeft) || 0;
    var prev = current.previousElementSibling;
    var anchor = current;
    if (prev && c.right - prev.getBoundingClientRect().left <= l.width - pad) {
      anchor = prev;
    }
    list.scrollLeft += anchor.getBoundingClientRect().left - l.left - pad;
  }

  // In the sticky column, scroll only if the item is outside the visible part.
  if (rail && rail.scrollHeight > rail.clientHeight) {
    var r = rail.getBoundingClientRect();
    var i = current.getBoundingClientRect();
    if (i.top < r.top || i.bottom > r.bottom) {
      rail.scrollTop += (i.top - r.top) - (r.height - i.height) / 2;
    }
  }
})();
