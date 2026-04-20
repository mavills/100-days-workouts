// Main app — manages dark mode, screen routing, tweaks.
const { useState: useS, useEffect: useE } = React;

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "accent": "tea",
  "grain": true,
  "showRules": true,
  "italicTitles": true
}/*EDITMODE-END*/;

function App({ dark, setDark }) {
  const [screen, setScreen] = useS(() => {
    const v = localStorage.getItem('wk_screen');
    try { return v ? JSON.parse(v) : { name: 'home' }; } catch { return { name: 'home' }; }
  });
  const [tweaks, setTweaks] = useS(TWEAK_DEFAULTS);
  const [showTweaks, setShowTweaks] = useS(false);

  useE(() => { localStorage.setItem('wk_dark', dark ? '1' : '0'); }, [dark]);
  useE(() => { localStorage.setItem('wk_screen', JSON.stringify(screen)); }, [screen]);

  // Host / tweaks protocol
  useE(() => {
    const handler = (e) => {
      const d = e.data || {};
      if (d.type === '__activate_edit_mode') setShowTweaks(true);
      if (d.type === '__deactivate_edit_mode') setShowTweaks(false);
    };
    window.addEventListener('message', handler);
    window.parent.postMessage({ type: '__edit_mode_available' }, '*');
    return () => window.removeEventListener('message', handler);
  }, []);

  const setTweak = (k, v) => {
    const next = { ...tweaks, [k]: v };
    setTweaks(next);
    window.parent.postMessage({ type: '__edit_mode_set_keys', edits: { [k]: v } }, '*');
  };

  const theme = dark ? 'dark' : 'light';
  const t = THEME[theme];

  // Apply accent override
  const tt = { ...t };
  if (tweaks.accent === 'moss') tt.tea = t.moss;
  if (tweaks.accent === 'rose') tt.tea = t.rose;

  // Provide global theme via window for child components
  window.__WK_THEME = tt;

  return (
    <div style={{ position: 'relative', width: '100%', height: '100%' }}>
      {/* The paper canvas */}
      <div id="confetti-host" style={{
        position: 'absolute', inset: 0, overflow: 'hidden',
        background: tt.paper,
        backgroundImage: tweaks.grain
          ? `${PAPER_GRAIN}, radial-gradient(ellipse at 30% 0%, ${tt.paperDeep}, ${tt.paper} 60%)`
          : `radial-gradient(ellipse at 30% 0%, ${tt.paperDeep}, ${tt.paper} 60%)`,
        backgroundBlendMode: tweaks.grain ? 'multiply, normal' : 'normal',
      }}>
        {/* Subtle dotted grid */}
        {tweaks.showRules && (
          <div style={{
            position: 'absolute', inset: 0, pointerEvents: 'none',
            backgroundImage: `radial-gradient(${tt.ruleLine} 1px, transparent 1px)`,
            backgroundSize: '18px 18px',
            backgroundPosition: '0 6px',
            opacity: 0.9,
          }} />
        )}

        {screen.name === 'home' && (
          <HomeScreenWithTheme
            theme={theme}
            themeOverride={tt}
            onOpenProgram={k => setScreen({ name: 'session', program: k })}
            onToggleDark={() => setDark(d => !d)}
            dark={dark}
            italicTitles={tweaks.italicTitles}
          />
        )}
        {screen.name === 'session' && (
          <SessionScreenWithTheme
            theme={theme}
            themeOverride={tt}
            programKey={screen.program}
            onBack={() => setScreen({ name: 'home' })}
          />
        )}
      </div>

      {showTweaks && (
        <TweaksPanel tweaks={tweaks} setTweak={setTweak} t={tt} />
      )}
    </div>
  );
}

// Small wrappers that inject the theme override into THEME slot before render
function HomeScreenWithTheme(props) {
  const saved = THEME[props.theme];
  THEME[props.theme] = props.themeOverride;
  const el = <HomeScreen {...props} />;
  queueMicrotask(() => { THEME[props.theme] = saved; });
  return el;
}
function SessionScreenWithTheme(props) {
  const saved = THEME[props.theme];
  THEME[props.theme] = props.themeOverride;
  const el = <SessionScreen {...props} />;
  queueMicrotask(() => { THEME[props.theme] = saved; });
  return el;
}

function TweaksPanel({ tweaks, setTweak, t }) {
  const row = (label, children) => (
    <div style={{
      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      gap: 12, padding: '8px 0',
    }}>
      <div style={{
        fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.18em',
        color: t.inkFaint, textTransform: 'uppercase',
      }}>{label}</div>
      <div>{children}</div>
    </div>
  );
  const pill = (val, cur, on) => (
    <button onClick={() => on(val)} style={{
      background: cur === val ? t.ink : 'transparent', color: cur === val ? t.paper : t.inkSoft,
      border: `1px solid ${cur === val ? t.ink : t.paperEdge}`, borderRadius: 2,
      padding: '4px 8px', marginLeft: 4, cursor: 'pointer',
      fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.15em', textTransform: 'uppercase',
    }}>{val}</button>
  );
  const toggle = (key) => (
    <button onClick={() => setTweak(key, !tweaks[key])} style={{
      background: tweaks[key] ? t.ink : 'transparent', color: tweaks[key] ? t.paper : t.inkSoft,
      border: `1px solid ${tweaks[key] ? t.ink : t.paperEdge}`, borderRadius: 2,
      padding: '4px 10px', cursor: 'pointer',
      fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.15em', textTransform: 'uppercase',
    }}>{tweaks[key] ? 'on' : 'off'}</button>
  );
  return (
    <div style={{
      position: 'absolute', right: -260, top: 0, width: 240,
      background: t.paperDeep, color: t.ink, border: `1px solid ${t.paperEdge}`,
      borderRadius: 4, padding: 16, fontFamily: FONTS.body,
      boxShadow: '0 10px 30px rgba(0,0,0,0.2)',
    }}>
      <div style={{
        fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.25em',
        color: t.inkFaint, textTransform: 'uppercase', marginBottom: 10,
      }}>— Tweaks</div>
      {row('Accent',
        <>
          {pill('tea', tweaks.accent, v => setTweak('accent', v))}
          {pill('moss', tweaks.accent, v => setTweak('accent', v))}
          {pill('rose', tweaks.accent, v => setTweak('accent', v))}
        </>
      )}
      {row('Paper grain', toggle('grain'))}
      {row('Ruled lines', toggle('showRules'))}
      {row('Italic titles', toggle('italicTitles'))}
    </div>
  );
}

function AppShell() {
  const [dark, setDark] = useS(() => localStorage.getItem('wk_dark') === '1');
  return (
    <AndroidDevice width={412} height={892} dark={dark}>
      <App dark={dark} setDark={setDark} />
    </AndroidDevice>
  );
}

function mountApp() {
  const el = document.getElementById('root');
  if (!el) { setTimeout(mountApp, 20); return; }
  const root = ReactDOM.createRoot(el);
  root.render(<AppShell />);
}
mountApp();
