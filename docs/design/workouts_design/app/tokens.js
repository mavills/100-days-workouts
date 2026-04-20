// Design tokens — Warm paper + ink
// Light (cream) and dark (walnut) variants share the same semantic names.
window.THEME = {
  light: {
    paper: '#f4ecdc',         // warm cream base
    paperDeep: '#ebe1cd',     // tonal card
    paperEdge: '#ddcfb4',     // subtle border
    ruleLine: 'rgba(90, 65, 40, 0.09)',
    ink: '#3b2a1c',           // sepia ink
    inkSoft: '#6b5642',       // muted ink
    inkFaint: '#a08867',      // whispered ink
    tea: '#a4643b',           // warm accent (max-out / tick)
    teaSoft: '#c9935f',
    moss: '#6b7a4a',          // completed green-tea
    rose: '#b36a5e',          // gentle action red
    stamp: '#9a3f2e',         // ink stamp
  },
  dark: {
    paper: '#20180f',
    paperDeep: '#2a2015',
    paperEdge: '#3b2e1f',
    ruleLine: 'rgba(230, 210, 175, 0.07)',
    ink: '#ead9bf',
    inkSoft: '#b5a286',
    inkFaint: '#7a6a52',
    tea: '#d89a6a',
    teaSoft: '#b07a4e',
    moss: '#a8b57a',
    rose: '#d48b80',
    stamp: '#d9704f',
  },
};

window.FONTS = {
  body: "'Inter Tight', 'Helvetica Neue', Helvetica, Arial, sans-serif",
  mono: "'JetBrains Mono', ui-monospace, monospace",
};

// Paper grain — a tiny SVG noise layer you can drop as background-image
window.PAPER_GRAIN = "url(\"data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='200' height='200'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2' stitchTiles='stitch'/><feColorMatrix values='0 0 0 0 0.23  0 0 0 0 0.17  0 0 0 0 0.11  0 0 0 0.11 0'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>\")";
