// Home screen — "TODAY" header + two program cards (pushups / pullups)
const { useState, useEffect } = React;

function HomeScreen({ theme, onOpenProgram, onToggleDark, dark }) {
  const t = THEME[theme];
  const today = new Date().toLocaleDateString('en-US', {
    weekday: 'long', month: 'long', day: 'numeric',
  });

  return (
    <div style={{
      position: 'relative',
      minHeight: '100%',
      padding: '8px 24px 32px',
      fontFamily: FONTS.body,
      color: t.ink,
    }}>
      {/* Header */}
      <div style={{
        display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between',
        paddingTop: 18, paddingBottom: 28,
      }}>
        <div>
          <div style={{
            fontFamily: FONTS.mono, fontSize: 11, letterSpacing: '0.22em',
            color: t.inkFaint, textTransform: 'uppercase', marginBottom: 10,
          }}>
            — Today
          </div>
          <div style={{
            fontSize: 28, fontWeight: 450, lineHeight: 1.12,
            letterSpacing: '-0.02em', color: t.ink, fontStyle: 'italic',
            fontFamily: FONTS.body,
          }}>
            {today.split(',')[0]},<br/>
            <span style={{ fontStyle: 'normal', fontWeight: 420, color: t.inkSoft }}>
              {today.split(',').slice(1).join(',').trim()}.
            </span>
          </div>
        </div>
        <button onClick={onToggleDark} aria-label="toggle theme" style={{
          background: 'transparent', border: 'none', cursor: 'pointer',
          padding: 8, color: t.inkSoft,
        }}>
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none">
            {dark
              ? <path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z" fill="currentColor"/>
              : <g stroke="currentColor" strokeWidth="1.6" strokeLinecap="round">
                  <circle cx="12" cy="12" r="3.8" fill="none"/>
                  <path d="M12 3v2M12 19v2M3 12h2M19 12h2M5.6 5.6l1.4 1.4M17 17l1.4 1.4M5.6 18.4l1.4-1.4M17 7l1.4-1.4"/>
                </g>}
          </svg>
        </button>
      </div>

      {/* Program cards */}
      <ProgramCard program={PROGRAMS.pushups} t={t} onClick={() => onOpenProgram('pushups')} />
      <div style={{ height: 16 }} />
      <ProgramCard program={PROGRAMS.pullups} t={t} onClick={() => onOpenProgram('pullups')} />

      {/* Footer whisper */}
      <div style={{
        textAlign: 'center', marginTop: 44, fontFamily: FONTS.mono,
        fontSize: 10, letterSpacing: '0.2em', color: t.inkFaint,
      }}>
        · · ·
      </div>
    </div>
  );
}

function ProgramCard({ program, t, onClick }) {
  const s = program.sessions[program.current];
  const total = s.sets.reduce((a, b) => a + b, 0);
  return (
    <button onClick={onClick} style={{
      display: 'block', width: '100%', textAlign: 'left', cursor: 'pointer',
      background: 'transparent',
      border: `1px solid ${t.paperEdge}`,
      borderRadius: 4,
      padding: '20px 22px 22px',
      fontFamily: FONTS.body, color: t.ink,
      position: 'relative',
      boxShadow: `inset 0 0 0 1px ${t.paper}, 0 1px 0 ${t.paperEdge}`,
    }}>
      {/* Top row: label */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        marginBottom: 18,
      }}>
        <div style={{
          fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.25em',
          color: t.inkFaint, textTransform: 'uppercase',
        }}>
          — {program.name.toLowerCase()}
        </div>
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none"
          style={{ color: t.inkFaint }}>
          <path d="M9 6l6 6-6 6" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" strokeLinejoin="round"/>
        </svg>
      </div>

      {/* Middle: week / day */}
      <div style={{
        display: 'flex', alignItems: 'baseline', gap: 12, marginBottom: 18,
        whiteSpace: 'nowrap',
      }}>
        <span style={{
          fontSize: 32, fontWeight: 430, letterSpacing: '-0.025em',
          color: t.ink, lineHeight: 1,
        }}>
          Week {s.week}
        </span>
        <span style={{
          fontSize: 16, color: t.inkSoft, fontStyle: 'italic', lineHeight: 1,
        }}>
          · Day {s.day}
        </span>
      </div>

      {/* Sets preview */}
      <div style={{
        display: 'flex', gap: 10, alignItems: 'center',
        fontFamily: FONTS.mono, fontSize: 13, color: t.inkSoft,
      }}>
        {s.sets.map((n, i) => (
          <React.Fragment key={i}>
            <span>{n}{i === s.sets.length - 1 ? '+' : ''}</span>
            {i < s.sets.length - 1 && <span style={{ color: t.inkFaint }}>·</span>}
          </React.Fragment>
        ))}
        <span style={{
          marginLeft: 'auto', fontSize: 11, color: t.inkFaint,
          letterSpacing: '0.15em', textTransform: 'uppercase',
        }}>
          {total}+ reps
        </span>
      </div>
    </button>
  );
}

window.HomeScreen = HomeScreen;
