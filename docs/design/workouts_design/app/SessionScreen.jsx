// SessionScreen — tap to log, long-press to edit, inline rest timer.
const { useState, useEffect, useRef, useCallback } = React;

function SessionScreen({ programKey, theme, onBack }) {
  const t = THEME[theme];
  const program = PROGRAMS[programKey];
  const session = program.sessions[program.current];

  // Per-set state: { target, done: boolean, logged: number (actual reps) }
  const [sets, setSets] = useState(() =>
    session.sets.map(n => ({ target: n, done: false, logged: n }))
  );
  const [editing, setEditing] = useState(null);   // index being edited (stepper shown)
  const [resting, setResting] = useState(null);   // { index, endAt }
  const [celebrated, setCelebrated] = useState(false);
  const frameRef = useRef(null);

  const allDone = sets.every(s => s.done);

  // Fire confetti when the last set is tapped done
  useEffect(() => {
    if (allDone && !celebrated) {
      setCelebrated(true);
      const host = document.getElementById('confetti-host');
      if (host) window.shootConfetti(host, { count: 70 });
    }
  }, [allDone, celebrated]);

  const markDone = useCallback((i, repsOverride) => {
    setSets(prev => prev.map((s, idx) =>
      idx === i
        ? { ...s, done: true, logged: repsOverride ?? s.logged }
        : s
    ));
    setEditing(null);
    // Start rest timer under this row — unless it's the last set
    if (i < sets.length - 1) {
      setResting({ index: i, endAt: Date.now() + program.rest * 1000 });
    } else {
      setResting(null);
    }
  }, [sets.length, program.rest]);

  const updateReps = useCallback((i, n) => {
    setSets(prev => prev.map((s, idx) =>
      idx === i ? { ...s, logged: Math.max(0, n) } : s
    ));
  }, []);

  const undo = useCallback((i) => {
    setSets(prev => prev.map((s, idx) =>
      idx === i ? { ...s, done: false, logged: s.target } : s
    ));
    setResting(r => (r && r.index === i ? null : r));
    setCelebrated(false);
  }, []);

  return (
    <div ref={frameRef} style={{
      position: 'relative', minHeight: '100%',
      padding: '8px 24px 32px',
      fontFamily: FONTS.body, color: t.ink,
    }}>
      {/* Header */}
      <div style={{
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        paddingTop: 14, paddingBottom: 22,
      }}>
        <button onClick={onBack} style={{
          background: 'transparent', border: 'none', cursor: 'pointer', padding: 6,
          display: 'flex', alignItems: 'center', gap: 6,
          fontFamily: FONTS.mono, fontSize: 11, letterSpacing: '0.18em',
          color: t.inkSoft, textTransform: 'uppercase',
        }}>
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none">
            <path d="M15 6l-6 6 6 6" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
          Back
        </button>
        <div style={{
          fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.2em',
          color: t.inkFaint, textTransform: 'uppercase',
        }}>
          Week {session.week} · Day {session.day}
        </div>
      </div>

      {/* Title */}
      <div style={{ marginBottom: 28 }}>
        <div style={{
          fontFamily: FONTS.mono, fontSize: 11, letterSpacing: '0.22em',
          color: t.inkFaint, textTransform: 'uppercase', marginBottom: 8,
        }}>
          — {program.name.toLowerCase()}
        </div>
        <div style={{
          fontSize: 34, fontWeight: 430, letterSpacing: '-0.025em',
          fontStyle: 'italic', lineHeight: 1.08,
        }}>
          {allDone ? 'Nicely done.' : 'The work.'}
        </div>
      </div>

      {/* Sets list */}
      <div style={{
        borderTop: `1px solid ${t.paperEdge}`,
        marginTop: 4,
      }}>
        {sets.map((s, i) => (
          <SetRow
            key={i}
            index={i}
            set={s}
            t={t}
            isLast={i === sets.length - 1}
            isEditing={editing === i}
            resting={resting && resting.index === i ? resting : null}
            restLen={program.rest}
            onTap={() => s.done ? undo(i) : markDone(i)}
            onLongPress={() => setEditing(i)}
            onChangeReps={n => updateReps(i, n)}
            onConfirm={n => markDone(i, n)}
            onCancel={() => setEditing(null)}
            onRestDone={() => setResting(null)}
          />
        ))}
      </div>

      {/* Summary / footer */}
      <div style={{
        marginTop: 28, display: 'flex', alignItems: 'center',
        justifyContent: 'space-between',
        fontFamily: FONTS.mono, fontSize: 11, letterSpacing: '0.18em',
        color: t.inkFaint, textTransform: 'uppercase',
      }}>
        <div>Rest · {program.rest}s</div>
        <div>
          {sets.filter(x => x.done).length}/{sets.length} done
        </div>
      </div>
    </div>
  );
}

