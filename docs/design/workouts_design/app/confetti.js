// Paper confetti — shoots soft paper squares from bottom-left & bottom-right "tooters"
// Warm tones only: cream, tea, moss, rose, ink-soft.
window.shootConfetti = function shootConfetti(hostEl, opts = {}) {
  const colors = opts.colors || [
    '#d7b98a', '#c9935f', '#a4643b', '#b36a5e',
    '#6b7a4a', '#a8b57a', '#ead9bf', '#3b2a1c',
  ];
  const N = opts.count || 60;
  const rect = hostEl.getBoundingClientRect();
  const layer = document.createElement('div');
  layer.style.cssText = `
    position:absolute; inset:0; pointer-events:none; overflow:hidden; z-index: 40;
  `;
  hostEl.appendChild(layer);

  // Two origins — tooters at bottom-left and bottom-right of the phone frame
  const origins = [
    { x: 18, y: rect.height - 24, dir: -1 },
    { x: rect.width - 18, y: rect.height - 24, dir: 1 },
  ];

  for (let i = 0; i < N; i++) {
    const o = origins[i % 2];
    const piece = document.createElement('div');
    const size = 6 + Math.random() * 8;
    const color = colors[Math.floor(Math.random() * colors.length)];
    const rot = Math.random() * 360;
    piece.style.cssText = `
      position:absolute; left:${o.x}px; top:${o.y}px;
      width:${size}px; height:${size * (0.4 + Math.random() * 0.8)}px;
      background:${color}; opacity:0.95;
      border-radius:${Math.random() < 0.2 ? '50%' : '1px'};
      transform: rotate(${rot}deg);
      will-change: transform, opacity;
    `;
    layer.appendChild(piece);

    // Arc kinematics: each tooter fires toward center + up, gravity pulls down.
    // origin.dir: -1 = left tooter (shoot right, +vx); +1 = right tooter (shoot left, -vx)
    const spread = Math.PI / 5 + (Math.random() - 0.5) * 0.5; // angle off vertical
    const vxMag = Math.sin(spread) * (320 + Math.random() * 260);
    const vyMag = Math.cos(spread) * (480 + Math.random() * 260);
    const vx = -o.dir * vxMag;   // left tooter (-1) -> +vx; right tooter (+1) -> -vx
    const vy = -vyMag;
    const g = 820;
    const spin = (Math.random() - 0.5) * 900;
    const drift = (Math.random() - 0.5) * 40;

    const dur = 1400 + Math.random() * 900;
    const start = performance.now();

    function step(now) {
      const t = (now - start) / 1000;
      if (t * 1000 >= dur) { piece.remove(); return; }
      const x = vx * t + drift * Math.sin(t * 4);
      const y = vy * t + 0.5 * g * t * t;
      const k = t * 1000 / dur;
      piece.style.transform = `translate(${x}px, ${y}px) rotate(${rot + spin * t}deg)`;
      piece.style.opacity = String(Math.max(0, 1 - Math.pow(k, 2.2)));
      requestAnimationFrame(step);
    }
    requestAnimationFrame(step);
  }

  // Clean up layer after max duration
  setTimeout(() => layer.remove(), 2600);
};