// ────────────────────────────────────────────────
// SetRow — one tappable/long-pressable set
// ────────────────────────────────────────────────
function SetRow({
  index, set, t, isLast, isEditing, resting, restLen,
  onTap, onLongPress, onChangeReps, onConfirm, onCancel, onRestDone,
}) {
  const pressTimer = useRef(null);
  const heldRef = useRef(false);
  const longPressFired = useRef(false);

  const startPress = () => {
    heldRef.current = true;
    longPressFired.current = false;
    pressTimer.current = setTimeout(() => {
      if (heldRef.current) {
        longPressFired.current = true;
        if (navigator.vibrate) navigator.vibrate(15);
        onLongPress();
      }
    }, 380);
  };
  const endPress = (e) => {
    heldRef.current = false;
    clearTimeout(pressTimer.current);
    if (!longPressFired.current && !isEditing) {
      onTap();
    }
  };
  const cancelPress = () => {
    heldRef.current = false;
    clearTimeout(pressTimer.current);
  };

  return (
    <div style={{
      borderBottom: `1px solid ${t.paperEdge}`,
      position: 'relative',
    }}>
      <div
        onMouseDown={startPress} onMouseUp={endPress} onMouseLeave={cancelPress}
        onTouchStart={startPress} onTouchEnd={endPress} onTouchCancel={cancelPress}
        onContextMenu={e => e.preventDefault()}
        style={{
          display: 'flex', alignItems: 'center', gap: 16,
          padding: '20px 4px', minHeight: 72, cursor: 'pointer',
          userSelect: 'none', WebkitUserSelect: 'none',
          opacity: set.done ? 0.82 : 1,
          transition: 'opacity 0.3s',
        }}
      >
        {/* Set label */}
        <div style={{
          fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.2em',
          color: t.inkFaint, textTransform: 'uppercase',
          width: 40, flexShrink: 0,
        }}>
          Set {index + 1}
        </div>

        {/* Number w/ tick overlay */}
        {!isEditing ? (
          <div style={{
            position: 'relative', flex: 1,
            display: 'flex', alignItems: 'baseline', gap: 6,
          }}>
            <span style={{
              fontSize: 44, fontWeight: 440, letterSpacing: '-0.04em',
              color: set.done
                ? (set.logged === 0 ? t.inkFaint : t.ink)
                : t.ink,
              fontStyle: set.logged !== set.target && set.done ? 'italic' : 'normal',
              lineHeight: 1,
              position: 'relative',
            }}>
              {set.logged}
              {isLast && !set.done && (
                <span style={{
                  fontSize: 28, color: t.tea, marginLeft: 2,
                }}>+</span>
              )}
            </span>
            <span style={{
              fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.15em',
              color: t.inkFaint, textTransform: 'uppercase',
              marginLeft: 4,
            }}>
              reps
            </span>

            {/* Ink tick overlay */}
            {set.done && <InkTick color={set.logged === 0 ? t.rose : t.stamp} />}
          </div>
        ) : (
          <Stepper
            value={set.logged}
            onChange={onChangeReps}
            onConfirm={() => onConfirm(set.logged)}
            onCancel={onCancel}
            t={t}
          />
        )}

        {/* Right-side meta */}
        {!isEditing && (
          <div style={{
            fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.15em',
            color: t.inkFaint, textTransform: 'uppercase',
            textAlign: 'right', flexShrink: 0,
          }}>
            {set.done
              ? (set.logged === 0 ? 'skipped'
                : set.logged > set.target ? `+${set.logged - set.target}`
                : set.logged < set.target ? `${set.logged - set.target}`
                : 'done')
              : (isLast ? 'max' : `goal ${set.target}`)}
          </div>
        )}
      </div>

      {/* Inline rest timer */}
      {resting && <RestTimer endAt={resting.endAt} total={restLen} t={t} onDone={onRestDone} />}
    </div>
  );
}

// ────────────────────────────────────────────────
// Inline stepper — shown on long press
// ────────────────────────────────────────────────
function Stepper({ value, onChange, onConfirm, onCancel, t }) {
  return (
    <div style={{
      flex: 1, display: 'flex', alignItems: 'center', gap: 14,
    }}>
      <StepperBtn t={t} onClick={() => onChange(Math.max(0, value - 1))}>−</StepperBtn>
      <div style={{
        fontSize: 40, fontWeight: 440, letterSpacing: '-0.03em',
        color: t.ink, minWidth: 44, textAlign: 'center', lineHeight: 1,
      }}>
        {value}
      </div>
      <StepperBtn t={t} onClick={() => onChange(value + 1)}>+</StepperBtn>
      <div style={{ flex: 1 }} />
      <button onClick={onCancel} style={{
        background: 'transparent', border: 'none', cursor: 'pointer',
        fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.2em',
        color: t.inkFaint, textTransform: 'uppercase', padding: '6px 4px',
      }}>cancel</button>
      <button onClick={onConfirm} style={{
        background: t.ink, color: t.paper, border: 'none', cursor: 'pointer',
        fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.2em',
        textTransform: 'uppercase', padding: '8px 12px', borderRadius: 2,
      }}>log</button>
    </div>
  );
}
function StepperBtn({ children, onClick, t }) {
  return (
    <button onClick={onClick} style={{
      width: 36, height: 36, borderRadius: '50%',
      border: `1px solid ${t.paperEdge}`, background: 'transparent',
      color: t.ink, fontSize: 22, lineHeight: 1, cursor: 'pointer',
      fontFamily: FONTS.body, fontWeight: 400,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
    }}>{children}</button>
  );
}

// ────────────────────────────────────────────────
// Rest timer — strip shown directly under the just-completed row
// ────────────────────────────────────────────────
function RestTimer({ endAt, total, t, onDone }) {
  const [now, setNow] = useState(Date.now());
  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 100);
    return () => clearInterval(id);
  }, []);
  const remaining = Math.max(0, endAt - now);
  const secs = Math.ceil(remaining / 1000);
  const pct = Math.min(1, (total * 1000 - remaining) / (total * 1000));

  useEffect(() => {
    if (remaining === 0) onDone();
  }, [remaining, onDone]);

  if (remaining === 0) return null;
  return (
    <div style={{
      padding: '8px 4px 16px',
      display: 'flex', alignItems: 'center', gap: 12,
    }}>
      <div style={{
        fontFamily: FONTS.mono, fontSize: 11, color: t.inkSoft,
        letterSpacing: '0.12em', minWidth: 44,
      }}>
        rest {secs}s
      </div>
      <div style={{
        flex: 1, height: 2, background: t.paperEdge, borderRadius: 1,
        overflow: 'hidden', position: 'relative',
      }}>
        <div style={{
          position: 'absolute', left: 0, top: 0, bottom: 0,
          width: `${pct * 100}%`, background: t.tea,
          transition: 'width 0.1s linear',
        }} />
      </div>
      <button onClick={onDone} style={{
        background: 'transparent', border: 'none', cursor: 'pointer',
        fontFamily: FONTS.mono, fontSize: 10, letterSpacing: '0.18em',
        color: t.inkFaint, textTransform: 'uppercase',
      }}>
        skip
      </button>
    </div>
  );
}

// ────────────────────────────────────────────────
// InkTick — hand-drawn feeling check, overlaid on the number
// ────────────────────────────────────────────────
function InkTick({ color }) {
  return (
    <svg width="92" height="62" viewBox="0 0 92 62"
      style={{
        position: 'absolute', left: -6, top: -6, pointerEvents: 'none',
        color,
      }}>
      <path
        d="M4 34 Q 18 40, 30 48 Q 36 52, 42 46 Q 62 20, 86 6"
        fill="none" stroke="currentColor" strokeWidth="3.5"
        strokeLinecap="round" strokeLinejoin="round"
        style={{
          strokeDasharray: 160,
          strokeDashoffset: 0,
          animation: 'inkdraw 0.42s cubic-bezier(.6,.1,.3,1) both',
          opacity: 0.88,
        }}
      />
    </svg>
  );
}

window.SessionScreen = SessionScreen;
